"""Standalone private MySQL instance. No OS service or existing datadir is used."""

import os
import secrets
import shutil
import subprocess
import sys
from pathlib import Path

import pymysql

from backend.config import DATA

location = DATA / "mysql-location.txt"
BASE = Path(
    os.getenv("CL_MYSQL_DIR")
    or (
        location.read_text(encoding="utf8").strip()
        if location.exists()
        else Path.home() / "ChainLens-local-mysql"
    )
)
PORT = 33817


def url(name="chainlens"):
    return f"mysql+pymysql://root:{(BASE / 'password').read_text()}@127.0.0.1:{PORT}/{name}?charset=utf8mb4"


def connection():
    return pymysql.connect(
        host="127.0.0.1",
        port=PORT,
        user="root",
        password=(BASE / "password").read_text(),
        autocommit=True,
    )


def start():
    binary = shutil.which("mysqld")
    if not binary:
        raise RuntimeError("找不到 mysqld")
    if not str(BASE).isascii():
        raise RuntimeError("请设置 CL_MYSQL_DIR 为独立的英文路径")
    if (BASE / "data").exists() and not (BASE / "password").exists():
        raise RuntimeError("拒绝启动非本工具初始化的实例")
    BASE.mkdir(exist_ok=True)
    args = [
        binary,
        "--no-defaults",
        "--datadir=" + (BASE / "data").as_posix(),
        "--character-set-server=utf8mb4",
        "--collation-server=utf8mb4_bin",
        "--console",
    ]
    if not (BASE / "data").exists():
        pwd = secrets.token_hex(24)
        (BASE / "password").write_text(pwd)
        init = BASE / "init.sql"
        init.write_text(
            f"ALTER USER 'root'@'localhost' IDENTIFIED BY '{pwd}';\nCREATE DATABASE chainlens CHARACTER SET utf8mb4 COLLATE utf8mb4_bin;\n"
        )
        subprocess.run(
            args + ["--initialize-insecure", "--init-file=" + str(init)], check=True
        )
        init.unlink()
    subprocess.run(
        args
        + [
            "--bind-address=127.0.0.1",
            "--mysqlx=OFF",
            f"--port={PORT}",
            "--innodb-buffer-pool-size=128M",
        ],
        check=True,
    )


if __name__ == "__main__":
    if "stop" in sys.argv:
        with connection() as c:
            c.cursor().execute("SHUTDOWN")
    else:
        start()
