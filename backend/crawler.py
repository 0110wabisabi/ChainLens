"""Fetch public advisories for an explicitly selected inventory."""

import re
import time

from cvss import CVSS3, CVSS4
from cvss.exceptions import CVSSError
from sqlalchemy import select

from .inventory import current, insert, normal
from .models import Advisory, Finding, Node, Package, Version, now
from .sources import Upstream, fetch, log


def rating(data):
    for kind, parser in [("CVSS_V4", CVSS4), ("CVSS_V3", CVSS3)]:
        for entry in data.get("severity", []):
            if entry.get("type") != kind:
                continue
            try:
                score = float(parser(entry["score"]).scores()[0])
            except (CVSSError, ValueError, KeyError, TypeError):
                continue
            return score, (
                "CRITICAL"
                if score >= 9
                else "HIGH"
                if score >= 7
                else "MEDIUM"
                if score >= 4
                else "LOW"
                if score > 0
                else "NONE"
            )
    return None, "UNKNOWN"


def query(eco, name, version):
    params = {"package": {"ecosystem": eco, "name": name}, "version": version}
    matches = {}
    for _ in range(10):
        data, _ = fetch("https://api.osv.dev/v1/query", body=params)
        if "error" in data or (data and "vulns" not in data):
            raise Upstream("OSV 查询响应异常")
        for item in data.get("vulns", []):
            if item.get("withdrawn"):
                continue
            code = item["id"]
            if not re.fullmatch("[A-Za-z0-9_.:-]{1,128}", code):
                raise Upstream("公告编号无效")
            evidence = [
                a
                for a in item["affected"]
                if a.get("package", {}).get("ecosystem") == eco
                and normal(eco, a["package"]["name"]) == name
            ]
            if not evidence:
                continue
            score, level = rating(item)
            matches[code] = (
                {
                    "aliases": item.get("aliases", []),
                    "summary": (item.get("summary") or item.get("details") or code)[
                        :2000
                    ],
                    "score": score,
                    "severity": level,
                    "published": item.get("published"),
                    "source": "OSV",
                },
                evidence,
            )
        if not data.get("next_page_token"):
            return matches
        params["page_token"] = data["next_page_token"]
    raise Upstream("分页超过上限，未写入")


def replace(db, sid, results):
    snap = current(db, sid)
    existing = {
        (f.version_id, f.advisory_id): f
        for f in db.scalars(select(Finding).filter_by(snapshot_id=sid))
    }
    seen = set()
    for vid, items in results.items():
        for code, (fields, evidence) in items.items():
            adv = db.scalar(select(Advisory).filter_by(code=code))
            if not adv:
                adv = insert(db, Advisory(code=code, **fields))
            else:
                for k, v in fields.items():
                    setattr(adv, k, v)
            key = vid, adv.id
            seen.add(key)
            f = existing.get(key)
            if f:
                if not f.active:
                    f.state = "OPEN"
                f.active = True
                f.evidence = evidence
                f.revision += 1
            else:
                db.add(
                    Finding(
                        snapshot_id=sid,
                        version_id=vid,
                        advisory_id=adv.id,
                        evidence=evidence,
                    )
                )
    for key, f in existing.items():
        if f.active and key not in seen:
            f.active = False
            f.revision += 1
    snap.synced_at = now()
    return len(seen)


def sync(sessions, sid):
    with sessions() as db:
        current(db, sid)
        targets = db.execute(
            select(Version.id, Package.ecosystem, Package.name, Version.version)
            .select_from(Node)
            .join(Version)
            .join(Package)
            .where(Node.snapshot_id == sid)
            .distinct()
        ).all()
    try:
        deadline = time.monotonic() + 90
        results = {}
        for vid, eco, name, version in targets:
            if time.monotonic() > deadline:
                raise Upstream("本批超过时间预算")
            results[vid] = query(eco, name, version)
    except (Upstream, TypeError, ValueError, KeyError, AttributeError) as exc:
        message = str(exc) if isinstance(exc, Upstream) else "公告字段异常"
        with sessions.begin() as db:
            log(db, "OSV", "FAILED", message, sid=sid)
        raise Upstream(message) from exc
    with sessions.begin() as db:
        count = replace(db, sid, results)
        log(db, "OSV", "SUCCESS", f"已核对 {len(results)} 个版本", count, sid)
        return count
