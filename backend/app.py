"""Run from the project root with python -m backend.app."""

import os
import threading

from flask import Flask, request
from sqlalchemy.exc import SQLAlchemyError
from waitress import serve
from werkzeug.exceptions import BadRequest, Conflict, Forbidden, HTTPException

from .config import ROOT, database
from .demo import seed
from .models import install
from .routes import api
from .sources import Upstream, schedule


def create_app(url=None, demo=None):
    app = Flask(__name__, static_folder=str(ROOT / "frontend"), static_url_path="/ui")
    app.config.update(
        MAX_CONTENT_LENGTH=2 * 1024 * 1024,
        TRUSTED_HOSTS=["localhost", "127.0.0.1"],
        DEMO=not (url or os.getenv("CHAINLENS_DB")) if demo is None else demo,
    )
    app.json.ensure_ascii = False
    sessions = database(url)
    app.extensions["sessions"] = sessions
    install(sessions.kw["bind"])
    if app.config["DEMO"]:
        with sessions.begin() as db:
            seed(db)
    lock = threading.Lock()
    app.extensions["write_lock"] = lock

    @app.before_request
    def before():
        if request.method == "POST":
            if request.headers.get("X-ChainLens") != "1" or request.headers.get(
                "Origin", request.host_url.rstrip("/")
            ) != request.host_url.rstrip("/"):
                raise Forbidden("只接受同源操作")
            if not request.is_json or not isinstance(request.json, dict):
                raise BadRequest("需要 JSON 对象")
            if not lock.acquire(False):
                raise Conflict("正在处理另一个写任务")
            request.environ["chainlens.lock"] = True

    @app.teardown_request
    def release(_):
        if request.environ.pop("chainlens.lock", False):
            lock.release()

    @app.after_request
    def headers(response):
        response.headers["Content-Security-Policy"] = (
            "default-src 'self'; style-src 'self' 'unsafe-inline'; object-src 'none'; frame-ancestors 'none'; base-uri 'none'"
        )
        response.headers["X-Content-Type-Options"] = "nosniff"
        response.headers["Cache-Control"] = "no-store"
        return response

    @app.errorhandler(HTTPException)
    def http(e):
        return {"error": e.description}, e.code

    @app.errorhandler(SQLAlchemyError)
    def db_error(e):
        app.logger.error("database error %s", type(e).__name__)
        return {"error": "数据库操作失败，事务已中止"}, 503

    @app.errorhandler(Upstream)
    def remote(e):
        return {"error": str(e)}, 502

    @app.get("/")
    def index():
        return app.send_static_file("index.html")

    app.register_blueprint(api)
    return app


def main(url=None):
    application = create_app(url)
    interval = int(os.getenv("COLLECT_SECONDS", "0"))
    if interval:
        schedule(
            application.extensions["sessions"],
            application.extensions["write_lock"],
            interval,
        )
    port = int(os.getenv("PORT", "5000"))
    print(f"ChainLens http://127.0.0.1:{port}", flush=True)
    serve(
        application,
        host="127.0.0.1",
        port=port,
        threads=8,
        max_request_body_size=2200000,
    )


if __name__ == "__main__":
    main()
