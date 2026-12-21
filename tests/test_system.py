import os
import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch
from uuid import uuid4

from sqlalchemy import text

from backend.app import create_app
from backend.crawler import query, rating
from backend.demo import example
from backend.models import ddl
from backend.sources import Upstream, collect


def doc():
    return example(
        "store",
        ["npm/main", "npm/child", "pypi/child", "maven/Io"],
        {"app": ["main"], "main": ["child"], "child": ["main"]},
    )


def sample():
    return example(
        "store",
        ["npm/main", "npm/child", "pypi/other", "maven/Io"],
        {"app": ["main"], "main": ["child"], "child": ["main"]},
    )


class Integration(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.mysql = bool(os.getenv("CL_TEST_MYSQL"))
        if cls.mysql:
            from bench.mysql_local import connection

            cls.admin = connection()

    @classmethod
    def tearDownClass(cls):
        if cls.mysql:
            cls.admin.close()

    def setUp(self):
        if self.mysql:
            from bench.mysql_local import url

            schema = "cl_test_" + uuid4().hex[:12]
            self.admin.cursor().execute("CREATE DATABASE " + schema)
            self.addCleanup(self.admin.cursor().execute, "DROP DATABASE " + schema)
            uri = url(schema)
        else:
            tmp = tempfile.TemporaryDirectory()
            self.addCleanup(tmp.cleanup)
            uri = "sqlite:///" + str(Path(tmp.name) / "test.db")
        self.app = create_app(uri)
        self.db = self.app.extensions["sessions"]
        self.addCleanup(self.db.kw["bind"].dispose)
        self.c = self.app.test_client()

    def post(self, path, data, code=200):
        r = self.c.post("/api/" + path, json=data, headers={"X-ChainLens": "1"})
        self.assertEqual(r.status_code, code, r.get_data(as_text=True)[:200])
        return r.json

    def read(self):
        return self.c.get("/api/workspace").json

    def test_security(self):
        self.assertEqual(self.c.post("/api/imports", json={}).status_code, 403)
        self.assertEqual(
            self.c.post(
                "/api/imports",
                json={},
                headers={"X-ChainLens": "1", "Origin": "https://example.org"},
            ).status_code,
            403,
        )
        self.assertEqual(self.c.get("/backend/config.py").status_code, 404)
        self.assertEqual(self.c.get("/api/lab?kind=drop").status_code, 400)
        self.assertEqual(self.read()["stats"]["versions"], 0)
        lock = self.app.extensions["write_lock"]
        with lock:
            self.post("imports", sample(), 409)

    def test_replay(self):
        a = sample()
        self.post("imports", a, 201)
        self.post("imports", a, 201)
        self.assertEqual(len(self.read()["history"]), 1)
        b = sample()
        b["dependencies"][0]["dependsOn"] = ["Io"]
        self.post("imports", b, 201)
        self.assertEqual(self.c.get("/api/lab").json["rows"], [["store", 1]])
        self.post("snapshots/1/sync", {"confirm": True}, 409)
        self.post("imports", a, 201)
        self.assertEqual(len(self.read()["activations"]), 3)
        self.assertEqual(self.c.get("/api/snapshots/1/sbom").json, a)
        self.assertEqual(self.c.get("/api/lab").json["rows"], [["store", 2]])
        if self.mysql:
            with self.db() as db:
                self.assertEqual(
                    list(db.execute(text("CALL cl_service_report(NULL)")).one())[3:],
                    [4, 3, 0],
                )

    def test_reject(self):
        self.post("imports", doc(), 400)
        a = sample()
        a["dependencies"][0]["dependsOn"] = ["bad"]
        self.post("imports", a, 400)
        a = sample()
        a["components"][0]["version"] = "2"
        self.post("imports", a, 400)
        self.assertEqual(self.read()["history"], [])

    def test_alignment(self):
        a = sample()
        b = a["components"][2]
        b.update(name="CHILD", purl="pkg:pypi/child@" + b["version"])
        self.post("imports", a, 201)
        self.assertEqual(
            len(self.c.get("/api/lab?kind=search&q=child").json["rows"]), 2
        )
        self.assertEqual(len(self.c.get("/api/lab?kind=path").json["rows"]), 4)
        self.assertIn("store", self.c.get("/api/lab").text)

    def test_ticket(self):
        self.post("imports", sample(), 201)
        issues = self.read()["issues"]
        self.assertEqual(sum(x["rule"] == "依赖环" for x in issues), 2)
        self.assertEqual(sum(x["rule"] == "路径未知" for x in issues), 2)
        data = dict(**issues[0], actor="A", note="复核", revision=0, state="OPEN")
        self.post("tickets", data)
        self.post("tickets", data, 409)
        self.post("tickets", dict(data, state="DONE", revision=1))
        self.assertEqual(len(self.read()["events"]), 2)

    @patch("backend.crawler.query")
    def test_sync_and_actions(self, mock):
        self.post("imports", sample(), 201)

        def sync(code=200):
            self.post("snapshots/1/sync", {"confirm": True}, code)

        advisory = {
            "TEST-1": (
                {
                    "score": None,
                    "severity": "UNKNOWN",
                    "source": "OSV",
                    "summary": "a",
                    "aliases": [],
                },
                [],
            )
        }
        mock.return_value = advisory
        sync()
        self.assertEqual(len(self.read()["findings"]), 4)
        mock.side_effect = [{}, Upstream("timeout")]
        sync(502)
        self.assertEqual(len(self.read()["findings"]), 4)
        mock.side_effect = None
        data = {"actor": "B", "note": "test", "revision": 1, "state": "TRIAGE"}
        self.post("findings/1", data)
        self.post("findings/1", data, 409)
        self.post("findings/1", dict(data, state="FIXED", revision=2))
        self.assertEqual(self.read()["stats"]["pending"], 3)
        mock.return_value = {}
        sync()
        self.assertFalse(self.read()["findings"])
        mock.return_value = advisory
        sync()
        self.assertEqual(self.read()["stats"]["pending"], 4)
        self.assertIn("七日", self.c.get("/api/weekly").text)

    @patch("backend.sources.fetch")
    def test_source(self, fetch):
        catalog = {"NVD": ("https://example.org", lambda x: "ok")}
        fetch.side_effect = [
            ({"timestamp": 1, "vulnerabilities": [1]}, "tag"),
            ({"timestamp": 2, "vulnerabilities": [1]}, "tag"),
            (None, "tag"),
            Upstream("timeout"),
        ]
        for status in ("NEW", "UNCHANGED", "UNCHANGED", "FAILED"):
            self.assertEqual(collect(self.db, catalog)[0]["status"], status)
        self.assertEqual(self.c.get("/api/sources/1").json["timestamp"], 1)
        self.assertEqual(self.c.get("/api/sources/2").status_code, 404)


class Domain(unittest.TestCase):
    def test_ddl(self):
        self.assertEqual(ddl(), Path("backend/init_db.sql").read_text(encoding="utf8"))

    def test_score(self):
        self.assertEqual(rating({}), (None, "UNKNOWN"))
        self.assertEqual(
            rating(
                {
                    "severity": [
                        {
                            "type": "CVSS_V3",
                            "score": "CVSS:3.1/AV:N/AC:L/PR:N/UI:N/S:U/C:H/I:H/A:H",
                        }
                    ]
                }
            ),
            (9.8, "CRITICAL"),
        )

    @patch("backend.crawler.fetch")
    def test_pages(self, fetch):
        branch = {"package": {"name": "A_b", "ecosystem": "PyPI"}}
        fetch.side_effect = [
            ({"vulns": [{"withdrawn": "x"}], "next_page_token": "a"}, None),
            (
                {
                    "vulns": [
                        {
                            "id": "OK",
                            "affected": [branch, {"package": {"ecosystem": "npm"}}],
                        }
                    ]
                },
                None,
            ),
        ]
        self.assertEqual(query("PyPI", "a-b", "1")["OK"][1], [branch])
        self.assertEqual(fetch.call_count, 2)
