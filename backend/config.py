import os
from pathlib import Path

from sqlalchemy import create_engine, event
from sqlalchemy.orm import sessionmaker

ROOT = Path(__file__).resolve().parents[1]
DATA = ROOT / ".local"
DATA.mkdir(exist_ok=True)


def database(url=None):
    engine = create_engine(
        url or os.getenv("CHAINLENS_DB") or f"sqlite:///{DATA / 'demo.db'}",
        pool_pre_ping=True,
    )
    if engine.name == "sqlite":

        @event.listens_for(engine, "connect")
        def pragmas(connection, _):
            connection.isolation_level = None
            connection.execute("PRAGMA foreign_keys=ON")
            connection.execute("PRAGMA busy_timeout=10000")

        @event.listens_for(engine, "begin")
        def begin(connection):
            connection.exec_driver_sql("BEGIN")
    elif engine.name != "mysql":
        raise ValueError("只支持 MySQL 或 SQLite")
    return sessionmaker(engine, expire_on_commit=False)
