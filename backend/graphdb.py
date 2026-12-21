import os
import uuid

from neo4j import GraphDatabase
from werkzeug.exceptions import ServiceUnavailable

CYPHER = """MATCH (s:CLCheck {run:$run, k:$root}), (n:CLCheck {run:$run})
WHERE s <> n
OPTIONAL MATCH p=shortestPath((s)-[:CL_DEPENDS*1..200]->(n))
RETURN n.k AS k, length(p) AS hops"""


def verify(g):
    uri = os.getenv("NEO4J_URI")
    if not uri or not os.getenv("NEO4J_PASSWORD"):
        raise ServiceUnavailable("未配置 Neo4j 连接")
    keys = {n["ref"]: i for i, n in enumerate(g["nodes"])}
    run = uuid.uuid4().hex
    edges = [[keys[a], keys[b]] for a, b in g["edges"]]
    auth = (os.getenv("NEO4J_USER", "neo4j"), os.environ["NEO4J_PASSWORD"])
    with (
        GraphDatabase.driver(
            uri, auth=auth, connection_timeout=4, connection_acquisition_timeout=8
        ) as driver,
        driver.session() as session,
        session.begin_transaction(timeout=25) as tx,
    ):
        # Temporary graph and read-back share a transaction. Never commit projections.

        tx.run(
            "UNWIND $ids AS k CREATE (:CLCheck {run:$run,k:k})",
            ids=list(keys.values()),
            run=run,
        ).consume()
        tx.run(
            """UNWIND $edges AS e MATCH (a:CLCheck {run:$run}),(b:CLCheck {run:$run})
            WHERE a.k=e[0] AND b.k=e[1] CREATE (a)-[:CL_DEPENDS]->(b)""",
            edges=edges,
            run=run,
        ).consume()
        actual = {
            r["k"]: r["hops"] for r in tx.run(CYPHER, run=run, root=keys[g["root"]])
        }
        tx.rollback()
    rows = []
    for n in g["nodes"]:
        if n["ref"] != g["root"]:
            rows.append(
                [
                    n["ref"],
                    len(n["path"]) - 1 if n["path"] else None,
                    actual.get(keys[n["ref"]], "无记录"),
                ]
            )
    return {
        "template": CYPHER,
        "columns": ["组件引用", "BFS", "Neo4j"],
        "rows": rows,
        "consistent": all(a == b for _, a, b in rows),
    }
