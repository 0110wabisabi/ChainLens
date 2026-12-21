import os
import time

from flask import Blueprint, Response, jsonify, request
from flask import current_app as app
from neo4j.exceptions import DriverError, Neo4jError
from sqlalchemy import text
from werkzeug.exceptions import BadRequest, NotFound, ServiceUnavailable

from . import analysis, crawler, graphdb, inventory, sources, workflow
from .models import Base, Record, Snapshot

api = Blueprint("api", __name__, url_prefix="/api")


def sessions():
    return app.extensions["sessions"]


def info():
    return {
        "database": sessions().kw["bind"].name,
        "demo": app.config["DEMO"],
        "neo": bool(os.getenv("NEO4J_URI") and os.getenv("NEO4J_PASSWORD")),
        "tables": sorted(Base.metadata.tables),
    }


@api.get("/health")
def health():
    with sessions()() as db:
        db.execute(text("SELECT 1"))
    return dict(status="ok", **info())


@api.get("/workspace")
def workspace():
    with sessions()() as db:
        return {**analysis.workspace(db), **info()}


@api.post("/imports")
def imports():
    try:
        with sessions().begin() as db:
            sid = inventory.publish(db, request.json)
    except BadRequest as exc:
        with sessions().begin() as db:
            sources.log(db, "SBOM", "FAILED", exc.description)
        raise
    return {"snapshot_id": sid}, 201


def download(obj, filename):
    response = jsonify(obj)
    response.headers["Content-Disposition"] = f'attachment; filename="{filename}.json"'
    return response


@api.get("/snapshots/<int:sid>/sbom")
def sbom(sid):
    with sessions()() as db:
        snap = db.get(Snapshot, sid)
        if not snap:
            raise NotFound("清单不存在")
        return download(snap.document, f"{sid}.cdx")


@api.post("/snapshots/<int:sid>/sync")
def sync(sid):
    if app.config["DEMO"] or request.json.get("confirm") is not True:
        raise BadRequest("请在工作库中确认外发版本信息")
    return {"count": crawler.sync(sessions(), sid)}


@api.post("/collect")
def collect():
    return {"results": sources.collect(sessions())}


@api.get("/sources/<int:rid>")
def raw(rid):
    with sessions()() as db:
        record = db.get(Record, rid)
        if not record:
            raise NotFound("记录不存在")
        return download(record.payload, str(rid))


@api.post("/findings/<int:fid>")
@api.post("/tickets")
def transition(fid=None):
    with sessions().begin() as db:
        return workflow.transition(db, request.json, fid)


@api.get("/lab")
def lab():
    kind = request.args.get("kind", "sql")
    if kind not in ("sql", "path", "search"):
        raise BadRequest("仅支持只读查询模板")
    start = time.perf_counter()
    with sessions()() as db:
        template, columns, rows = analysis.lab(
            db, kind, request.args.get("q", "")[:220]
        )
    return {
        "template": template,
        "columns": columns,
        "rows": rows,
        "ms": round((time.perf_counter() - start) * 1000, 2),
    }


@api.post("/snapshots/<int:sid>/verify")
def verify(sid):
    start = time.perf_counter()
    with sessions()() as db:
        inventory.current(db, sid)
        g = next(g for g in analysis.inventory(db)[1] if g["id"] == sid)
    try:
        result = graphdb.verify(g)
    except (Neo4jError, DriverError, OSError, ValueError) as e:
        raise ServiceUnavailable("图查询失败，请检查 Neo4j 服务和连接配置") from e
    return dict(**result, ms=round((time.perf_counter() - start) * 1000, 2))


@api.get("/weekly")
def weekly():
    data = workspace()
    s = data["stats"]
    period = data["trend"][-7:]
    lines = [
        "# 链鉴 · 供应链周报",
        "",
        data["time"] + " · " + ("案例库（含合成数据）" if data["demo"] else "工作库"),
        "",
        f"当前 {s['services']} 个服务，已同步 {s['synced']} 个。共 {s['versions']} 个组件版本、{s['edges']} 条直接边。",
        f"关联 {s['advisories']} 条公告，涉及 {s['impacted']} 个服务，待办 {s['pending']} 项。未覆盖不代表安全。",
        "",
        "## 当前基线近七日记录（UTC）",
        "",
        "日期 | 首次关联 | 人工修复",
        "---|---:|---:",
    ]
    lines.extend(f"{day} | {count} | {closed}" for day, count, closed in period)
    return Response(
        "\n".join(lines),
        mimetype="text/markdown",
        headers={"Content-Disposition": "attachment; filename=weekly.md"},
    )
