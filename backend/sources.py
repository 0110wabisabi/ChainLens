"""Fixed public catalog. No URL comes from an uploaded document."""

import hashlib
import json
import time
from threading import Thread

import requests
from sqlalchemy import select

from .models import Batch, Record, now

CATALOG = {
    "npm": (
        "https://registry.npmjs.org/express/latest",
        lambda x: f"express {x['version']} · {len(x['dependencies'])} 项直接声明",
    ),
    "PyPI": (
        "https://pypi.org/pypi/requests/json",
        lambda x: f"requests {x['info']['version']} · {x['info']['summary']}",
    ),
    "Maven": (
        "https://search.maven.org/solrsearch/select?q=g:com.google.guava%20AND%20a:guava&rows=1&wt=json",
        lambda x: "com.google.guava:guava " + x["response"]["docs"][0]["latestVersion"],
    ),
    "GitHub": (
        "https://api.github.com/repos/pallets/flask",
        lambda x: (
            f"{x['full_name']} · {x['stargazers_count']} stars · {x['pushed_at']}"
        ),
    ),
    "deps.dev": (
        "https://api.deps.dev/v3/systems/npm/packages/express/versions/5.1.0:dependencies",
        lambda x: f"express 5.1.0 · {len(x['nodes'])} 节点 / {len(x['edges'])} 边",
    ),
    "NVD": (
        "https://services.nvd.nist.gov/rest/json/cves/2.0?cveId=CVE-2021-44228",
        lambda x: (
            x["vulnerabilities"][0]["cve"]["id"]
            + " · "
            + x["vulnerabilities"][0]["cve"]["vulnStatus"]
        ),
    ),
}


class Upstream(Exception):
    pass


def fetch(url, etag=None, body=None):
    headers = {"User-Agent": "ChainLens-course/2.0", "Accept": "application/json"}
    if etag:
        headers["If-None-Match"] = etag
    for attempt in range(2):
        try:
            with requests.request(
                "POST" if body else "GET",
                url,
                headers=headers,
                json=body,
                timeout=(4, 10),
                allow_redirects=False,
                stream=True,
            ) as r:
                if r.status_code == 304 and etag:
                    return None, etag
                if r.status_code in (500, 502, 503, 504) and not attempt:
                    time.sleep(1)
                    continue
                if r.status_code != 200:
                    raise Upstream(f"HTTP {r.status_code}")
                data = bytearray()
                for block in r.iter_content(65536):
                    data.extend(block)
                    if len(data) > 5 * 1024 * 1024:
                        raise Upstream("响应超过 5 MiB")
                payload = json.loads(data)
                if not isinstance(payload, dict):
                    raise Upstream("响应不是 JSON 对象")
                return payload, r.headers.get("ETag")
        except requests.RequestException as e:
            if attempt:
                raise Upstream(type(e).__name__) from e
            time.sleep(1)
        except (ValueError, RecursionError) as e:
            raise Upstream("响应无法解析") from e


def log(db, kind, status, message, count=0, sid=None):
    db.add(
        Batch(
            snapshot_id=sid,
            kind=kind,
            status=status,
            count=count,
            message=message[:500],
        )
    )


def collect(sessions, catalog=CATALOG):
    results = []
    for name, (url, describe) in catalog.items():
        with sessions() as db:
            prior = db.scalar(
                select(Record)
                .where(Record.source == name, Record.url == url)
                .order_by(Record.checked_at.desc())
            )
        try:
            payload, etag = fetch(url, prior.etag if prior else None)
            if payload is None:
                payload = prior.payload
            summary = describe(payload)[:500]
            # Response envelopes include a request timestamp / elapsed time.
            content = (
                payload.get("response")
                if name == "Maven"
                else payload.get("vulnerabilities")
                if name == "NVD"
                else payload
            )
            digest = hashlib.sha256(
                json.dumps(
                    content, sort_keys=True, ensure_ascii=False, allow_nan=False
                ).encode()
            ).hexdigest()
            with sessions.begin() as db:
                record = db.scalar(select(Record).filter_by(source=name, digest=digest))
                created = record is None
                if created:
                    record = Record(
                        source=name,
                        url=url,
                        digest=digest,
                        payload=payload,
                        summary=summary,
                    )
                    db.add(record)
                record.etag = etag if etag and len(etag) <= 255 else None
                record.checked_at = now()
                status = "NEW" if created else "UNCHANGED"
                log(db, name, status, summary, int(created))
        except (Upstream, ValueError, KeyError, IndexError, TypeError) as e:
            status = "FAILED"
            summary = str(e) if isinstance(e, Upstream) else "字段校验失败"
            with sessions.begin() as db:
                log(db, name, status, summary)
        results.append({"source": name, "status": status, "summary": summary})
    return results


def schedule(sessions, lock, seconds):
    if seconds < 900:
        raise ValueError("采集间隔至少 900 秒")

    def loop():
        while True:
            time.sleep(seconds)
            if lock.acquire(False):
                try:
                    collect(sessions)
                finally:
                    lock.release()

    Thread(target=loop, daemon=True).start()


if __name__ == "__main__":
    from .config import database
    from .models import install

    sessions = database()
    install(sessions.kw["bind"])
    print(json.dumps(collect(sessions), ensure_ascii=False, indent=2))
