"""Explicit online acceptance run on fixed public examples and an isolated schema."""

import json
from uuid import uuid4

from backend.app import create_app
from backend.config import ROOT
from backend.demo import example
from backend.models import now

from .mysql_local import connection, url


def run():
    schema = "cl_live_" + uuid4().hex[:10]
    with connection() as db:
        db.cursor().execute(f"CREATE DATABASE {schema}")
    c = create_app(url(schema)).test_client()
    report = {"time": now(), "schema": schema}

    def post(path, data=None):
        r = c.post("/api/" + path, json=data or {}, headers={"X-ChainLens": "1"})
        print(path, r.status_code, flush=True)
        return r.json

    report["first"] = post("collect")
    report["repeat"] = post("collect")
    sample = json.loads((ROOT / "examples/sample.cdx.json").read_text(encoding="utf8"))
    sid = post("imports", sample)["snapshot_id"]
    report["osv"] = post(f"snapshots/{sid}/sync", {"confirm": True})
    doc = example(
        "graph-check",
        ["npm/alpha", "npm/beta", "npm/gamma", "npm/unlinked"],
        {
            "app": ["alpha", "beta"],
            "alpha": ["beta"],
            "beta": ["gamma"],
            "gamma": ["alpha"],
        },
    )
    sid = post("imports", doc)["snapshot_id"]
    report["neo"] = post(f"snapshots/{sid}/verify")
    report["lab"] = c.get("/api/lab").json
    w = c.get("/api/workspace").json
    report["sources"] = w["sources"]
    report["stats"] = w["stats"]
    with connection() as db:
        db.select_db(schema)
        cur = db.cursor()
        cur.execute("CALL cl_service_report(NULL)")
        report["procedure"] = cur.fetchall()
        cur.execute("SELECT COUNT(*) FROM cl_activation")
        report["trigger"] = cur.fetchone()[0]
    (ROOT / "reports").mkdir(exist_ok=True)
    (ROOT / "reports/live.json").write_text(
        json.dumps(report, ensure_ascii=False, indent=2), encoding="utf8"
    )
    print(report["neo"], report["osv"], report["stats"])
    assert report["trigger"] == 2 and len(report["procedure"]) == 2
    assert (
        report["neo"]["consistent"]
        and len(report["sources"]) == 6
        and "count" in report["osv"]
    )


if __name__ == "__main__":
    run()
