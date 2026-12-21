from werkzeug.exceptions import BadRequest, Conflict, NotFound

from .analysis import inventory
from .inventory import current, required
from .models import Event, Finding, Ticket

STEPS = {
    "OPEN": ["TRIAGE"],
    "TRIAGE": ["FIXED", "DISMISSED"],
    "FIXED": ["TRIAGE"],
    "DISMISSED": ["TRIAGE"],
}


def transition(db, data, fid=None):
    actor = required(data.get("actor"), 60)
    note = required(data.get("note"), 500)
    after = required(data.get("state"), 16)
    if fid is not None:
        target = db.get(Finding, fid)
        if not target:
            raise NotFound("关联不存在")
        current(db, target.snapshot_id)
        if not target.active:
            raise Conflict("关联已失效")
        allowed = STEPS[target.state]
    else:
        sid = data.get("snapshot_id")
        if type(sid) != int:
            raise BadRequest("请选择快照")
        current(db, sid)
        issue = next(
            (
                x
                for x in inventory(db)[3]
                if all(data.get(k) == x[k] for k in ("snapshot_id", "ref", "rule"))
            ),
            None,
        )
        if not issue:
            raise Conflict("质量问题已变化")
        target = (
            db.get(Ticket, issue["ticket"]["id"])
            if issue["ticket"]
            else Ticket(
                snapshot_id=sid,
                ref=issue["ref"],
                rule=issue["rule"],
                revision=0,
                state="NEW",
            )
        )
        allowed = ["DONE"] if target.state == "OPEN" else ["OPEN"]
    if type(data.get("revision")) != int or target.revision != data["revision"]:
        raise Conflict("数据已变化，请刷新后重试")
    if after not in allowed:
        raise BadRequest("不能切换到指定状态")
    before = target.state
    target.state = after
    target.revision += 1
    db.add(target)
    db.flush()
    db.add(
        Event(
            finding_id=fid,
            ticket_id=None if fid is not None else target.id,
            before_state=before,
            after_state=after,
            actor=actor,
            note=note,
        )
    )
    return {"id": target.id, "revision": target.revision, "state": after}
