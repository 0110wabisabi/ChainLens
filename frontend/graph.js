export function mountGraph({
  g,
  ref,
  esc,
  v,
  btn,
  link,
  tag,
  colors,
  findings,
}) {
  const box = document.querySelector("#canvas");
  if (!g) {
    box.innerHTML = '<div class="card empty">请在组件检索页导入构建清单</div>';
    return;
  }
  const nodes = g.nodes,
    idx = new Map(nodes.map((n, i) => [n.ref, i]));
  const edges = g.edges.map(([a, b]) => [idx.get(a), idx.get(b)]);
  const name = (i) =>
    nodes[i].version_id ? v(nodes[i].version_id).name : g.name;
  const risks = (i) =>
    findings.filter((f) => f.version_id === nodes[i].version_id);
  let pick = idx.get(ref) ?? idx.get(g.root),
    depth = Infinity,
    scale = 1,
    drag,
    panX = 0,
    panY = 0;
  box.innerHTML = `<div class="grid split"><div class="card stack"><div class="actions"><input id="locate" placeholder="输入名称并回车" aria-label="查找节点"><select id="depth" aria-label="深度"><option value="Infinity">全图</option><option value="1">1 层</option><option value="2">2 层</option></select><button id="risk">聚焦风险</button><button id="reset">重置</button></div><div class="graph"><svg id="map" viewBox="0 0 720 460"><defs><marker id="arrow" viewBox="0 0 10 10" refX="9" refY="5" markerWidth="6" markerHeight="6" orient="auto"><path d="M0 0L10 5L0 10Z" fill="#7390ae"/></marker></defs><g id="layer"></g></svg></div><small>箭头指向依赖项　·　青色为服务　·　蓝灰色为未关联组件</small></div><div id="detail" class="card stack"></div></div>`;
  const $ = (id) => document.getElementById(id);
  const svg = $("map"),
    layer = $("layer");
  const cols = new Map(),
    pos = [];
  for (const [i, n] of nodes.entries()) {
    const d = n.path.length || Math.max(...nodes.map((x) => x.path.length)) + 1;
    if (!cols.has(d)) cols.set(d, []);
    cols.get(d).push(i);
  }
  const width = Math.max(720, cols.size * 164),
    height = Math.max(460, ...[...cols.values()].map((a) => a.length * 96));
  for (const [d, arr] of cols)
    arr.forEach(
      (i, k) =>
        (pos[i] = [
          80 + ((d - 1) * (width - 160)) / Math.max(1, cols.size - 1),
          ((k + 0.5) * height) / arr.length,
        ]),
    );
  function transform() {
    layer.setAttribute(
      "transform",
      `translate(${panX} ${panY}) scale(${scale})`,
    );
  }
  function draw() {
    const path = nodes[pick].path;
    const visible = (i) =>
      depth === Infinity ||
      (nodes[i].path.length && nodes[i].path.length <= depth + 1);
    layer.innerHTML =
      edges
        .filter(([a, b]) => visible(a) && visible(b))
        .map(([a, b]) => {
          const [x, y] = pos[a],
            [u, z] = pos[b],
            len = Math.hypot(x - u, y - z) || 1;
          const on =
            path.includes(nodes[a].ref) &&
            path[path.indexOf(nodes[a].ref) + 1] === nodes[b].ref;
          const route =
            a === b
              ? `M${x} ${y - 17}c-44 -38 44 -38 14 4`
              : `M${x} ${y}L${u - (23 * (u - x)) / len} ${z - (23 * (z - y)) / len}`;
          return `<path d="${route}" fill="none" stroke="${on ? "#43dbc2" : "#435b7a"}" stroke-width="${on ? 2.5 : 1.6}" marker-end="url(#arrow)"/>`;
        })
        .join("") +
      nodes
        .map((n, i) => {
          if (!visible(i)) return "";
          const [x, y] = pos[i],
            fs = risks(i),
            c = !n.version_id
              ? "#43dbc2"
              : colors[fs[0]?.severity] || "#829fc2";
          return `<g data-node="${i}" transform="translate(${x} ${y})"><title>${esc(name(i))}</title>${pick === i ? '<circle r="26" fill="none" stroke="#fff" stroke-dasharray="3 4"/>' : ""}<circle r="19" fill="#142237" stroke="${c}" stroke-width="2.5"/><text y="5" text-anchor="middle">${n.version_id ? fs.length || "·" : "◆"}</text><text y="43" text-anchor="middle">${esc(name(i).length > 19 ? name(i).slice(0, 17) + "…" : name(i))}</text></g>`;
        })
        .join("");
    transform();
  }
  function select(i, focus = false) {
    pick = i;
    if (focus) {
      depth = Infinity;
      $("depth").value = "Infinity";
      panX = 360 - pos[i][0] * scale;
      panY = 230 - pos[i][1] * scale;
    }
    const n = nodes[i],
      p = v(n.version_id);
    const related = (side) =>
      edges
        .filter((e) => e[side] === i)
        .map((e) => btn("select", name(e[1 - side]), e[1 - side]))
        .join(" ") || "—";
    $("detail").innerHTML =
      `<h2>${esc(name(i))}</h2><p>${p ? esc(p.eco + " · " + p.version + " · " + n.license) : "服务根节点"}</p><h3>最短路径 · ${n.path.length ? n.path.length - 1 + " 跳" : "未知"}</h3><p>${esc(n.path.join(" → ") || "未找到根路径")}</p><h3>直接上游</h3><div class="actions">${related(1)}</div><h3>直接依赖</h3><div class="actions">${related(0)}</div><h3>关联公告</h3><div class="actions">${
        risks(i)
          .map((f) => tag(f.severity) + " " + link("finding", f.code, f.id))
          .join("") || "—"
      }</div>`;
    draw();
  }
  $("detail").onclick = (e) => {
    if (e.target.dataset.act === "select") select(+e.target.dataset.id, true);
  };
  $("depth").onchange = (e) => {
    depth = Number(e.target.value);
    panX = panY = 0;
    scale = 1;
    select(idx.get(g.root));
  };
  $("reset").onclick = () =>
    mountGraph({ g, esc, v, btn, link, tag, colors, findings });
  $("risk").onclick = () => {
    const i = nodes.findIndex((n) => n.version_id === findings[0]?.version_id);
    if (i >= 0) select(i, true);
    else $("risk").textContent = "无关联";
  };
  $("locate").onkeydown = (e) => {
    if (e.key === "Enter") {
      const i = nodes.findIndex((n, j) =>
        [n.ref, name(j)].some((t) =>
          t.toLowerCase().includes(e.target.value.toLowerCase()),
        ),
      );
      if (i >= 0) select(i, true);
      else {
        e.target.setCustomValidity("未找到节点");
        e.target.reportValidity();
      }
    }
  };
  $("locate").oninput = (e) => e.target.setCustomValidity("");
  const point = (e) =>
    new DOMPoint(e.clientX, e.clientY).matrixTransform(
      svg.getScreenCTM().inverse(),
    );
  svg.onwheel = (e) => {
    e.preventDefault();
    const p = point(e),
      z = Math.max(0.1, Math.min(4, scale * (e.deltaY > 0 ? 0.9 : 1.1)));
    panX = p.x - ((p.x - panX) * z) / scale;
    panY = p.y - ((p.y - panY) * z) / scale;
    scale = z;
    transform();
  };
  svg.onpointerdown = (e) => {
    const i = e.target.closest("g[data-node]")?.dataset.node;
    drag = { i, p: point(e) };
    svg.setPointerCapture(e.pointerId);
    if (i !== undefined) select(+i);
  };
  svg.onpointermove = (e) => {
    if (!drag) return;
    const p = point(e),
      dx = p.x - drag.p.x,
      dy = p.y - drag.p.y;
    drag.p = p;
    if (drag.i !== undefined) {
      pos[drag.i][0] += dx / scale;
      pos[drag.i][1] += dy / scale;
      draw();
    } else {
      panX += dx;
      panY += dy;
      transform();
    }
  };
  svg.onpointerup = svg.onpointercancel = () => (drag = null);
  select(pick, ref !== undefined && idx.has(ref));
}
