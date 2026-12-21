from collections import Counter, defaultdict, deque
from datetime import UTC, datetime, timedelta

from sqlalchemy import select, text

from .models import (
    Activation,
    Advisory,
    Batch,
    Edge,
    Event,
    Finding,
    Node,
    Package,
    Record,
    Service,
    Snapshot,
    Ticket,
    Version,
    now,
)

CTE = """WITH RECURSIVE reach(sid,ref) AS (
  SELECT n.snapshot_id,n.ref FROM cl_node n
  JOIN cl_service s ON s.active_id=n.snapshot_id
  WHERE n.version_id IS NULL
  UNION DISTINCT
  SELECT r.sid,e.dst FROM reach r JOIN cl_edge e
  ON e.snapshot_id=r.sid AND e.src=r.ref
)
SELECT s.name,COUNT(*)-1 AS reachable
FROM reach r JOIN cl_service s ON s.active_id=r.sid
GROUP BY s.name ORDER BY s.name"""
SEARCH = """SELECT DISTINCT p.ecosystem,p.name,v.version
FROM cl_package p JOIN cl_version v ON v.package_id=p.id
JOIN cl_node n ON n.version_id=v.id JOIN cl_service s ON s.active_id=n.snapshot_id
WHERE lower(p.name) LIKE lower(:q) ESCAPE '!'
ORDER BY p.name,v.version,p.ecosystem LIMIT 200"""


def row(obj, ignore=()):
    return {
        c.key: getattr(obj, c.key) for c in obj.__table__.columns if c.key not in ignore
    }


def traverse(root, edges):
    links = defaultdict(list)
    for src, dst in edges:
        links[src].append(dst)
    paths = {root: [root]}
    queue = deque([root])
    while queue:
        src = queue.popleft()
        for dst in links[src]:
            if dst not in paths:
                paths[dst] = paths[src] + [dst]
                queue.append(dst)
    return paths


def cycles(nodes, edges):
    # Tarjan SCC. Input is capped at 201 nodes per snapshot.
    graph = defaultdict(list)
    for a, b in edges:
        graph[a].append(b)
    num, low, stack, live, found = {}, {}, [], set(), set()

    def visit(u):
        num[u] = low[u] = len(num)
        stack.append(u)
        live.add(u)
        for v in graph[u]:
            if v not in num:
                visit(v)
                low[u] = min(low[u], low[v])
            elif v in live:
                low[u] = min(low[u], num[v])
        if low[u] == num[u]:
            group = []
            while True:
                v = stack.pop()
                live.remove(v)
                group.append(v)
                if v == u:
                    break
            if len(group) > 1 or u in graph[u]:
                found.update(group)

    for n in nodes:
        if n not in num:
            visit(n)
    return found


def inventory(db):
    history = []
    graphs = {}
    stmt = (
        select(Service, Snapshot.id, Snapshot.created_at, Snapshot.synced_at)
        .join(Snapshot)
        .order_by(Snapshot.id.desc())
    )
    for s, sid, created, synced in db.execute(stmt):
        history.append(
            {
                "id": sid,
                "name": s.name,
                "created": created,
                "synced": synced,
                "active": sid == s.active_id,
            }
        )
        if sid == s.active_id:
            graphs[sid] = {
                "id": sid,
                "name": s.name,
                "synced": synced,
                "nodes": [],
                "edges": [],
            }
    versions = {}
    licenses = defaultdict(set)
    stmt = (
        select(Node, Version, Package)
        .outerjoin(Version, Node.version_id == Version.id)
        .outerjoin(Package, Version.package_id == Package.id)
        .where(Node.snapshot_id.in_(graphs))
        .order_by(Node.id)
    )
    for n, v, p in db.execute(stmt):
        g = graphs[n.snapshot_id]
        if v:
            item = versions.setdefault(
                v.id,
                {
                    "id": v.id,
                    "name": p.name,
                    "eco": p.ecosystem,
                    "version": v.version,
                    "uses": [],
                },
            )
            item["uses"].append(
                {
                    "sid": g["id"],
                    "ref": n.ref,
                    "license": n.license,
                    "description": n.description,
                }
            )
            if n.license != "UNKNOWN":
                licenses[v.id].add(n.license)
        else:
            g["root"] = n.ref
        g["nodes"].append(row(n))
    for edge in db.scalars(
        select(Edge).where(Edge.snapshot_id.in_(graphs)).order_by(Edge.id)
    ):
        graphs[edge.snapshot_id]["edges"].append([edge.src, edge.dst])
    issues = []
    tickets = {
        (t.snapshot_id, t.ref, t.rule): row(t)
        for t in db.scalars(select(Ticket).where(Ticket.snapshot_id.in_(graphs)))
    }
    for sid, g in graphs.items():
        paths = traverse(g["root"], g["edges"])
        loops = cycles([n["ref"] for n in g["nodes"]], g["edges"])
        for n in g["nodes"]:
            ref = n["ref"]
            n["path"] = paths.get(ref, [])
            for rule, bad in [
                ("缺失许可证", n["license"] == "UNKNOWN"),
                ("许可证冲突", len(licenses[n["version_id"]]) > 1),
                ("无依赖声明", not n["declared"]),
                ("路径未知", ref not in paths),
                ("依赖环", ref in loops),
            ]:
                if bad:
                    issues.append(
                        {
                            "snapshot_id": sid,
                            "ref": ref,
                            "rule": rule,
                            "ticket": tickets.get((sid, ref, rule)),
                        }
                    )
    return history, list(graphs.values()), list(versions.values()), issues


def workspace(db):
    history, graphs, versions, issues = inventory(db)
    ids = [g["id"] for g in graphs]
    findings = []
    for f, a in db.execute(
        select(Finding, Advisory)
        .join(Advisory)
        .where(Finding.active, Finding.snapshot_id.in_(ids))
    ):
        fixed = sorted(
            {
                e["fixed"]
                for branch in f.evidence
                for r in branch.get("ranges", [])
                if r.get("type") != "GIT"
                for e in r.get("events", [])
                if isinstance(e.get("fixed"), str)
            }
        )
        findings.append({**row(a, ["id"]), **row(f, ["evidence"]), "fixed": fixed})
    levels = ["CRITICAL", "HIGH", "MEDIUM", "LOW", "NONE", "UNKNOWN"]
    findings.sort(
        key=lambda f: (levels.index(f["severity"]), -(f["score"] or 0), f["id"])
    )
    events = [row(e) for e in db.scalars(select(Event).order_by(Event.id.desc()))]
    batches = [
        row(b) for b in db.scalars(select(Batch).order_by(Batch.id.desc()).limit(60))
    ]
    sources = {}
    for r in db.execute(
        select(
            Record.id,
            Record.source,
            Record.url,
            Record.summary,
            Record.digest,
            Record.checked_at,
        ).order_by(Record.checked_at.desc())
    ):
        sources.setdefault(r.source, dict(r._mapping))
    active_events = set(
        db.scalars(select(Finding.id).where(Finding.snapshot_id.in_(ids)))
    )
    created = Counter(
        d[:10]
        for d in db.scalars(
            select(Finding.created_at).where(Finding.snapshot_id.in_(ids))
        )
    )
    closed = Counter(
        e["created_at"][:10]
        for e in events
        if e["finding_id"] in active_events and e["after_state"] == "FIXED"
    )
    today = datetime.now(UTC).date()
    dates = [(today - timedelta(days=i)).isoformat() for i in reversed(range(14))]
    stats = {
        "versions": len(versions),
        "edges": sum(len(g["edges"]) for g in graphs),
        "advisories": len({f["code"] for f in findings}),
        "impacted": len({f["snapshot_id"] for f in findings}),
        "pending": sum(f["state"] in ("OPEN", "TRIAGE") for f in findings),
        "synced": sum(bool(g["synced"]) for g in graphs),
        "services": len(graphs),
    }
    return {
        "time": now(),
        "history": history,
        "graphs": graphs,
        "versions": versions,
        "issues": issues,
        "findings": findings,
        "events": events,
        "batches": batches,
        "sources": list(sources.values()),
        "stats": stats,
        "trend": [[d, created[d], closed[d]] for d in dates],
        "activations": [
            row(a)
            for a in db.scalars(
                select(Activation).order_by(Activation.id.desc()).limit(40)
            )
        ],
    }


def lab(db, kind, q):
    if kind == "path":
        graphs = inventory(db)[1]
        return (
            "traverse(root, edges) · BFS",
            ["服务", "引用", "跳数", "路径"],
            [
                [
                    g["name"],
                    n["ref"],
                    len(n["path"]) - 1 if n["path"] else None,
                    " → ".join(n["path"]),
                ]
                for g in graphs
                for n in g["nodes"]
                if n["version_id"]
            ],
        )
    if kind == "search":
        param = "%" + q.replace("!", "!!").replace("%", "!%").replace("_", "!_") + "%"
        return (
            SEARCH,
            ["生态", "名称", "版本"],
            [list(r) for r in db.execute(text(SEARCH), {"q": param})],
        )
    sql = CTE.replace("UNION DISTINCT", "UNION") if db.bind.name == "sqlite" else CTE
    return sql, ["服务", "可达组件实例"], [list(r) for r in db.execute(text(sql))]
