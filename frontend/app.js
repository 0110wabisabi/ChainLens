import { mountGraph } from "./graph.js";
const $ = (s) => document.querySelector(s);
const esc = (v) =>
  String(v ?? "").replace(
    /[&<>"']/g,
    (c) =>
      ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" })[
        c
      ],
  );
const pages = {
  home: [
    "风险总览",
    "OVERVIEW",
    "M3 3h7v7H3zM14 3h7v7h-7zM3 14h7v7H3zM14 14h7v7h-7z",
  ],
  graph: [
    "依赖图谱",
    "DEPENDENCY GRAPH",
    "M12 3a3 3 0 1 0 .01 0M5 15a3 3 0 1 0 .01 0M19 15a3 3 0 1 0 .01 0M10 8l-4 7M14 8l4 7M8 18h8",
  ],
  impact: [
    "漏洞影响",
    "IMPACT REVIEW",
    "M12 2 3 6v6q1 6 9 10 8-4 9-10V6ZM12 7v5m0 4v.1",
  ],
  packages: [
    "组件检索",
    "COMPONENT INVENTORY",
    "M12 2 2 7v10l10 5 10-5V7ZM2 7l10 5 10-5M12 12v10M7 4.5l10 5",
  ],
  quality: [
    "数据质量",
    "DATA QUALITY",
    "M3 6q9-6 18 0v12q-9 6-18 0ZM3 6q9 6 18 0M3 12q9 6 18 0",
  ],
  lab: ["查询实验室", "QUERY LAB", "M3 4h18v16H3zM7 9l3 3-3 3m6 0h4"],
  design: [
    "架构与设计",
    "ARCHITECTURE",
    "M12 2 2 7l10 5 10-5ZM2 12l10 5 10-5M2 17l10 5 10-5",
  ],
};
const colors = {
  CRITICAL: "#fb8195",
  HIGH: "#f9b764",
  MEDIUM: "#72a8ff",
  LOW: "#5dd7c4",
  NONE: "#a3b2c5",
  UNKNOWN: "#bd9afb",
};
const names = {
  CRITICAL: "严重",
  HIGH: "高危",
  MEDIUM: "中危",
  LOW: "低危",
  NONE: "无",
  UNKNOWN: "未知",
  OPEN: "待处理",
  TRIAGE: "排查中",
  FIXED: "已修复",
  DISMISSED: "不受影响",
  DONE: "已完成",
  NEW: "新增",
  SUCCESS: "成功",
  FAILED: "失败",
  UNCHANGED: "未变化",
};
let w,
  page,
  sid,
  ref,
  q = "",
  eco = "",
  sev = "",
  flag = false,
  pn = 0,
  timer,
  kind = "sql",
  busy = false;
const icon = (k) => `<svg viewBox="0 0 24 24"><path d="${pages[k][2]}"/></svg>`;
const tag = (s, c) =>
  `<span class="tag" style="--t:${c || colors[s] || (s === "FAILED" ? "var(--rose)" : s === "OPEN" ? "var(--gold)" : "var(--a)")}">${esc(names[s] || s)}</span>`;
const btn = (a, t, id = "", cls = "") =>
  `<button data-act="${a}" data-id="${esc(id)}" class="${cls}">${esc(t)}</button>`;
const link = (a, t, id) => btn(a, t, id, "link");
const table = (heads, rows) =>
  rows.length
    ? `<div class="scroll"><table><thead><tr>${heads.map((h) => "<th>" + esc(h) + "</th>").join("")}</tr></thead><tbody>${rows.map((r) => "<tr>" + r.map((v) => "<td>" + v + "</td>").join("") + "</tr>").join("")}</tbody></table></div>`
    : '<div class="empty">暂无匹配记录</div>';
const g = (id) => w.graphs.find((x) => x.id === +id),
  v = (id) => w.versions.find((x) => x.id === +id);
const opts = (pairs, val) =>
  pairs
    .map(
      ([k, s]) =>
        `<option value="${esc(k)}" ${String(k) === String(val) ? "selected" : ""}>${esc(s)}</option>`,
    )
    .join("");
const services = () =>
  `<select aria-label="服务" id="service">${opts(
    w.graphs.map((x) => [x.id, x.name]),
    sid,
  )}</select>`;
const card = (title, body, extra = "") =>
  `<div class="card"><div class="row"><h2>${title}</h2>${extra}</div>${body}</div>`;
const title = (label, desc, actions = "") =>
  `<div class="title"><div><span class="kicker">${pages[page][1]}</span><h1>${label}</h1><p>${desc}</p></div><div class="actions">${actions}</div></div>`;
const modal = (label, body) => {
  $("#modal").innerHTML =
    `<div class="row"><h2>${esc(label)}</h2>${btn("close", "关闭 ×")}</div><div class="stack">${body}</div>`;
  $("dialog").showModal();
};
function toast(text) {
  clearTimeout(timer);
  $("#toast").textContent = text;
  $("#toast").hidden = false;
  timer = setTimeout(() => ($("#toast").hidden = true), 4600);
}
async function api(path, data) {
  const r = await fetch(
    "/api/" + path,
    data === undefined
      ? {}
      : {
          method: "POST",
          headers: { "Content-Type": "application/json", "X-ChainLens": "1" },
          body: JSON.stringify(data),
        },
  );
  const x = await r.json();
  if (!r.ok) throw Error(x.error || "请求失败");
  return x;
}
function feed(batches) {
  return (
    batches
      .map(
        (b) =>
          `<div class="feed"><strong>${esc(b.kind)}</strong><span>${tag(b.status)}</span><small>${b.created_at.slice(5, 16).replace("T", " ")}</small></div>`,
      )
      .join("") || "<p>暂无采集记录</p>"
  );
}
function trend() {
  const top = Math.max(2, ...w.trend.flatMap((t) => t.slice(1))),
    x = (i) => 30 + i * 42,
    y = (n) => 176 - (n * 150) / top;
  return `<svg class="chart" role="img" aria-label="近十四天关联与修复数量" viewBox="0 0 600 216"><defs><linearGradient id="shade" x1="0" y1="0" x2="0" y2="1"><stop stop-color="#70a9ff" stop-opacity=".32"/><stop offset="1" stop-color="#70a9ff" stop-opacity="0"/></linearGradient></defs>
 ${Array.from({ length: Math.min(5, top + 1) }, (_, i) =>
   Math.round((i * top) / Math.min(4, top)),
 )
   .map(
     (n) =>
       `<path d="M30 ${y(n)}H576" stroke="#28384f" stroke-dasharray="4 4"/><text x="4" y="${y(n) + 4}">${n}</text>`,
   )
   .join("")}
 ${[1, 2]
   .map((j, i) => {
     const points = w.trend.map((t, k) => x(k) + "," + y(t[j])).join(" "),
       color = i ? "#43dbc2" : "#70a9ff";
     return (
       (i
         ? ""
         : `<polygon points="30,176 ${points} 576,176" fill="url(#shade)"/>`) +
       `<polyline points="${points}" stroke="${color}" stroke-width="2.5" fill="none" stroke-linejoin="round"/>` +
       w.trend
         .map(
           (t, k) =>
             `<circle cx="${x(k)}" cy="${y(t[j])}" r="3.6" fill="#101b2b" stroke="${color}" stroke-width="2"><title>${t[0]} · ${i ? "修复" : "新增"} ${t[j]}</title></circle>`,
         )
         .join("")
     );
   })
   .join("")}
 ${w.trend.map((t, i) => (i % 2 === 0 || i === 13 ? `<text x="${x(i)}" y="205" text-anchor="middle">${t[0].slice(5).replace("-", "/")}</text>` : "")).join("")}</svg>`;
}
function overview() {
  const s = w.stats,
    total = w.findings.length;
  let n = 0,
    parts = [],
    legend = "";
  for (const [key, c] of Object.entries(colors)) {
    const count = w.findings.filter((f) => f.severity === key).length;
    if (count)
      parts.push(`${c} ${(n / total) * 100}% ${((n + count) / total) * 100}%`);
    n += count;
    legend += `<div class="row"><span><i class="dot" style="color:${c}"></i>${names[key]}</span><b>${count}</b></div>`;
  }
  const risks = [...new Set(w.findings.map((f) => f.version_id))]
    .map((id) => {
      const fs = w.findings.filter((f) => f.version_id === id);
      return {
        p: v(id),
        f: fs[0],
        n: new Set(fs.map((f) => f.snapshot_id)).size,
      };
    })
    .sort(
      (a, b) =>
        Object.keys(colors).indexOf(a.f.severity) -
          Object.keys(colors).indexOf(b.f.severity) || b.n - a.n,
    );
  return (
    title(
      "供应链风险总览",
      `${w.demo ? "案例库 · 服务与公告为合成数据" : "工作库 · 当前生效清单"}　/　${s.synced} 个服务${w.demo ? "有案例记录" : "已同步 OSV"}`,
      '<a class="button" href="/api/weekly">↓ 导出周报</a>' +
        btn("import", "＋ 导入清单", "", "primary"),
    ) +
    '<div class="grid">' +
    [
      ["组件版本", s.versions, "packages", "跨生态去重", "#43dbc2"],
      ["依赖关系", s.edges, "graph", "当前快照直接边", "#70a9ff"],
      [
        "关联公告",
        s.advisories,
        "impact",
        s.pending + " 项关联待处理",
        "#fa8297",
      ],
      [
        "潜在影响服务",
        s.impacted,
        "quality",
        "共 " + s.services + " 个纳管服务",
        "#ba9bff",
      ],
    ]
      .map(
        ([t, num, k, sub, c]) =>
          `<div class="metric card"><div class="row">${t}<span class="symbol" style="color:${c}">${icon(k)}</span></div><b>${num}</b><small>${sub}</small></div>`,
      )
      .join("") +
    '</div><div class="grid split">' +
    card(
      "关联与修复趋势",
      trend(),
      '<small><i class="dot" style="color:var(--blue)"></i>首次关联　<i class="dot" style="color:var(--a)"></i>人工修复　近 14 日</small>',
    ) +
    card(
      "风险等级分布",
      `<div class="distribution"><div class="donut" style="background:${parts.length ? "conic-gradient(" + parts.join(",") + ")" : "#263447"}"><div><b>${total}</b><small>有效关联</small></div></div><div class="legend">${legend}</div></div>`,
    ) +
    card(
      "重点组件 · Top 5",
      table(
        ["组件", "版本", "公告", "最高等级", "涉及服务"],
        risks
          .slice(0, 5)
          .map(({ p, f, n }) => [
            link("package", p.name, p.id),
            esc(p.version),
            link("finding", f.code, f.id),
            tag(f.severity),
            n,
          ]),
      ),
      '<a href="#impact">全部关联 →</a>',
    ) +
    card(
      "最近批次",
      feed(w.batches.slice(0, 5)),
      '<a href="#quality">采集与质检 →</a>',
    ) +
    "</div>"
  );
}
function list() {
  const impact = page === "impact";
  const filter = impact
    ? opts(
        [["", "全部等级"], ...Object.keys(colors).map((k) => [k, names[k]])],
        sev,
      )
    : opts(
        [["", "全部生态"], ...["npm", "Maven", "PyPI"].map((s) => [s, s])],
        eco,
      );
  const search = `<div class="actions bar"><input id="filter" value="${esc(q)}" placeholder="组件、服务、公告或描述" aria-label="搜索"><select id="scope" aria-label="筛选">${filter}</select><label><input type="checkbox" id="flag" ${flag ? "checked" : ""}> ${impact ? "仅待处理" : "仅有关联"}</label></div>`;
  return (
    title(
      impact ? "漏洞影响分析" : "组件与构建清单",
      impact
        ? "按服务与版本核实公告。关联不代表实际可利用。"
        : "按精确版本归并组件，保留不同清单中的引用。",
      impact
        ? w.demo
          ? tag("案例研判")
          : services() + btn("sync", "同步 OSV", "", "primary")
        : btn("import", "＋ 导入清单", "", "primary"),
    ) +
    '<div class="stack"><div class="card">' +
    search +
    '<div id="list"></div></div>' +
    (impact
      ? card(
          "研判与工单记录",
          table(
            ["UTC", "对象", "经办人", "状态", "说明"],
            w.events.map((e) => [
              e.created_at.slice(0, 16),
              e.finding_id ? "关联 #" + e.finding_id : "工单 #" + e.ticket_id,
              esc(e.actor),
              tag(e.after_state),
              esc(e.note),
            ]),
          ),
        )
      : card(
          "清单历史",
          table(
            [
              "服务",
              "快照",
              "导入时间 UTC",
              "基线",
              "最近同步 UTC",
              "原始清单",
            ],
            w.history.map((x) => [
              esc(x.name),
              "#" + x.id,
              x.created.slice(0, 16),
              x.active ? tag("生效") : "历史",
              x.synced?.slice(0, 16) || "未同步",
              `<a href="/api/snapshots/${x.id}/sbom">下载 JSON</a>`,
            ]),
          ),
        )) +
    "</div>"
  );
}
function renderList() {
  const impact = page === "impact";
  const matches = (...xs) =>
    xs.flat().join(" ").toLowerCase().includes(q.toLowerCase());
  let rows, headers;
  if (impact) {
    headers = ["公告", "组件", "服务", "等级", "基础分", "状态", ""];
    rows = w.findings
      .filter(
        (f) =>
          (!sev || f.severity === sev) &&
          (!flag || ["OPEN", "TRIAGE"].includes(f.state)) &&
          matches(
            f.code,
            f.aliases,
            f.summary,
            v(f.version_id).name,
            g(f.snapshot_id).name,
          ),
      )
      .map((f) => [
        link("finding", f.code, f.id),
        esc(v(f.version_id).name),
        esc(g(f.snapshot_id).name),
        tag(f.severity),
        f.score ?? "—",
        tag(f.state),
        btn("finding", "研判", f.id),
      ]);
  } else {
    headers = ["组件", "版本", "生态", "许可证", "服务", "公告"];
    rows = w.versions.flatMap((p) => {
      const fs = w.findings.filter((f) => f.version_id === p.id);
      if (
        (eco && p.eco !== eco) ||
        (flag && !fs.length) ||
        !matches(
          p.name,
          p.version,
          p.uses.map((u) => g(u.sid).name + " " + u.description),
          fs.map((f) => f.code + " " + f.aliases.join(" ")),
        )
      )
        return [];
      return [
        [
          link("package", p.name, p.id),
          esc(p.version),
          esc(p.eco),
          esc([...new Set(p.uses.map((u) => u.license))].join(" / ")),
          new Set(p.uses.map((u) => u.sid)).size,
          new Set(fs.map((f) => f.code)).size,
        ],
      ];
    });
  }
  const pages = Math.max(1, Math.ceil(rows.length / 10));
  pn = Math.min(pages - 1, Math.max(0, pn));
  $("#list").innerHTML =
    table(headers, rows.slice(pn * 10, pn * 10 + 10)) +
    `<div class="pager"><small>共 ${rows.length} 条 · ${pn + 1} / ${pages}</small>${btn("prev", "‹ 上一页")}${btn("next", "下一页 ›")}</div>`;
}
function quality() {
  const recent = w.batches.filter(
    (b) => !["SBOM", "DEMO", "OSV"].includes(b.kind),
  );
  const catalog = ["npm", "PyPI", "Maven", "GitHub", "deps.dev", "NVD"];
  return (
    title(
      "数据质量与采集",
      "采集固定公开样本。清单内版本仅通过漏洞影响页单独同步。",
      btn("collect", "采集公开数据", "", "primary"),
    ) +
    '<div class="stack">' +
    card(
      "公开数据源",
      table(
        ["来源", "最近批次", "最新成功记录", "检查时间 UTC", "原文"],
          catalog.map((key) => {
            const r = w.sources.find((record) => record.source === key);
            const last = recent.find((b) => b.kind === key);
            return [
              r ? `<a href="${esc(r.url)}" target="_blank" rel="noreferrer">${key} ↗</a>` : key,
              tag(last?.status || (r ? "已留存" : "未采集")),
              esc(r?.summary || last?.message || "—"),
              r?.checked_at.slice(0, 19) || "—",
              r ? `<a href="/api/sources/${r.id}" title="${r.digest}">下载 JSON</a>` : "—",
            ];
          }),
      ),
      tag(w.sources.length + " / 6 已留存"),
    ) +
    card(
      "质量问题",
      table(
        ["服务", "引用", "规则", "状态", ""],
        w.issues.map((i, k) => [
          esc(g(i.snapshot_id).name),
          esc(i.ref),
          esc(i.rule),
          i.ticket ? tag(i.ticket.state) : "未建单",
          btn("ticket", i.ticket ? "处理" : "创建工单", k),
        ]),
      ),
      tag(w.issues.length + " 项"),
    ) +
    card(
      "采集批次 · 最近 60 次",
      table(
        ["UTC", "来源", "状态", "写入数", "说明"],
        w.batches.map((b) => [
          b.created_at.slice(0, 19),
          esc(b.kind),
          tag(b.status),
          b.count,
          esc(b.message),
        ]),
      ),
    ) +
    "</div>"
  );
}
function lab() {
  return (
    title(
      "查询实验室",
      "递归可达性与最短路径使用当前快照，执行时间包括数据库读取。",
    ) +
    '<div class="stack">' +
    card(
      "只读模板",
      `<div class="actions"><select id="kind">${opts(
        [
          ["sql", "SQL · 递归 CTE"],
          ["path", "BFS · 最短路径"],
          ["search", "SQL · 包名检索"],
          ["neo", "Neo4j · 跳数核验"],
        ],
        kind,
      )}</select>${kind === "neo" ? services() : kind === "search" ? '<input id="keyword" placeholder="包名关键字">' : ""}${btn("run", kind === "neo" ? "投影并核验" : "执行查询", "", "primary")}</div><div id="result"><p>${kind === "neo" ? (w.neo ? "临时写入节点序号和边，完成后事务回滚。" : "尚未配置 Neo4j，请参阅 README。") : "点击执行查询查看模板和结果。"}</p></div>`,
    ) +
    "</div>"
  );
}
async function run() {
  const dest = $("#result");
  if (kind === "neo" && !sid) throw Error("请先导入清单");
  dest.textContent = "查询中…";
  try {
    const r =
      kind === "neo"
        ? await api("snapshots/" + sid + "/verify", {})
        : await api(
            "lab?kind=" +
              kind +
              "&q=" +
              encodeURIComponent($("#keyword")?.value || ""),
          );
    dest.innerHTML =
      `<pre>${esc(r.template)}</pre><div class="row"><p>${r.rows.length} 条结果 · ${r.ms} ms</p>${r.consistent === undefined ? "" : r.consistent ? tag("跳数一致") : tag("结果有差异", "var(--rose)")}</div>` +
      table(
        r.columns,
        r.rows.map((row) => row.map((x) => esc(x ?? "不可达"))),
      );
  } catch (e) {
    dest.textContent = e.message;
  }
}
function design() {
  return (
    title(
      "架构与数据库设计",
      "单实例 Flask 与 Waitress，SQLAlchemy 事务管理，SVG 依赖可视化。",
    ) +
    '<div class="stack">' +
    card(
      "数据流",
      `<p>公开 API → 条件请求与内容去重 → 来源快照与采集日志</p><p>CycloneDX 1.6 → 包和版本对齐 → 生效快照 → OSV 公告关联 → 人工复核</p><p>关系库 BFS → Neo4j 临时图 → 逐节点核验 → 回滚临时事务</p>`,
    ) +
    card(
      "运行配置",
      `<p>${w.database === "mysql" ? "MySQL · cl_service_stats 视图、cl_service_report 存储过程与 cl_activation_trigger 触发器" : "SQLite · 本地事务维护基线历史"} / Neo4j ${w.neo ? "已配置，查询实验室可验证" : "未配置"}</p><div class="actions">${w.tables.map((t) => tag(t, "var(--blue)")).join("")}</div>`,
    ) +
    card(
      "基线审计",
      table(
        ["时间 UTC", "服务编号", "原快照", "新快照"],
        w.activations.map((a) => [
          a.created_at.slice(0, 19),
          a.service_id,
          a.old_id ?? "—",
          a.new_id,
        ]),
      ),
    ) +
    "</div>"
  );
}
function render() {
  page = Object.hasOwn(pages, location.hash.slice(1))
    ? location.hash.slice(1)
    : "home";
  if (!g(sid)) sid = w.graphs.at(-1)?.id;
  $("#crumb").innerHTML = "高级数据库开发　/　" + pages[page][0];
  $("nav").innerHTML = Object.entries(pages)
    .map(
      ([k, p], i) =>
        (i === 0
          ? "<small>分析视图</small>"
          : i === 4
            ? "<small>数据与查询</small>"
            : "") +
        `<a href="#${k}" class="${page === k ? "current" : ""}">${icon(k)}${p[0]}</a>`,
    )
    .join("");
  $("#db").innerHTML =
    `<span class="highlight"><i class="dot"></i>${w.database === "mysql" ? "MySQL" : "SQLite"} · ${w.demo ? "案例库" : "工作库"}</span><small>UTC ${w.time.slice(0, 16).replace("T", " ")}</small>`;
  const graph = () =>
    title(
      "依赖知识图谱",
      "拖动节点调整布局，滚轮缩放，选中节点查看最短路径。",
      services(),
    ) + '<div id="canvas"></div>';
  $("#view").innerHTML = {
    home: overview,
    quality,
    lab,
    design,
    graph,
    packages: list,
    impact: list,
  }[page]();
  if (page === "graph")
    mountGraph({
      g: g(sid),
      ref,
      esc,
      v,
      btn,
      link,
      tag,
      colors,
      findings: w.findings.filter((f) => f.snapshot_id === sid),
    });
  if ($("#list")) renderList();
  if (page === "lab" && kind === "sql") run();
}
async function reload() {
  try {
    w = await api("workspace");
    render();
  } catch (e) {
    $("#view").innerHTML =
      "<p>加载失败 · " + esc(e.message) + "</p>" + btn("reload", "重试");
  }
}
function go(key, search = "") {
  q = search;
  flag = false;
  eco = "";
  sev = "";
  pn = 0;
  if (page === key) render();
  else location.hash = key;
}
function detail(id) {
  const p = v(id);
  modal(
    p.name + " @ " + p.version,
    p.uses
      .map(
        (u, k) =>
          `<div class="card"><h3>${esc(g(u.sid).name)}</h3><p>${esc(u.ref)} · ${esc(u.license)}</p><p>${esc(u.description)}</p>${link("jump", "在图谱中查看 →", p.id + "-" + k)}</div>`,
      )
      .join(""),
  );
}
function form(states, type, index) {
  return `<form class="stack" id="action" data-type="${type}" data-id="${index}"><label>变更状态<select name="state">${opts(states.map((s) => [s, names[s]]))}</select></label><label>经办人<input required name="actor" maxlength="60"></label><label>处置依据<textarea required name="note" maxlength="500"></textarea></label><p id="err"></p><button class="primary">保存记录</button></form>`;
}
function finding(id) {
  const f = w.findings.find((x) => x.id === +id),
    p = v(f.version_id),
    graph = g(f.snapshot_id);
  const path = graph.nodes
    .filter((n) => n.version_id === p.id && n.path.length)
    .sort((a, b) => a.path.length - b.path.length)[0]?.path;
  const steps = {
    OPEN: ["TRIAGE"],
    TRIAGE: ["FIXED", "DISMISSED"],
    FIXED: ["TRIAGE"],
    DISMISSED: ["TRIAGE"],
  };
  modal(
    f.code + " · 关联 #" + f.id,
    `<div>${tag(f.severity)} ${tag(f.state)}　${esc(f.score ?? "无评分")} · ${esc(f.aliases.join(" / "))} ${f.source === "OSV" ? '<a target="_blank" rel="noopener noreferrer" href="https://osv.dev/vulnerability/' + encodeURIComponent(f.code) + '">OSV 原文 ↗</a>' : "合成案例"}</div><p>${esc(f.summary)}</p><div class="card"><h3>${esc(graph.name)} · ${esc(p.name)} @ ${esc(p.version)}</h3><p>${path ? esc(path.join(" → ")) : "路径未知"}</p><p>修复候选（需核对分支）　${esc(f.fixed.join(" / ") || "未知")}</p></div>` +
      form(steps[f.state], "finding", id),
  );
}
document.addEventListener("submit", async (e) => {
  e.preventDefault();
  const el = e.target,
    t = el.dataset.type,
    id = +el.dataset.id;
  const x = t === "ticket" ? w.issues[id] : w.findings.find((f) => f.id === id);
  const fields =
    t === "ticket"
      ? {
          snapshot_id: x.snapshot_id,
          ref: x.ref,
          rule: x.rule,
          revision: x.ticket?.revision || 0,
        }
      : { revision: x.revision };
  try {
    await api(t === "ticket" ? "tickets" : "findings/" + id, {
      ...fields,
      ...Object.fromEntries(new FormData(el)),
    });
    $("dialog").close();
    await reload();
    toast("状态已更新，记录已保存");
  } catch (err) {
    $("#err").textContent = err.message;
  }
});
async function job(label, fn) {
  if (busy) return toast("已有任务在执行");
  busy = true;
  toast(label + "…");
  try {
    const msg = await fn();
    toast(msg);
  } catch (e) {
    toast(e.message);
  } finally {
    busy = false;
    await reload();
  }
}
document.addEventListener("click", async (e) => {
  const b = e.target.closest("[data-act]");
  if (!b) return;
  const a = b.dataset.act,
    id = b.dataset.id;
  if (a === "close") $("dialog").close();
  if (a === "reload") await reload();
  if (a === "import") $("#file").click();
  if (a === "package") detail(id);
  if (a === "finding") finding(id);
  if (a === "ticket") {
    const i = w.issues[id];
    modal(
      i.rule + " · " + i.ref,
      form([i.ticket?.state === "OPEN" ? "DONE" : "OPEN"], "ticket", id),
    );
  }
  if (a === "jump") {
    const [pid, index] = id.split("-"),
      use = v(pid).uses[index];
    sid = use.sid;
    ref = use.ref;
    $("dialog").close();
    go("graph");
  }
  if (a === "prev" || a === "next") {
    pn += a === "prev" ? -1 : 1;
    renderList();
  }
  if (a === "run") await run();
  if (a === "collect" || a === "sync") {
    if (a === "sync" && !sid) return toast("请先导入清单");
    if (
      a === "sync" &&
      !confirm(
        "将向 OSV 发送 " +
          g(sid).name +
          " 的组件名称、生态和版本。确认已获授权并同步？",
      )
    )
      return;
    b.disabled = true;
    b.textContent = "处理中…";
    await job("正在获取数据", async () => {
      if (a === "collect") {
        const r = await api("collect", {}),
          failed = r.results.filter((x) => x.status === "FAILED");
        return failed.length
          ? "未更新 · " + failed.map((x) => x.source).join("、")
          : "六个来源已检查";
      }
      const r = await api("snapshots/" + sid + "/sync", { confirm: true });
      return "OSV 已同步 · " + r.count + " 项关联";
    });
  }
});
document.addEventListener("change", (e) => {
  const x = e.target;
  if (x.id === "service") {
    sid = +x.value;
    ref = undefined;
    render();
  }
  if (x.id === "scope") {
    if (page === "impact") sev = x.value;
    else eco = x.value;
    pn = 0;
    renderList();
  }
  if (x.id === "flag") {
    flag = x.checked;
    pn = 0;
    renderList();
  }
  if (x.id === "kind") {
    kind = x.value;
    render();
  }
});
document.addEventListener("input", (e) => {
  if (e.target.id === "filter") {
    q = e.target.value;
    pn = 0;
    renderList();
  }
});
$("#file").onchange = async (e) => {
  const file = e.target.files[0];
  e.target.value = "";
  if (!file) return;
  if (file.size > 2097152) return toast("文件超过 2 MiB");
  await job("正在校验", async () => {
    const doc = JSON.parse(await file.text());
    const result = await api("imports", doc);
    sid = result.snapshot_id;
    ref = undefined;
    return "已切换到快照 #" + sid;
  });
};
$("#global input").onkeydown = (e) => {
  if (e.key !== "Enter" || !w) return;
  const term = e.target.value.trim();
  e.target.value = "";
  go(/^(CVE|GHSA|DEMO)-/i.test(term) ? "impact" : "packages", term);
};
window.onhashchange = () => {
  if (w) {
    render();
    window.scrollTo(0, 0);
  }
};
$("nav").onclick = () => {
  q = eco = sev = "";
  flag = false;
  pn = 0;
  ref = undefined;
};
reload();
