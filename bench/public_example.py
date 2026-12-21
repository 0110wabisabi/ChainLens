"""Seed the isolated course database with the bundled public sample only."""

import json

from backend.app import create_app
from backend.config import ROOT

from .mysql_local import url


def run():
    c = create_app(url()).test_client()

    def post(path, data):
        response = c.post("/api/" + path, json=data, headers={"X-ChainLens": "1"})
        if response.status_code >= 400:
            raise RuntimeError(response.json)
        return response.json

    doc = json.loads((ROOT / "examples/sample.cdx.json").read_text(encoding="utf8"))
    print(post("collect", {}))
    sid = post("imports", doc)["snapshot_id"]
    print(post(f"snapshots/{sid}/sync", {"confirm": True}))


if __name__ == "__main__":
    run()
