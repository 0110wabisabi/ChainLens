from datetime import UTC, datetime, timedelta

from sqlalchemy import select

from .crawler import replace
from .inventory import publish
from .models import Event, Finding, Node, Package, Service, Version
from .sources import log


def example(name, packages, links):
    items = []
    for i, pkg in enumerate(packages):
        eco, _, pkg = pkg.partition("/")
        version = f"1.{len(pkg) % 7}.0"
        item = {
            "type": "library",
            "bom-ref": pkg,
            "name": pkg,
            "version": version,
            "purl": f"pkg:{eco}/"
            + ("io.example/" if eco == "maven" else "")
            + f"{pkg}@{version}",
        }
        if pkg != "legacy-io":
            item["licenses"] = [
                {"license": {"id": "Apache-2.0" if eco == "maven" else "MIT"}}
            ]
        items.append(item)
    return {
        "bomFormat": "CycloneDX",
        "specVersion": "1.6",
        "version": 1,
        "metadata": {
            "component": {"type": "application", "name": name, "bom-ref": "app"}
        },
        "components": items,
        "dependencies": [
            {"ref": r, "dependsOn": links.get(r, [])}
            for r in ["app"] + [x["name"] for x in items]
        ],
    }


def seed(db):
    if db.scalar(select(Service.id)):
        return
    examples = [
        example(
            "订单中心",
            [
                "npm/cart-ui",
                "npm/pay-sdk",
                "npm/tiny-codec",
                "npm/url-kit",
                "npm/view-core",
                "npm/legacy-io",
            ],
            {
                "app": ["cart-ui", "pay-sdk"],
                "cart-ui": ["url-kit", "view-core"],
                "pay-sdk": ["tiny-codec", "url-kit"],
                "url-kit": ["legacy-io"],
            },
        ),
        example(
            "会员服务",
            ["npm/auth-kit", "npm/url-kit", "npm/tiny-codec", "npm/view-core"],
            {"app": ["auth-kit", "view-core"], "auth-kit": ["tiny-codec", "url-kit"]},
        ),
        example(
            "报表引擎",
            ["pypi/frame-kit", "pypi/data-pipe", "pypi/log-base", "pypi/plot-view"],
            {
                "app": ["data-pipe", "plot-view"],
                "data-pipe": ["log-base", "frame-kit"],
                "frame-kit": ["data-pipe"],
            },
        ),
        example(
            "消息网关",
            ["maven/queue", "maven/serializer", "maven/metrics"],
            {"app": ["queue", "metrics"], "queue": ["serializer"]},
        ),
    ]
    cases = {
        "tiny-codec": ("CRITICAL", 9.1, "解码组件输入校验待复核"),
        "url-kit": ("HIGH", 7.8, "链接处理模块需核对版本"),
        "legacy-io": ("MEDIUM", 5.5, "历史接口依赖待升级"),
        "frame-kit": ("HIGH", 8.1, "数据处理组件需要版本复查"),
        "log-base": ("LOW", 3.1, "日志配置兼容性提醒"),
        "view-core": ("MEDIUM", 4.4, "渲染依赖版本待确认"),
    }
    for doc in examples:
        sid = publish(db, doc)
        results = {}
        for vid, name in db.execute(
            select(Version.id, Package.name)
            .select_from(Node)
            .join(Version)
            .join(Package)
            .where(Node.snapshot_id == sid)
        ):
            if name not in cases:
                continue
            severity, score, summary = cases[name]
            code = f"DEMO-{list(cases).index(name) + 1:03d}"
            results[vid] = {
                code: (
                    {
                        "severity": severity,
                        "score": score,
                        "summary": summary,
                        "aliases": [],
                        "source": "DEMO",
                    },
                    [{"ranges": [{"events": [{"fixed": "2.0.0"}]}]}],
                )
            }
        n = replace(db, sid, results)
        log(
            db,
            "DEMO",
            "SUCCESS",
            "合成案例 · " + doc["metadata"]["component"]["name"],
            n,
            sid,
        )
    db.flush()
    today = datetime.now(UTC)
    for i, f in enumerate(db.scalars(select(Finding).order_by(Finding.id))):
        f.created_at = (
            (today - timedelta(days=[13, 11, 9, 8, 8, 5, 3, 2, 0][i]))
            .isoformat()
            .replace("+00:00", "Z")
        )
        if i in (1, 3):
            f.state = "FIXED"
            for j, (before, after) in enumerate(
                [("OPEN", "TRIAGE"), ("TRIAGE", "FIXED")]
            ):
                db.add(
                    Event(
                        finding_id=f.id,
                        before_state=before,
                        after_state=after,
                        actor="示例负责人",
                        note="课程模拟研判记录",
                        created_at=(today - timedelta(days=8 - i - j))
                        .isoformat()
                        .replace("+00:00", "Z"),
                    )
                )
            f.revision = 3
