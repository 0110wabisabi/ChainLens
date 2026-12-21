from datetime import UTC, datetime
from pathlib import Path

from sqlalchemy import JSON, Boolean, CheckConstraint, Float, Index, Text, text
from sqlalchemy import Column as C
from sqlalchemy import ForeignKey as FK
from sqlalchemy import ForeignKeyConstraint as F
from sqlalchemy import Integer as I
from sqlalchemy import String as S
from sqlalchemy import UniqueConstraint as U
from sqlalchemy.dialects import mysql
from sqlalchemy.orm import DeclarativeBase
from sqlalchemy.schema import CreateIndex, CreateTable


def now():
    return datetime.now(UTC).isoformat(timespec="microseconds").replace("+00:00", "Z")


def col(t, *args, **kw):
    return C(t, *args, nullable=False, **kw)


def link(name, nullable=False, **kw):
    return C(I, FK("cl_" + name + ".id"), nullable=nullable, **kw)


class Base(DeclarativeBase):
    id = C(I, primary_key=True)


class Service(Base):
    __tablename__ = "cl_service"
    name = col(S(150), unique=True)
    active_id = C(I)


class Snapshot(Base):
    __tablename__ = "cl_snapshot"
    service_id = link("service")
    digest = col(S(64))
    document = col(JSON)
    created_at = col(S(30), default=now)
    synced_at = C(S(30))
    __table_args__ = (U("service_id", "digest"),)


class Package(Base):
    __tablename__ = "cl_package"
    ecosystem = col(S(16))
    name = col(S(220))
    __table_args__ = (U("ecosystem", "name"),)


class Version(Base):
    __tablename__ = "cl_version"
    package_id = link("package")
    version = col(S(100))
    __table_args__ = (U("package_id", "version"),)


class Node(Base):
    __tablename__ = "cl_node"
    snapshot_id = link("snapshot")
    ref = col(S(255))
    version_id = link("version", True, index=True)
    license = col(S(255))
    description = col(Text)
    declared = col(Boolean)
    __table_args__ = (U("snapshot_id", "ref"),)


class Edge(Base):
    __tablename__ = "cl_edge"
    snapshot_id = col(I)
    src = col(S(255))
    dst = col(S(255))
    __table_args__ = (
        U("snapshot_id", "src", "dst"),
        Index("ix_reverse", "snapshot_id", "dst"),
        *(
            F(["snapshot_id", key], ["cl_node.snapshot_id", "cl_node.ref"])
            for key in ["src", "dst"]
        ),
    )


class Advisory(Base):
    __tablename__ = "cl_advisory"
    code = col(S(128), unique=True)
    aliases = col(JSON)
    summary = col(Text)
    score = C(Float)
    severity = col(S(10), index=True)
    published = C(S(40))
    source = col(S(30))


class Finding(Base):
    __tablename__ = "cl_finding"
    snapshot_id = link("snapshot")
    version_id = link("version")
    advisory_id = link("advisory")
    evidence = col(JSON)
    active = col(Boolean, default=True)
    state = col(S(16), default="OPEN")
    created_at = col(S(30), default=now)
    revision = col(I, default=1)
    __table_args__ = (
        U("snapshot_id", "version_id", "advisory_id"),
        Index("ix_active", "snapshot_id", "active"),
        CheckConstraint("state IN ('OPEN','TRIAGE','FIXED','DISMISSED')"),
    )


class Ticket(Base):
    __tablename__ = "cl_ticket"
    snapshot_id = link("snapshot")
    rule = col(S(50))
    ref = col(S(255))
    state = col(S(16))
    revision = col(I)
    __table_args__ = (
        U("snapshot_id", "rule", "ref"),
        CheckConstraint("state IN ('OPEN','DONE')"),
    )


class Event(Base):
    __tablename__ = "cl_event"
    finding_id = link("finding", True)
    ticket_id = link("ticket", True)
    before_state = col(S(16))
    after_state = col(S(16))
    actor = col(S(60))
    note = col(S(500))
    created_at = col(S(30), default=now, index=True)
    __table_args__ = (CheckConstraint("(finding_id IS NULL) <> (ticket_id IS NULL)"),)


class Batch(Base):
    __tablename__ = "cl_batch"
    snapshot_id = link("snapshot", True)
    kind = col(S(50))
    status = col(S(20))
    count = col(I)
    message = col(S(500))
    created_at = col(S(30), default=now, index=True)


class Record(Base):
    __tablename__ = "cl_source_record"
    source = col(S(32))
    url = col(S(500))
    digest = col(S(64))
    payload = col(JSON)
    summary = col(S(500))
    etag = C(S(255))
    fetched_at = col(S(30), default=now)
    checked_at = col(S(30), default=now, index=True)
    __table_args__ = (U("source", "digest"),)


class Activation(Base):
    __tablename__ = "cl_activation"
    service_id = link("service")
    old_id = link("snapshot", True)
    new_id = link("snapshot")
    created_at = col(S(30), default=now)


for table in Base.metadata.tables.values():
    table.dialect_options["mysql"].update(
        engine="InnoDB", charset="utf8mb4", collate="utf8mb4_bin"
    )


def install(engine):
    Base.metadata.create_all(engine)
    if engine.name == "mysql":
        with engine.begin() as c:
            for statement in (
                Path(__file__)
                .with_name("advanced.sql")
                .read_text(encoding="utf8")
                .split(";")
            ):
                if statement.strip():
                    c.execute(text(statement))


def ddl():
    dialect = mysql.dialect()
    script = ["-- ChainLens | MySQL 8.0.29+ | select a new database first"]
    for t in Base.metadata.sorted_tables:
        for item in [
            CreateTable(t),
            *(CreateIndex(i) for i in sorted(t.indexes, key=lambda i: i.name)),
        ]:
            sql = str(item.compile(dialect=dialect)).strip()
            if isinstance(item, CreateTable):
                # SQLAlchemy may permute independent table options across processes.
                opts = t.dialect_options["mysql"]
                sql = sql.rsplit(")", 1)[0] + (
                    f") ENGINE={opts['engine']} CHARSET={opts['charset']} COLLATE {opts['collate']}"
                )
            script.append(sql + ";")
    return "\n\n".join(script) + "\n"


if __name__ == "__main__":
    Path(__file__).with_name("init_db.sql").write_text(ddl(), encoding="utf8")
