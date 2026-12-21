import hashlib
import json
import re

from packageurl import PackageURL
from sqlalchemy import select
from werkzeug.exceptions import BadRequest, Conflict, NotFound

from .models import Activation, Edge, Node, Package, Service, Snapshot, Version
from .sources import log


def required(value, maxlen=255):
    if (
        not isinstance(value, str)
        or not value.strip()
        or len(value) > maxlen
        or value != value.strip()
        or any(ord(i) < 32 for i in value)
    ):
        raise BadRequest(f"需要 1–{maxlen} 字符的有效文本，首尾不能有空格")
    return value


def normal(eco, name):
    if eco == "PyPI":
        return re.sub(r"[-_.]+", "-", name).lower()
    return name.lower() if eco == "npm" else name


def coordinate(item):
    version = required(item["version"], 100)
    p = PackageURL.from_string(required(item["purl"], 800))
    eco = {"pypi": "PyPI", "npm": "npm", "maven": "Maven"}[p.type]
    if (
        p.version != version
        or p.qualifiers
        or p.subpath
        or item.get("components")
        or item.get("services")
    ):
        raise BadRequest("需要与版本一致且无子路径、限定符的平铺组件 PURL")
    if eco == "Maven" and not p.namespace:
        raise BadRequest("Maven 缺少 group")
    if eco == "PyPI" and p.namespace:
        raise BadRequest("PyPI 无命名空间")
    sep = ":" if eco == "Maven" else "/"
    prefix = p.namespace + sep if p.namespace else ""
    name = normal(eco, prefix + p.name)
    if (
        normal(eco, item["name"]) not in (name, normal(eco, p.name))
        or item.get("group", p.namespace) != p.namespace
    ):
        raise BadRequest("组件名称或分组与 PURL 不一致")
    return eco, required(name, 220), version


def parse(doc):
    if (
        doc.get("bomFormat") != "CycloneDX"
        or doc.get("specVersion") != "1.6"
        or doc.get("services")
    ):
        raise BadRequest("仅支持 CycloneDX 1.6 平铺组件清单")
    root = doc["metadata"]["component"]
    service = required(root["name"], 150)
    rootref = required(root["bom-ref"])
    items = doc["components"]
    if not isinstance(items, list) or len(items) > 200 or root.get("components"):
        raise BadRequest("仅支持平铺结构，最多 200 个组件")
    nodes = {rootref: (None, "", "")}
    for item in items:
        ref = required(item["bom-ref"])
        if ref in nodes:
            raise BadRequest("重复 bom-ref")
        licenses = []
        for entry in item.get("licenses", []):
            lic = entry.get("license", {})
            licenses.append(
                required(entry.get("expression") or lic.get("id") or lic.get("name"))
            )
        nodes[ref] = (
            coordinate(item),
            required(" / ".join(licenses) or "UNKNOWN"),
            str(item.get("description", ""))[:600],
        )
    edges = []
    declared = set()
    for d in doc.get("dependencies", []):
        src = required(d["ref"])
        targets = d.get("dependsOn", [])
        if (
            src not in nodes
            or src in declared
            or not isinstance(targets, list)
            or d.get("provides")
        ):
            raise BadRequest("依赖声明重复、引用不存在或关系类型不支持")
        if len(set(targets)) != len(targets):
            raise BadRequest("重复依赖边")
        declared.add(src)
        for target in targets:
            if required(target) not in nodes or target == rootref:
                raise BadRequest("目标引用不存在或指向服务根")
            edges.append((src, target))
    if len(edges) > 1000:
        raise BadRequest("单份清单最多 1000 条边")
    return service, nodes, edges, declared


def insert(db, obj):
    db.add(obj)
    db.flush()
    return obj


def publish(db, doc):
    try:
        name, nodes, edges, declared = parse(doc)
        digest = hashlib.sha256(
            json.dumps(
                doc, sort_keys=True, ensure_ascii=False, allow_nan=False
            ).encode()
        ).hexdigest()
    except (KeyError, ValueError, TypeError, AttributeError, RecursionError) as e:
        raise BadRequest("清单字段、组件生态或版本标识不合法") from e
    service = db.scalar(select(Service).filter_by(name=name)) or insert(
        db, Service(name=name)
    )
    snap = db.scalar(select(Snapshot).filter_by(service_id=service.id, digest=digest))
    if not snap:
        snap = insert(db, Snapshot(service_id=service.id, digest=digest, document=doc))
        for ref, (key, lic, desc) in nodes.items():
            vid = None
            if key:
                eco, pkg, v = key
                package = db.scalar(
                    select(Package).filter_by(ecosystem=eco, name=pkg)
                ) or insert(db, Package(ecosystem=eco, name=pkg))
                ver = db.scalar(
                    select(Version).filter_by(package_id=package.id, version=v)
                ) or insert(db, Version(package_id=package.id, version=v))
                vid = ver.id
            db.add(
                Node(
                    snapshot_id=snap.id,
                    ref=ref,
                    version_id=vid,
                    license=lic,
                    description=desc,
                    declared=ref in declared,
                )
            )
        db.flush()
        db.add_all(Edge(snapshot_id=snap.id, src=a, dst=b) for a, b in edges)
        db.flush()
    if service.active_id != snap.id:
        if db.bind.name == "sqlite":
            db.add(
                Activation(
                    service_id=service.id, old_id=service.active_id, new_id=snap.id
                )
            )
        service.active_id = snap.id
    log(db, "SBOM", "SUCCESS", name, len(nodes) - 1, snap.id)
    return snap.id


def current(db, sid):
    snap = db.get(Snapshot, sid)
    if not snap:
        raise NotFound("快照不存在")
    if db.get(Service, snap.service_id).active_id != sid:
        raise Conflict("快照已被替换")
    return snap
