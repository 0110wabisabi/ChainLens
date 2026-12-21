"""Reproducible loopback-only load and reverse index experiment."""

import csv
import json
import math
import os
import platform
import statistics
import sys
import threading
import time
from concurrent.futures import ThreadPoolExecutor
from importlib.metadata import version
from uuid import uuid4

import requests
from waitress import create_server

from backend.app import create_app
from backend.config import ROOT
from backend.demo import example
from backend.models import now

from .mysql_local import connection, url

OUT = ROOT / "reports"
N = 240
SAMPLES = []


def pct(samples, p):
    return round(sorted(samples)[math.ceil(len(samples) * p / 100) - 1], 3)


def stage(endpoint, scale, workers):
    ready = threading.Barrier(workers + 1)

    def client(i):
        rows = []
        with requests.Session() as s:
            s.trust_env = False

            def once(index):
                kind = ["workspace", "lab", "workspace", "snapshots/1/sbom"][index % 4]
                start = time.perf_counter()
                err = ""
                size = 0
                try:
                    r = s.get(endpoint + kind, timeout=8)
                    r.raise_for_status()
                    size = len(r.content)
                    data = r.json()
                    if kind == "workspace":
                        ok = (
                            data["stats"]["versions"] == scale
                            and data["stats"]["edges"] == scale
                        )
                    elif kind == "lab":
                        ok = sum(x[1] for x in data["rows"]) == scale
                    else:
                        ok = len(data["components"]) == 100
                    if not ok:
                        err = "wrong body"
                except (
                    requests.RequestException,
                    ValueError,
                    KeyError,
                    TypeError,
                ) as e:
                    err = type(e).__name__
                return [
                    scale,
                    workers,
                    i,
                    index,
                    kind,
                    round((time.perf_counter() - start) * 1000, 3),
                    size,
                    err,
                ]

            for j in range(8):
                if once(j)[-1]:
                    raise RuntimeError("Warm-up failed")
            ready.wait(60)
            for j in range(N // workers):
                rows.append(once(i + j * workers))
        return rows

    with ThreadPoolExecutor(max_workers=workers) as pool:
        futures = [pool.submit(client, i) for i in range(workers)]
        ready.wait(60)
        start = time.perf_counter()
        rows = [r for f in futures for r in f.result()]
        elapsed = time.perf_counter() - start
    SAMPLES.extend(rows)

    def metrics(group):
        ms = [x[5] for x in group]
        return {
            "n": len(ms),
            "errors": sum(bool(x[-1]) for x in group),
            "p50": pct(ms, 50),
            "p95": pct(ms, 95),
            "p99": pct(ms, 99),
            "maximum": max(ms),
        }

    result = metrics(rows)
    by_route = {
        k: metrics([x for x in rows if x[4] == k]) for k in sorted({r[4] for r in rows})
    }
    result.update(
        scale=scale,
        workers=workers,
        rps=round(N / elapsed, 2),
        seconds=round(elapsed, 3),
        by_route=by_route,
        passed=not result["errors"] and result["p95"] <= 1000 and result["p99"] <= 2000,
    )
    print(scale, workers, result["rps"], result["p95"], result["passed"], flush=True)
    return result


def index_experiment(db):
    cursor = db.cursor()
    cursor.execute("CREATE TEMPORARY TABLE cl_edge_experiment LIKE cl_edge")
    # Same column types and indexes. One hundred independent snapshots.
    stmt = "INSERT INTO cl_edge_experiment(snapshot_id,src,dst) VALUES (%s,%s,%s)"
    for chunk in range(10):
        cursor.executemany(
            stmt,
            [
                (k // 500 + 1, f"s{k}", f"d{k % 100}")
                for k in range(chunk * 5000, (chunk + 1) * 5000)
            ],
        )
    plans = {}
    for key, hint in [
        ("baseline", "IGNORE INDEX (ix_reverse)"),
        ("indexed", "FORCE INDEX (ix_reverse)"),
    ]:
        sql = f"SELECT src FROM cl_edge_experiment {hint} WHERE snapshot_id=45 AND dst='d17' ORDER BY src"
        cursor.execute("EXPLAIN FORMAT=JSON " + sql)
        plans[key] = {"sql": sql, "plan": json.loads(cursor.fetchone()[0]), "ms": []}
    expected = [(f"s{k}",) for k in range(22017, 22500, 100)]
    for i in range(110):
        for key in ["baseline", "indexed"] if i % 2 else ["indexed", "baseline"]:
            item = plans[key]
            start = time.perf_counter()
            cursor.execute(item["sql"])
            matches = list(cursor.fetchall())
            duration = 1000 * (time.perf_counter() - start)
            if matches != expected:
                raise RuntimeError("Result set mismatch")
            if i >= 10:
                item["ms"].append(round(duration, 4))
    for p in plans.values():
        p.update(median=pct(p["ms"], 50), p95=pct(p["ms"], 95))
    return plans


def run():
    OUT.mkdir(exist_ok=True)
    schema = "cl_perf_" + uuid4().hex[:12]
    stages = []
    report = {
        "start": now(),
        "os": platform.platform(),
        "cpu": platform.processor(),
        "logical_cpu": os.cpu_count(),
        "python": sys.version.split()[0],
        "packages": {
            k: version(k)
            for k in ["requests", "waitress", "Flask", "SQLAlchemy", "PyMySQL"]
        },
        "stages": stages,
    }
    with connection() as db:
        cur = db.cursor()
        cur.execute("SELECT VERSION()")
        report["mysql"] = cur.fetchone()[0]
        cur.execute(f"CREATE DATABASE {schema}")
        db.select_db(schema)
        app = create_app(url(schema))
        server = create_server(app, host="127.0.0.1", port=0, threads=8)
        thread = threading.Thread(target=server.run, daemon=True)
        thread.start()
        address = f"http://127.0.0.1:{server.effective_port}/api/"
        try:
            ingest = []
            with requests.Session() as s:
                s.trust_env = False
                for i in range(10):
                    names = [f"item-{i}-{k}" for k in range(100)]
                    links = {"app": names[:2]}
                    for k in range(2, 100):
                        links.setdefault(names[(k - 2) // 2], []).append(names[k])
                    doc = example(f"service-{i}", ["npm/" + n for n in names], links)
                    start = time.perf_counter()
                    reply = s.post(
                        address + "imports",
                        headers={"X-ChainLens": "1"},
                        json=doc,
                        timeout=30,
                    )
                    reply.raise_for_status()
                    ingest.append(round((time.perf_counter() - start) * 1000, 2))
                    if i in (0, 9):
                        for w in (1, 8):
                            stages.append(stage(address, (i + 1) * 100, w))
            report["import_ms"] = ingest
            report["index"] = index_experiment(db)
        finally:
            server.task_dispatcher.shutdown()
            server.close()
            app.extensions["sessions"].kw["bind"].dispose()
            cur.execute(f"DROP DATABASE {schema}")
            with (OUT / "samples.csv").open("w", newline="") as f:
                writer = csv.writer(f)
                writer.writerow(
                    [
                        "versions",
                        "concurrency",
                        "worker",
                        "ordinal",
                        "route",
                        "ms",
                        "bytes",
                        "error",
                    ]
                )
                writer.writerows(SAMPLES)
            report["end"] = now()
            (OUT / "performance.json").write_text(
                json.dumps(report, indent=2), encoding="utf8"
            )
    write_report(report)
    if len(stages) != 4 or not all(x["passed"] for x in stages):
        sys.exit(1)


def write_report(r):
    lines = [
        "# ChainLens ｜ 本机性能验收",
        "",
        f"UTC {r['start']} 至 {r['end']}。{r['os']}，{r['cpu']}，{r['logical_cpu']} 个逻辑处理器。Python {r['python']}，MySQL {r['mysql']}，Waitress 8 线程。",
        "",
        "独立库，每份清单 100 个唯一版本、100 条边，二叉树结构。工作台 50%、递归 CTE 25%、清单下载 25%。闭环客户端复用 HTTP 连接，无思考时间，每线程预热 8 次。按最近秩计算毫秒分位数，含响应读取、JSON 解码与结果校验。每档预算为零错误、P95 ≤ 1000 ms、P99 ≤ 2000 ms。",
        "",
        "版本数 | 并发 | 请求数 | 错误数 | 请求/秒 | P50 | P95 | P99 | 最慢 | 验收",
        "---:|---:|---:|---:|---:|---:|---:|---:|---:|---",
    ]
    for item in r["stages"]:
        lines.append(
            " | ".join(
                str(item[k])
                for k in [
                    "scale",
                    "workers",
                    "n",
                    "errors",
                    "rps",
                    "p50",
                    "p95",
                    "p99",
                    "maximum",
                ]
            )
            + " | "
            + ("通过" if item["passed"] else "未通过")
        )
    lines += [
        "",
        "## 写入和索引",
        "",
        f"10 次串行清单发布中位数 {statistics.median(r['import_ms']):.2f} ms，每次 100 组件。写入仅为准备数据阶段的耗时记录。",
        "",
        "临时表复制 cl_edge 结构与索引，50,000 条边，固定快照与目标，返回相同 5 行。忽略或强制反向联合索引，两种顺序交替，丢弃前 10 轮，各取 100 次。基线仍允许其他索引。",
        "",
    ]
    for key, label in [("baseline", "忽略反向索引"), ("indexed", "使用反向索引")]:
        result = r["index"][key]
        lines.append(
            f"- {label}的中位数为 {result['median']} ms，P95 为 {result['p95']} ms。"
        )
    lines += [
        "",
        "[配置、分接口统计和执行计划](performance.json) · [逐次 HTTP 样本](samples.csv)",
        "",
        "这是本机、热缓存、短时、合成只读混合负载，清单无公告历史。客户端和服务端共享主机。结果不能推算生产容量、长期稳定性、并发写入或外部 API 性能。索引实验隔离了查询条件，优化器在真实分布下可能选择其他计划。",
    ]
    (OUT / "性能验收.md").write_text("\n".join(lines) + "\n", encoding="utf8")


if __name__ == "__main__":
    run()
