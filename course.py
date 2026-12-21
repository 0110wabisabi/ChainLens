"""Run the local MySQL course workspace. No third-party requests on startup."""

import os
import socket
import subprocess
import sys
import time
from pathlib import Path

from backend.app import main
from backend.config import DATA
from bench.mysql_local import PORT, connection, url


def listening(port):
    try:
        with socket.create_connection(("127.0.0.1", port), timeout=0.5):
            return True
    except ConnectionRefusedError:
        return False


def launch(command, port, log):
    if listening(port):
        return
    with (DATA / log).open("ab") as output:
        process = subprocess.Popen(
            command,
            stdout=output,
            stderr=subprocess.STDOUT,
            creationflags=getattr(subprocess, "CREATE_NO_WINDOW", 0),
        )
    for _ in range(90):
        if process.poll() is not None:
            break
        if listening(port):
            return
        time.sleep(0.5)
    raise RuntimeError(f"启动失败，请查看 .local/{log}")


def local_graph():
    folder = DATA / "neo4j-community-5.26.12"
    password = DATA / "neo.pass"
    if os.getenv("NEO4J_URI") or not (folder.exists() and password.exists()):
        return
    java = Path("C:/Program Files/Java/latest/jdk-21/bin/java.exe")
    if not listening(17687) and not java.exists():
        return
    launch(
        [
            str(java),
            "-Xms128m",
            "-Xmx256m",
            "--add-opens=java.base/java.nio=ALL-UNNAMED",
            "--add-opens=java.base/java.io=ALL-UNNAMED",
            "--add-opens=java.base/sun.nio.ch=ALL-UNNAMED",
            "-cp",
            str(folder / "lib/*"),
            "org.neo4j.server.CommunityEntryPoint",
            f"--home-dir={folder}",
            f"--config-dir={folder / 'conf'}",
        ],
        17687,
        "graph.log",
    )
    os.environ.update(
        NEO4J_URI="bolt://127.0.0.1:17687", NEO4J_PASSWORD=password.read_text().strip()
    )


if __name__ == "__main__":
    local_graph()
    if "--demo" in sys.argv:
        os.environ.pop("CHAINLENS_DB", None)
        os.environ.setdefault("PORT", "5080")
        main()
    else:
        os.environ.setdefault("PORT", "5081")
        configured = os.getenv("CHAINLENS_DB")
        if not configured:
            launch([sys.executable, "-m", "bench.mysql_local"], PORT, "mysql.log")
            with connection() as db:
                db.select_db("chainlens")
            configured = url()
        main(configured)
