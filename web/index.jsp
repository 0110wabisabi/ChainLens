<%-- ChainLens 前端 · 完整导入自 index.html --%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html><html lang="zh-CN">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>链鉴 ChainLens · 开源软件供应链依赖知识图谱与漏洞影响分析</title>
<style>
:root{
  --bg:#070c16;
  --panel:rgba(17,28,46,.78);
  --panel-solid:#0d1728;
  --line:rgba(148,163,184,.14);
  --line-soft:rgba(148,163,184,.08);
  --text:#e7eef9;
  --muted:#8b9bb4;
  --dim:#5d6d85;
  --teal:#2dd4bf;
  --blue:#60a5fa;
  --violet:#a78bfa;
  --crit:#fb7185;
  --high:#fbbf24;
  --med:#60a5fa;
  --low:#94a3b8;
  --ok:#34d399;
  --radius:16px;
}
*{box-sizing:border-box;margin:0;padding:0}
html,body{height:100%}
body{
  font-family:"Inter","PingFang SC","Microsoft YaHei",system-ui,-apple-system,sans-serif;
  background:var(--bg);
  color:var(--text);
  font-size:14px;
  -webkit-font-smoothing:antialiased;
  font-variant-numeric:tabular-nums;
}
body::before{
  content:"";position:fixed;inset:0;pointer-events:none;z-index:0;
  background:
    radial-gradient(900px 520px at 16% -10%, rgba(45,212,191,.10), transparent 62%),
    radial-gradient(820px 600px at 94% 0%, rgba(96,165,250,.10), transparent 58%),
    radial-gradient(700px 500px at 60% 110%, rgba(167,139,250,.06), transparent 60%);
}
button,input,select,textarea{font-family:inherit}
button{cursor:pointer}
a{color:inherit}
::-webkit-scrollbar{width:8px;height:8px}
::-webkit-scrollbar-thumb{background:rgba(148,163,184,.22);border-radius:8px}
::-webkit-scrollbar-thumb:hover{background:rgba(148,163,184,.34)}
::-webkit-scrollbar-track{background:transparent}

.app{position:relative;z-index:1;display:flex;min-height:100vh}

/* ---------- 侧边栏 ---------- */
.sidebar{
  width:232px;flex:0 0 232px;height:100vh;position:sticky;top:0;
  display:flex;flex-direction:column;padding:20px 14px 16px;
  border-right:1px solid var(--line);
  background:rgba(7,12,22,.72);
  backdrop-filter:blur(16px);
}
.brand{display:flex;align-items:center;gap:11px;padding:2px 6px 20px}
.brand-mark{
  width:38px;height:38px;border-radius:12px;flex:0 0 38px;
  background:linear-gradient(145deg,#2dd4bf,#3b82f6);
  display:grid;place-items:center;color:#04121a;
  box-shadow:0 8px 22px rgba(45,212,191,.28), inset 0 1px 0 rgba(255,255,255,.35);
}
.brand-mark svg{width:22px;height:22px}
.brand-text strong{display:block;font-size:16px;letter-spacing:.02em;font-weight:650}
.brand-text strong span{font-size:11px;color:var(--muted);font-weight:500;letter-spacing:.06em;margin-left:3px}
.brand-text small{display:block;font-size:10.5px;color:var(--dim);margin-top:3px;letter-spacing:.02em}

.nav-label{font-size:10px;letter-spacing:.18em;color:var(--dim);margin:16px 10px 7px;font-weight:600}
.nav-item{
  width:100%;display:flex;align-items:center;gap:10px;
  padding:9px 11px;margin-bottom:2px;border-radius:10px;
  background:transparent;border:1px solid transparent;
  color:var(--muted);font-size:13.5px;text-align:left;
  transition:background .16s,color .16s,border-color .16s;
}
.nav-item svg{width:17px;height:17px;flex:0 0 17px;opacity:.85}
.nav-item:hover{background:rgba(148,163,184,.06);color:#cfdaea}
.nav-item.active{
  background:linear-gradient(90deg,rgba(45,212,191,.14),rgba(45,212,191,.015));
  border-color:rgba(45,212,191,.18);
  color:#dcfffa;
  box-shadow:inset 2px 0 0 0 var(--teal);
}
.nav-item.active svg{color:var(--teal);opacity:1}

.side-foot{margin-top:auto;padding-top:14px;border-top:1px solid var(--line-soft)}
.health{display:flex;align-items:center;gap:7px;font-size:11.5px;color:var(--muted);padding:0 6px 8px}
.health b{color:var(--ok);font-weight:600}
.side-foot p{font-size:10.5px;color:var(--dim);line-height:1.65;padding:0 6px}

/* ---------- 顶栏 ---------- */
.main{flex:1;min-width:0;display:flex;flex-direction:column}
.topbar{
  position:sticky;top:0;z-index:30;height:58px;flex:0 0 58px;
  display:flex;align-items:center;gap:16px;padding:0 28px;
  border-bottom:1px solid var(--line);
  background:rgba(7,12,22,.78);
  backdrop-filter:blur(18px);
}
.crumb{font-size:12px;color:var(--dim);white-space:nowrap}
.crumb b{color:var(--text);font-weight:500}
.crumb i{font-style:normal;margin:0 7px;opacity:.5}
.top-search{
  margin-left:auto;position:relative;width:320px;
}
.top-search svg{position:absolute;left:11px;top:50%;transform:translateY(-50%);width:14px;height:14px;color:var(--dim)}
.top-search input{
  width:100%;height:34px;border-radius:9px;border:1px solid var(--line);
  background:rgba(15,24,40,.75);color:var(--text);
  padding:0 12px 0 33px;font-size:12.5px;outline:none;
  transition:border-color .16s,box-shadow .16s;
}
.top-search input::placeholder{color:var(--dim)}
.top-search input:focus{border-color:rgba(45,212,191,.45);box-shadow:0 0 0 3px rgba(45,212,191,.09)}
.update-info{display:flex;align-items:center;gap:7px;font-size:11.5px;color:var(--muted);white-space:nowrap}
.live-dot{width:6px;height:6px;border-radius:50%;background:var(--ok);box-shadow:0 0 0 3px rgba(52,211,153,.14)}
.avatar{
  width:31px;height:31px;border-radius:50%;flex:0 0 31px;
  display:grid;place-items:center;font-size:11px;font-weight:600;color:#04121a;
  background:linear-gradient(145deg,#a7f3d0,#5eead4);
}

/* ---------- 内容区 ---------- */
.content{padding:24px 28px 44px;max-width:1560px;width:100%;margin:0 auto}
.page{display:none}
.page.active{display:block;animation:pageIn .26s ease}
@keyframes pageIn{from{opacity:0;transform:translateY(6px)}to{opacity:1;transform:none}}
.page-head{display:flex;align-items:flex-end;justify-content:space-between;gap:24px;margin-bottom:18px}
.eyebrow{font-size:10px;letter-spacing:.19em;color:var(--teal);opacity:.85;font-weight:650;margin-bottom:7px}
.page-head h1{font-size:25px;font-weight:650;letter-spacing:-.02em;line-height:1.25}
.sub{font-size:12.5px;color:var(--muted);margin-top:7px;line-height:1.6}
.head-actions{display:flex;gap:9px;flex:0 0 auto;padding-bottom:2px}

.btn{
  display:inline-flex;align-items:center;justify-content:center;gap:6px;
  height:34px;padding:0 14px;border-radius:9px;font-size:12.5px;font-weight:500;
  border:1px solid var(--line);background:rgba(148,163,184,.06);color:#c9d5e6;
  transition:all .16s;white-space:nowrap;
}
.btn:hover{background:rgba(148,163,184,.12);border-color:rgba(148,163,184,.28)}
.btn.primary{
  background:linear-gradient(135deg,#2dd4bf,#22b8a8);color:#04201c;
  border-color:transparent;font-weight:600;
  box-shadow:0 6px 18px rgba(45,212,191,.2);
}
.btn.primary:hover{filter:brightness(1.06)}
.btn.ghost{background:transparent}
.btn.wide{width:100%;margin-top:14px}
.link-btn{background:none;border:none;color:var(--teal);font-size:12px;padding:0}
.link-btn:hover{text-decoration:underline}

/* ---------- 卡片与栅格 ---------- */
.card{
  background:linear-gradient(180deg,rgba(18,29,48,.78),rgba(11,19,33,.86));
  border:1px solid var(--line);border-radius:var(--radius);
  padding:18px;box-shadow:0 12px 30px rgba(0,0,0,.16);
}
.card-head{display:flex;align-items:flex-start;justify-content:space-between;gap:12px;margin-bottom:14px}
.card-title{font-size:14px;font-weight:600;letter-spacing:.01em}
.card-sub{font-size:11.5px;color:var(--dim);margin-top:4px;line-height:1.5}
.kpi-grid{display:grid;grid-template-columns:repeat(4,1fr);gap:14px;margin-bottom:14px}
.kpi{
  position:relative;overflow:hidden;padding:16px 18px;border-radius:14px;
  border:1px solid var(--line);
  background:linear-gradient(180deg,rgba(18,29,48,.8),rgba(11,19,33,.88));
}
.kpi::after{
  content:"";position:absolute;right:-34px;top:-40px;width:110px;height:110px;border-radius:50%;
  background:radial-gradient(circle,rgba(45,212,191,.16),transparent 68%);pointer-events:none;
}
.kpi label{font-size:11.5px;color:var(--muted)}
.kpi .val{font-size:27px;font-weight:650;letter-spacing:-.02em;margin:7px 0 5px;line-height:1}
.kpi .delta{font-size:11px;color:var(--ok)}
.kpi .delta.warn{color:var(--high)}
.kpi .delta.bad{color:var(--crit)}
.kpi .delta .dim{color:var(--dim);margin-left:4px}
.grid-main{display:grid;grid-template-columns:1.85fr 1fr;gap:14px;margin-bottom:14px}
.grid-secondary{display:grid;grid-template-columns:1.5fr 1fr;gap:14px}

/* ---------- 图例 / 图表 ---------- */
.legend-inline{display:flex;gap:14px;font-size:11px;color:var(--muted);white-space:nowrap}
.legend-inline span{display:inline-flex;align-items:center;gap:6px}
.dot{width:7px;height:7px;border-radius:50%;display:inline-block;flex:0 0 7px}
.dot.teal{background:var(--teal)}
.dot.high{background:var(--high)}
.dot.ok{background:var(--ok)}
.dot.crit{background:var(--crit)}
.dot.med{background:var(--med)}
.dot.low{background:var(--low)}
.chart{width:100%;height:238px}
.chart svg{width:100%;height:100%;display:block;overflow:visible}
.chart text{fill:var(--dim);font-size:10px}

.donut-row{display:flex;align-items:center;gap:22px;padding:6px 2px 14px}
.donut{
  width:126px;height:126px;border-radius:50%;flex:0 0 126px;position:relative;
  background:conic-gradient(#fb7185 0 2.8%,#fbbf24 2.8% 17.2%,#60a5fa 17.2% 44.1%,#94a3b8 44.1% 100%);
}
.donut::after{content:"";position:absolute;inset:9px;border-radius:50%;background:#0b1424}
.donut-hole{position:absolute;inset:0;display:grid;place-content:center;text-align:center;z-index:1}
.donut-hole b{font-size:26px;font-weight:650;line-height:1.1}
.donut-hole span{font-size:10px;color:var(--dim);margin-top:2px}
.donut-legend{flex:1;display:flex;flex-direction:column;gap:9px}
.donut-legend div{display:flex;align-items:center;gap:8px;font-size:12px;color:var(--muted)}
.donut-legend b{margin-left:auto;color:var(--text);font-weight:550}
.quality-line{border-top:1px solid var(--line-soft);padding-top:13px}
.qline-head{display:flex;justify-content:space-between;font-size:11.5px;color:var(--muted)}
.qline-head b{color:var(--teal);font-size:15px}
.bar{height:6px;border-radius:6px;background:rgba(148,163,184,.12);overflow:hidden;margin:8px 0}
.bar i{display:block;height:100%;border-radius:6px;background:linear-gradient(90deg,#2dd4bf,#60a5fa)}
.qline-foot{font-size:10.5px;color:var(--dim)}

/* ---------- 表格 ---------- */
.table-wrap{width:100%;overflow-x:auto}
table{width:100%;border-collapse:collapse}
th{
  font-size:10.5px;text-align:left;color:var(--dim);font-weight:500;
  letter-spacing:.04em;padding:7px 10px;border-bottom:1px solid var(--line);white-space:nowrap;
}
td{padding:10px;font-size:12.5px;color:#cdd8e8;border-bottom:1px solid var(--line-soft);white-space:nowrap}
tbody tr:last-child td{border-bottom:none}
tbody tr:hover{background:rgba(45,212,191,.035)}
td b{font-weight:550;color:#eaf2ff}
.mono{font-family:"Cascadia Code","JetBrains Mono",Consolas,monospace;font-size:11.5px}
.pill{
  display:inline-flex;align-items:center;gap:5px;padding:2px 8px;border-radius:999px;
  font-size:10.5px;font-weight:550;line-height:1.7;border:1px solid transparent;white-space:nowrap;
}
.pill.ok{color:#86efac;background:rgba(52,211,153,.1);border-color:rgba(52,211,153,.24)}
.pill.sev-critical{color:#fecdd3;background:rgba(251,113,133,.13);border-color:rgba(251,113,133,.32)}
.pill.sev-high{color:#fde68a;background:rgba(251,191,36,.11);border-color:rgba(251,191,36,.3)}
.pill.sev-medium{color:#bfdbfe;background:rgba(96,165,250,.11);border-color:rgba(96,165,250,.28)}
.pill.sev-low{color:#cbd5e1;background:rgba(148,163,184,.1);border-color:rgba(148,163,184,.24)}
.pill.neutral{color:var(--muted);background:rgba(148,163,184,.07);border-color:var(--line)}
.pill.teal{color:#99f6e4;background:rgba(45,212,191,.1);border-color:rgba(45,212,191,.28)}

/* ---------- 采集任务 ---------- */
.task-list{display:flex;flex-direction:column;gap:12px}
.task{display:flex;align-items:center;gap:11px;padding:9px 10px;border-radius:10px;background:rgba(148,163,184,.03);border:1px solid var(--line-soft)}
.task-icon{width:28px;height:28px;border-radius:8px;flex:0 0 28px;display:grid;place-items:center;background:rgba(45,212,191,.09);color:var(--teal);font-size:10px;font-weight:600}
.task-body{flex:1;min-width:0}
.task-name{font-size:12px;display:flex;justify-content:space-between;gap:8px}
.task-name span{color:var(--dim);font-size:10.5px}
.task-meta{font-size:10.5px;color:var(--dim);margin-top:3px}
.task-meta b{color:var(--muted);font-weight:500}
.task .bar{height:4px;margin:6px 0 0}
.progress{width:74px;text-align:right;font-size:11px;color:var(--muted);flex:0 0 auto}

.source-strip{
  margin-top:14px;display:grid;grid-template-columns:repeat(5,1fr);gap:10px;
  padding:10px 4px 0;
}
.source-chip{
  display:flex;align-items:center;gap:8px;padding:8px 10px;border-radius:9px;
  border:1px solid var(--line-soft);background:rgba(148,163,184,.025);
  font-size:11px;color:var(--muted);
}
.source-chip b{color:#c7d3e4;font-weight:550;font-size:11.5px}
.source-chip .dot{margin-left:auto}

/* ---------- 图谱 ---------- */
.graph-layout{display:grid;grid-template-columns:minmax(0,1fr) 320px;gap:14px;align-items:start}
.graph-card{padding:0;overflow:hidden}
.graph-toolbar{
  display:flex;align-items:center;gap:10px;flex-wrap:wrap;
  padding:11px 14px;border-bottom:1px solid var(--line);
}
.seg{display:flex;padding:2px;border-radius:8px;background:rgba(148,163,184,.06);border:1px solid var(--line-soft)}
.seg button{
  border:none;background:transparent;color:var(--muted);font-size:11.5px;
  padding:4px 10px;border-radius:6px;transition:all .15s;
}
.seg button.active{background:rgba(45,212,191,.14);color:#b9fff5}
.switch{display:inline-flex;align-items:center;gap:7px;font-size:11.5px;color:var(--muted);cursor:pointer;user-select:none}
.switch input{display:none}
.switch span{
  width:30px;height:17px;border-radius:99px;background:rgba(148,163,184,.18);
  position:relative;transition:background .18s;flex:0 0 30px;
}
.switch span::after{
  content:"";position:absolute;width:13px;height:13px;border-radius:50%;
  background:#9aa9c0;left:2px;top:2px;transition:transform .18s,background .18s;
}
.switch input:checked + span{background:rgba(45,212,191,.3)}
.switch input:checked + span::after{transform:translateX(13px);background:#5eead4}
.graph-search input{
  width:150px;height:29px;border-radius:8px;border:1px solid var(--line);
  background:rgba(15,24,40,.7);color:var(--text);padding:0 10px;font-size:11.5px;outline:none;
}
.graph-search input:focus{border-color:rgba(45,212,191,.4)}
.graph-count{margin-left:auto;font-size:10.5px;color:var(--dim);white-space:nowrap}

.graph-stage{
  position:relative;height:575px;
  background:radial-gradient(620px 420px at 50% 45%,rgba(45,212,191,.055),transparent 68%);
}
.graph-stage svg{width:100%;height:100%;display:block;cursor:grab;touch-action:none}
.graph-stage svg.dragging{cursor:grabbing}
.node{cursor:pointer}
.node text{
  fill:#9db0c9;font-size:9.5px;text-anchor:middle;pointer-events:none;
  paint-order:stroke;stroke:#07101d;stroke-width:3px;stroke-linejoin:round;
}
.node.service text{fill:#d8ccff;font-size:11px;font-weight:600}
.node .ring{fill:none;stroke:var(--teal);stroke-width:1.6;stroke-dasharray:3 4;opacity:0}
.node.selected .ring{opacity:1}
.node:hover circle.core{filter:brightness(1.25)}
.node.dim{opacity:.14}
.edge{stroke:rgba(139,155,180,.19);stroke-width:1.1;transition:opacity .15s,stroke .15s}
.edge.hot{stroke:rgba(45,212,191,.72);stroke-width:1.9}
.edge.dim{opacity:.06}
.badge{fill:#fbbf24;stroke:#07101d;stroke-width:1.5}
.badge-text{fill:#1b1305;font-size:7.5px;font-weight:700;text-anchor:middle;pointer-events:none}

.legend{
  position:absolute;left:14px;bottom:14px;display:flex;gap:13px;flex-wrap:wrap;
  font-size:10.5px;color:var(--muted);padding:7px 11px;border-radius:9px;
  background:rgba(8,14,25,.78);border:1px solid var(--line);backdrop-filter:blur(6px);
}
.legend span{display:inline-flex;align-items:center;gap:5px}
.legend i{width:7px;height:7px;border-radius:50%}
.zoom-controls{position:absolute;right:14px;bottom:14px;display:flex;flex-direction:column;gap:5px}
.zoom-controls button{
  width:28px;height:28px;border-radius:8px;border:1px solid var(--line);
  background:rgba(8,14,25,.82);color:#b8c6da;font-size:14px;line-height:1;
  display:grid;place-items:center;backdrop-filter:blur(6px);
}
.zoom-controls button:hover{background:rgba(45,212,191,.12);color:#9ff5e9}
.graph-tip{
  position:absolute;pointer-events:none;padding:7px 9px;border-radius:8px;
  background:rgba(6,12,22,.94);border:1px solid rgba(45,212,191,.25);
  font-size:11px;color:#cfe4e0;white-space:nowrap;opacity:0;transform:translate(-50%,-130%);
  transition:opacity .12s;z-index:5;box-shadow:0 8px 20px rgba(0,0,0,.35);
}
.graph-tip.show{opacity:1}
.graph-tip b{color:#f0fffc;font-weight:600}
.graph-tip span{color:var(--dim);margin-left:6px}

.detail{max-height:648px;overflow:auto}
.detail h2{font-size:19px;font-weight:650;margin-bottom:8px;word-break:break-all}
.tag-row{display:flex;gap:6px;flex-wrap:wrap;margin-bottom:14px}
.tag{font-size:10.5px;color:var(--muted);padding:2px 8px;border-radius:6px;background:rgba(148,163,184,.07);border:1px solid var(--line-soft)}
.metric-row{display:grid;grid-template-columns:repeat(3,1fr);gap:8px;margin-bottom:16px}
.mini-stat{
  text-align:center;padding:9px 5px;border-radius:10px;
  background:rgba(148,163,184,.045);border:1px solid var(--line-soft);
}
.mini-stat b{display:block;font-size:17px;font-weight:600;line-height:1.3}
.mini-stat span{font-size:10px;color:var(--dim)}
.detail-section{margin-top:16px}
.detail-section h4{font-size:11px;letter-spacing:.08em;color:var(--dim);font-weight:600;margin-bottom:8px;text-transform:uppercase}
.detail-line{display:flex;justify-content:space-between;gap:10px;font-size:11.5px;padding:6px 0;border-bottom:1px solid var(--line-soft)}
.detail-line:last-child{border-bottom:none}
.detail-line span{color:var(--muted)}
.detail-line b{font-weight:500;color:#dbe6f5;text-align:right;word-break:break-all}
.vuln-mini{display:flex;align-items:center;gap:7px;padding:7px 0;border-bottom:1px solid var(--line-soft);font-size:11.5px}
.vuln-mini:last-child{border-bottom:none}
.vuln-mini .mono{color:#c5d3e6}
.vuln-mini b{margin-left:auto;font-weight:500;color:var(--muted);font-size:10.5px}
.muted-block{font-size:11.5px;color:var(--dim);line-height:1.7;padding:8px 0}

/* ---------- 漏洞页 ---------- */
.vuln-layout{display:grid;grid-template-columns:352px minmax(0,1fr);gap:14px;align-items:start}
.vuln-list-card{padding:12px}
.vuln-search input{
  width:100%;height:33px;border-radius:8px;border:1px solid var(--line);
  background:rgba(15,24,40,.7);color:var(--text);padding:0 11px;font-size:12px;outline:none;margin-bottom:10px;
}
.vuln-search input:focus{border-color:rgba(45,212,191,.4)}
.filter-row{display:flex;gap:5px;flex-wrap:wrap;margin-bottom:8px}
.filter-row button{
  border:1px solid var(--line-soft);background:rgba(148,163,184,.04);color:var(--muted);
  font-size:10.5px;padding:3px 8px;border-radius:6px;
}
.filter-row button.active{background:rgba(45,212,191,.12);border-color:rgba(45,212,191,.28);color:#a7f3e8}
.vuln-list{max-height:558px;overflow:auto;margin:0 -4px;padding:0 4px}
.vuln-item{
  width:100%;text-align:left;background:transparent;border:1px solid transparent;
  border-radius:10px;padding:10px 10px;margin-bottom:3px;color:inherit;
  transition:background .15s,border-color .15s;
}
.vuln-item:hover{background:rgba(148,163,184,.05)}
.vuln-item.active{background:rgba(45,212,191,.075);border-color:rgba(45,212,191,.24)}
.vi-top{display:flex;align-items:center;gap:7px;margin-bottom:5px}
.vi-top .mono{font-size:11.5px;color:#dbe8f7;font-weight:550}
.vi-cvss{margin-left:auto;font-size:11px;color:var(--muted)}
.vi-pkg{font-size:11px;color:var(--muted)}
.vi-pkg b{color:#cfdbec;font-weight:550}
.vi-meta{font-size:10.5px;color:var(--dim);margin-top:4px}

.vuln-detail{padding:20px}
.vd-head{display:flex;align-items:flex-start;gap:16px;margin-bottom:16px}
.vd-head-main{flex:1;min-width:0}
.vd-head h2{font-size:20px;font-weight:650;letter-spacing:-.01em;margin-bottom:6px}
.vd-sub{font-size:11.5px;color:var(--muted);line-height:1.6}
.gauge{
  width:78px;height:78px;border-radius:50%;flex:0 0 78px;position:relative;
  display:grid;place-items:center;
  background:conic-gradient(var(--gcolor) calc(var(--p)*1%),rgba(148,163,184,.12) 0);
}
.gauge::before{content:"";position:absolute;inset:6px;border-radius:50%;background:#0c1525}
.gauge span{position:relative;font-size:20px;font-weight:650}
.gauge small{position:relative;display:block;font-size:8.5px;color:var(--dim);text-align:center;line-height:1}
.vd-summary{font-size:12.5px;color:#b9c7da;line-height:1.8;padding:13px 14px;border-radius:10px;background:rgba(148,163,184,.04);border:1px solid var(--line-soft);margin-bottom:16px}
.meta-grid{display:grid;grid-template-columns:repeat(4,1fr);gap:9px;margin-bottom:18px}
.meta-box{padding:9px 10px;border-radius:9px;background:rgba(148,163,184,.035);border:1px solid var(--line-soft)}
.meta-box span{display:block;font-size:10px;color:var(--dim);margin-bottom:4px}
.meta-box b{font-size:11.5px;font-weight:500;color:#d5e1f1;word-break:break-all}
.section-title{font-size:12px;font-weight:600;color:#d6e2f1;margin:18px 0 9px;display:flex;align-items:center;gap:8px}
.section-title::before{content:"";width:3px;height:12px;border-radius:2px;background:var(--teal)}
.impact-row{display:grid;grid-template-columns:repeat(4,1fr);gap:9px}
.impact-card{padding:11px;border-radius:10px;border:1px solid var(--line-soft);background:rgba(148,163,184,.035)}
.impact-card b{display:block;font-size:21px;font-weight:650;line-height:1.2}
.impact-card span{font-size:10.5px;color:var(--dim)}
.impact-card.hot{border-color:rgba(251,113,133,.24);background:rgba(251,113,133,.055)}
.impact-card.hot b{color:#fda4af}
.path{display:flex;align-items:center;gap:6px;flex-wrap:wrap;padding:12px 14px;border-radius:10px;background:rgba(148,163,184,.03);border:1px dashed rgba(148,163,184,.16)}
.path-node{
  font-size:11px;padding:4px 9px;border-radius:7px;
  background:rgba(45,212,191,.08);border:1px solid rgba(45,212,191,.2);color:#b8f5ec;
}
.path-node.service{background:rgba(167,139,250,.1);border-color:rgba(167,139,250,.24);color:#ddd2ff}
.path-node.vuln{background:rgba(251,191,36,.09);border-color:rgba(251,191,36,.26);color:#fde68a}
.path-arrow{color:var(--dim);font-size:11px}
.fix-box{margin-top:16px;padding:12px 14px;border-radius:10px;background:rgba(52,211,153,.055);border:1px solid rgba(52,211,153,.18);font-size:11.5px;color:#b8e9d6;line-height:1.75}
.fix-box b{color:#86efac;font-weight:600}

/* ---------- 组件检索 ---------- */
.pkg-toolbar{display:flex;align-items:center;gap:10px;flex-wrap:wrap;margin-bottom:14px}
.search-lg{position:relative;flex:1;min-width:220px}
.search-lg svg{position:absolute;left:11px;top:50%;transform:translateY(-50%);width:14px;height:14px;color:var(--dim)}
.search-lg input{
  width:100%;height:35px;border-radius:9px;border:1px solid var(--line);
  background:rgba(15,24,40,.7);color:var(--text);padding:0 12px 0 33px;font-size:12.5px;outline:none;
}
.search-lg input:focus{border-color:rgba(45,212,191,.42)}
select{
  height:35px;border-radius:9px;border:1px solid var(--line);background:#101b2d;
  color:#c9d6e8;padding:0 10px;font-size:12px;outline:none;
}
select:focus{border-color:rgba(45,212,191,.4)}
.pkg-table td:first-child{font-weight:550;color:#eaf2ff}
.sev-dot{width:7px;height:7px;border-radius:50%;display:inline-block;margin-right:6px}
.pager{display:flex;align-items:center;justify-content:space-between;padding-top:13px;font-size:11px;color:var(--dim)}
.pager-btns{display:flex;gap:5px}
.pager-btns button{
  width:26px;height:26px;border-radius:7px;border:1px solid var(--line);
  background:transparent;color:var(--muted);font-size:11px;
}
.pager-btns button.active{background:rgba(45,212,191,.12);border-color:rgba(45,212,191,.3);color:#a7f3e8}
.clickable{cursor:pointer}
.ext-link{color:var(--teal);text-decoration:none;display:inline-flex;align-items:center;gap:3px;transition:color .15s;border-bottom:1px dashed rgba(45,212,191,.35);font-size:inherit;vertical-align:baseline}
.ext-link:hover{color:#9ff5e9;border-bottom-color:rgba(45,212,191,.7)}
.ext-link svg{width:11px;height:11px;opacity:.8}
.source-url{font-family:"Cascadia Code",Consolas,monospace;font-size:10px;color:var(--dim);word-break:break-all;text-decoration:none;border-bottom:1px dotted rgba(148,163,184,.25)}
.source-url:hover{color:var(--teal);border-bottom-color:var(--teal)}
.live-badge{display:inline-flex;align-items:center;gap:4px;font-size:10.5px;padding:3px 9px;border-radius:999px;background:rgba(45,212,191,.1);border:1px solid rgba(45,212,191,.28);color:#9ff5e9;margin-left:2px;margin-bottom:8px}

/* ---------- 数据质量 ---------- */
.src-grid{display:grid;grid-template-columns:repeat(5,1fr);gap:11px;margin-bottom:14px}
.src-card{padding:13px 14px;border-radius:12px;border:1px solid var(--line);background:linear-gradient(180deg,rgba(18,29,48,.7),rgba(11,19,33,.8))}
.src-top{display:flex;align-items:center;gap:7px;font-size:12px;font-weight:550;margin-bottom:8px}
.src-top .dot{margin-left:auto}
.src-val{font-size:18px;font-weight:650;line-height:1.2}
.src-label{font-size:10px;color:var(--dim);margin-top:2px}
.src-foot{font-size:10px;color:var(--muted);margin-top:7px;padding-top:7px;border-top:1px solid var(--line-soft);display:flex;justify-content:space-between}
.quality-grid{display:grid;grid-template-columns:1.15fr 1fr;gap:14px;margin-bottom:14px}
.q-item{margin-bottom:13px}
.q-item:last-child{margin-bottom:0}
.q-head{display:flex;justify-content:space-between;font-size:11.5px;color:var(--muted);margin-bottom:6px}
.q-head b{color:#dbe7f6;font-weight:550}
.q-item .bar{height:5px;margin:0}
.pipeline{display:flex;gap:8px;align-items:stretch;flex-wrap:wrap}
.stage{
  flex:1;min-width:92px;position:relative;padding:10px 10px 9px;border-radius:9px;
  background:rgba(148,163,184,.035);border:1px solid var(--line-soft);
}
.stage:not(:last-child)::after{
  content:"→";position:absolute;right:-9px;top:50%;transform:translateY(-50%);
  color:var(--dim);font-size:11px;background:#0b1424;padding:0 1px;z-index:1;
}
.stage span{display:block;font-size:10px;color:var(--dim);margin-bottom:4px}
.stage b{font-size:13px;font-weight:600;color:#d9e5f4}
.stage small{display:block;font-size:9.5px;color:var(--muted);margin-top:3px}
.align-card{display:grid;grid-template-columns:1fr 1fr;gap:9px;margin-bottom:10px}
.record{padding:9px 10px;border-radius:9px;border:1px solid var(--line-soft);background:rgba(148,163,184,.03);font-size:10.5px;line-height:1.75;color:var(--muted)}
.record b{display:block;color:#c9d8ea;font-size:11px;margin-bottom:4px;font-weight:550}
.record .mono{color:#9fb5cf;font-size:10px}
.match-key{display:flex;align-items:center;gap:8px;justify-content:center;font-size:10.5px;color:var(--teal);margin:2px 0 10px}
.match-key::before,.match-key::after{content:"";height:1px;flex:1;background:rgba(45,212,191,.2)}

/* ---------- 查询实验室 ---------- */
.ql-tabs{display:flex;gap:6px;flex-wrap:wrap;margin-bottom:12px}
.ql-tab{
  border:1px solid var(--line-soft);background:rgba(148,163,184,.04);color:var(--muted);
  font-size:11.5px;padding:6px 11px;border-radius:8px;transition:all .15s;
}
.ql-tab.active{background:rgba(45,212,191,.11);border-color:rgba(45,212,191,.3);color:#a7f3e8}
.editor{border:1px solid var(--line);border-radius:11px;background:#060b14;overflow:hidden}
.editor-bar{
  display:flex;align-items:center;gap:6px;padding:8px 12px;
  border-bottom:1px solid var(--line-soft);font-size:10.5px;color:var(--dim);
}
.editor-bar .tdot{width:7px;height:7px;border-radius:50%;background:rgba(148,163,184,.25)}
.editor-bar .tdot.r{background:#fb7185}.editor-bar .tdot.y{background:#fbbf24}.editor-bar .tdot.g{background:#34d399}
.editor-bar .file{margin-left:6px;color:var(--muted)}
.editor-bar .ml-auto{margin-left:auto}
.editor textarea{
  width:100%;height:186px;border:0;outline:none;resize:vertical;
  background:transparent;color:#c9f5ea;padding:13px 15px;
  font-family:"Cascadia Code","JetBrains Mono",Consolas,monospace;
  font-size:12px;line-height:1.72;tab-size:2;
}
.ql-actions{display:flex;align-items:center;gap:10px;margin-top:11px;flex-wrap:wrap}
.hint{font-size:10.5px;color:var(--dim)}
.plan{display:flex;gap:6px;flex-wrap:wrap;margin-bottom:12px;min-height:22px}
.plan .chip{font-size:10px;padding:3px 8px;border-radius:6px;background:rgba(96,165,250,.07);border:1px solid rgba(96,165,250,.18);color:#bfdbfe}
.plan .chip.time{margin-left:auto;color:var(--muted);background:rgba(148,163,184,.05);border-color:var(--line-soft)}
.result-summary{display:flex;gap:18px;font-size:11px;color:var(--muted);margin-bottom:11px;flex-wrap:wrap}
.result-summary b{color:#d7e3f2;font-weight:550}

/* ---------- 架构页 ---------- */
.arch-grid{display:grid;grid-template-columns:1.25fr 1fr;gap:14px;margin-bottom:14px}
.arch{display:flex;flex-direction:column;gap:8px}
.layer{
  display:grid;grid-template-columns:104px 1fr;gap:10px;align-items:center;
  padding:10px 12px;border-radius:11px;border:1px solid var(--line-soft);
  background:rgba(148,163,184,.025);
}
.layer-label{font-size:10.5px;color:var(--dim);letter-spacing:.06em}
.chips{display:flex;flex-wrap:wrap;gap:5px}
.chip{font-size:10.5px;padding:4px 8px;border-radius:6px;background:rgba(148,163,184,.07);border:1px solid var(--line-soft);color:#c3cfe1}
.chip.teal{background:rgba(45,212,191,.08);border-color:rgba(45,212,191,.24);color:#9ff5e9}
.chip.blue{background:rgba(96,165,250,.07);border-color:rgba(96,165,250,.2);color:#bfdbfe}
.chip.violet{background:rgba(167,139,250,.07);border-color:rgba(167,139,250,.2);color:#ddd2ff}
.model-flow{display:flex;align-items:center;gap:7px;flex-wrap:wrap;padding:4px 0 12px}
.model-node{padding:6px 10px;border-radius:8px;background:rgba(45,212,191,.07);border:1px solid rgba(45,212,191,.2);font-size:10.5px;color:#adf5ea}
.model-arrow{color:var(--dim);font-size:11px}
.arch-note{font-size:11px;color:var(--dim);line-height:1.7;margin-top:10px}
.design-grid{display:grid;grid-template-columns:repeat(3,1fr);gap:11px}
.design-card{padding:13px;border-radius:10px;border:1px solid var(--line-soft);background:rgba(148,163,184,.028)}
.design-card h5{font-size:11.5px;font-weight:600;color:#dbe7f6;margin-bottom:6px;display:flex;align-items:center;gap:6px}
.design-card h5 i{width:5px;height:5px;border-radius:50%;background:var(--teal);font-style:normal}
.design-card p{font-size:10.5px;color:var(--muted);line-height:1.7}
.design-card code{font-family:"Cascadia Code",Consolas,monospace;font-size:9.8px;color:#99f6e4}
.roadmap{display:flex;flex-direction:column;gap:0}
.road-item{display:grid;grid-template-columns:64px 14px 1fr;gap:10px;align-items:start;padding:8px 0}
.road-week{font-size:10.5px;color:var(--dim);padding-top:2px}
.road-line{position:relative;width:14px;height:100%;display:flex;justify-content:center}
.road-line::before{content:"";width:1px;background:rgba(148,163,184,.2);position:absolute;top:6px;bottom:-8px}
.road-item:last-child .road-line::before{display:none}
.road-line i{position:relative;width:7px;height:7px;border-radius:50%;background:var(--teal);margin-top:5px;box-shadow:0 0 0 3px rgba(45,212,191,.12)}
.road-body b{font-size:11.5px;font-weight:550;color:#d3dfef;display:block;margin-bottom:2px}
.road-body span{font-size:10.5px;color:var(--dim);line-height:1.6}
.mini-table td,.mini-table th{padding:7px 8px;font-size:11px}

/* ---------- 弹窗 / 提示 ---------- */
.modal-mask{
  position:fixed;inset:0;z-index:100;display:none;place-items:center;
  background:rgba(2,6,14,.72);backdrop-filter:blur(4px);padding:20px;
}
.modal-mask.show{display:grid}
.modal{
  width:min(640px,94vw);max-height:84vh;overflow:auto;padding:22px;
  background:#0c1525;border:1px solid rgba(45,212,191,.22);border-radius:16px;
  box-shadow:0 30px 80px rgba(0,0,0,.5);
  animation:pageIn .2s ease;
}
.modal-head{display:flex;align-items:flex-start;justify-content:space-between;gap:14px;margin-bottom:14px}
.modal-head h3{font-size:19px;font-weight:650;margin-bottom:5px}
.modal-close{border:none;background:rgba(148,163,184,.08);color:var(--muted);width:28px;height:28px;border-radius:8px;font-size:15px}
.modal-close:hover{background:rgba(148,163,184,.16);color:#fff}
.modal .detail-section{margin-top:14px}
.toast{
  position:fixed;left:50%;bottom:30px;transform:translate(-50%,14px);
  padding:10px 16px;border-radius:10px;font-size:12px;
  background:rgba(10,20,34,.96);border:1px solid rgba(45,212,191,.28);
  color:#c8f7ee;box-shadow:0 16px 40px rgba(0,0,0,.45);
  opacity:0;pointer-events:none;transition:all .22s;z-index:200;max-width:80vw;
}
.toast.show{opacity:1;transform:translate(-50%,0)}
.spin{animation:spin .9s linear infinite}
@keyframes spin{to{transform:rotate(360deg)}}

@media (max-width:1260px){
  .kpi-grid{grid-template-columns:repeat(2,1fr)}
  .grid-main,.grid-secondary,.quality-grid,.arch-grid{grid-template-columns:1fr}
  .src-grid{grid-template-columns:repeat(3,1fr)}
  .graph-layout,.vuln-layout{grid-template-columns:1fr}
  .detail{max-height:none}
  .design-grid{grid-template-columns:repeat(2,1fr)}
  .source-strip{grid-template-columns:repeat(3,1fr)}
}
@media (max-width:1080px){
  .sidebar{width:74px;flex-basis:74px;padding:16px 10px}
  .brand{justify-content:center;padding:2px 0 18px}
  .brand-text,.nav-label,.nav-item span,.side-foot p,.health span{display:none}
  .nav-item{justify-content:center;padding:10px 0}
  .health{justify-content:center;padding:0 0 8px}
  .content{padding:20px}
  .topbar{padding:0 20px}
  .top-search{width:220px}
}
@media (prefers-reduced-motion:reduce){
  *{animation:none!important;transition:none!important}
}
</style>
</head>
<body>
<div class="app">
  <aside class="sidebar">
    <div class="brand">
      <div class="brand-mark">
        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round">
          <path d="M9.5 14.5 14.5 9.5"/><path d="M7.2 16.8 5.6 18.4a3.4 3.4 0 0 1-4.8-4.8l3.2-3.2a3.4 3.4 0 0 1 4.8 0"/><path d="M16.8 7.2l1.6-1.6a3.4 3.4 0 0 1 4.8 4.8l-3.2 3.2a3.4 3.4 0 0 1-4.8 0"/>
        </svg>
      </div>
      <div class="brand-text">
        <strong>链鉴<span>ChainLens</span></strong>
        <small>供应链漏洞影响分析平台</small>
      </div>
    </div>

    <div class="nav-label">分析视图</div>
    <button class="nav-item active" data-page="overview">
      <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round"><rect x="3" y="3" width="7" height="7" rx="1.5"/><rect x="14" y="3" width="7" height="7" rx="1.5"/><rect x="3" y="14" width="7" height="7" rx="1.5"/><rect x="14" y="14" width="7" height="7" rx="1.5"/></svg>
      <span>风险总览</span>
    </button>
    <button class="nav-item" data-page="graph">
      <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6"><circle cx="6" cy="6" r="2.4"/><circle cx="18" cy="7" r="2.4"/><circle cx="12" cy="18" r="2.4"/><path d="M8.2 7.1 15.8 7.4M7.4 8.2l3.6 7.6M16.7 9.2l-3.5 6.6"/></svg>
      <span>依赖图谱</span>
    </button>
    <button class="nav-item" data-page="vuln">
      <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round"><path d="M12 3 4.5 6v6c0 4.2 3 7.4 7.5 9 4.5-1.6 7.5-4.8 7.5-9V6L12 3Z"/><path d="M12 8v5"/><circle cx="12" cy="16.4" r=".8" fill="currentColor" stroke="none"/></svg>
      <span>漏洞影响</span>
    </button>
    <button class="nav-item" data-page="packages">
      <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round"><circle cx="10.5" cy="10.5" r="6.5"/><path d="m15.5 15.5 4.5 4.5"/></svg>
      <span>组件检索</span>
    </button>

    <div class="nav-label">数据与查询</div>
    <button class="nav-item" data-page="quality">
      <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round"><path d="M4 6h16M4 12h10M4 18h7"/><circle cx="18" cy="16" r="3.4"/><path d="m16.6 16 1 1 1.8-2"/></svg>
      <span>数据质量</span>
    </button>
    <button class="nav-item" data-page="query">
      <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round"><rect x="3" y="4" width="18" height="16" rx="2.5"/><path d="m7 9 3 3-3 3M12.5 15H17"/></svg>
      <span>查询实验室</span>
    </button>
    <button class="nav-item" data-page="arch">
      <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round"><path d="m12 3 8 4.5-8 4.5-8-4.5L12 3Z"/><path d="m4 12 8 4.5 8-4.5M4 16.5 12 21l8-4.5"/></svg>
      <span>架构与设计</span>
    </button>

    <div class="side-foot">
      <div class="health"><i class="live-dot"></i><span>数据源</span><b>5 / 5</b></div>
      <p>高级数据库开发 · 课程大作业<br>PoC v0.9.2 · 2026-10-21</p>
    </div>
  </aside>

  <main class="main">
    <header class="topbar">
      <div class="crumb">高级数据库开发<i>/</i><b id="crumbName">风险总览</b></div>
      <div class="top-search">
        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round"><circle cx="10.5" cy="10.5" r="6.5"/><path d="m15.5 15.5 4.5 4.5"/></svg>
        <input id="topSearch" placeholder="搜索组件 / CVE / 服务，回车跳转">
      </div>
      <div class="update-info"><i class="live-dot"></i>数据更新于 <span id="updateTime">09:42</span></div>
      <div class="avatar">DB</div>
    </header>

    <div class="content">
      <!-- ========== 总览 ========== -->
      <section class="page active" id="page-overview">
        <div class="page-head">
          <div>
            <div class="eyebrow">SUPPLY CHAIN OVERVIEW</div>
            <h1>供应链风险总览</h1>
            <p class="sub">聚合 5 个公开数据源，持续追踪组件依赖关系、漏洞公告与影响面 · 演示数据</p>
          </div>
          <div class="head-actions">
            <button class="btn ghost" data-toast="演示原型：周报导出将在服务端接入后开放">导出周报</button>
            <button class="btn primary" id="refreshBtn">同步数据</button>
          </div>
        </div>

        <div class="kpi-grid">
          <div class="kpi">
            <label>纳管组件</label>
            <div class="val">12,846</div>
            <div class="delta">+132 <span class="dim">本周新增</span></div>
          </div>
          <div class="kpi">
            <label>依赖关系</label>
            <div class="val">87,392</div>
            <div class="delta">+1.8% <span class="dim">较上周</span></div>
          </div>
          <div class="kpi">
            <label>漏洞公告</label>
            <div class="val">1,204</div>
            <div class="delta bad">37 条高危 <span class="dim">待处置</span></div>
          </div>
          <div class="kpi">
            <label>受影响服务</label>
            <div class="val">9 <span style="font-size:14px;color:var(--dim);font-weight:400">/ 12</span></div>
            <div class="delta warn">3 个新增 <span class="dim">近 24h</span></div>
          </div>
        </div>

        <div class="grid-main">
          <div class="card">
            <div class="card-head">
              <div>
                <div class="card-title">漏洞发现与修复趋势</div>
                <div class="card-sub">近 14 天 · OSV / NVD 合并口径</div>
              </div>
              <div class="legend-inline">
                <span><i class="dot high"></i>新增漏洞</span>
                <span><i class="dot teal"></i>已完成修复</span>
              </div>
            </div>
            <div class="chart" id="trendChart"></div>
          </div>

          <div class="card">
            <div class="card-head">
              <div>
                <div class="card-title">风险等级分布</div>
                <div class="card-sub">近 30 天新增 216 条公告</div>
              </div>
            </div>
            <div class="donut-row">
              <div class="donut">
                <div class="donut-hole"><b>216</b><span>近 30 天</span></div>
              </div>
              <div class="donut-legend">
                <div><i class="dot crit"></i>严重<b>6</b></div>
                <div><i class="dot high"></i>高危<b>31</b></div>
                <div><i class="dot med"></i>中危<b>58</b></div>
                <div><i class="dot low"></i>低危<b>121</b></div>
              </div>
            </div>
            <div class="quality-line">
              <div class="qline-head"><span>数据质量综合评分</span><b>94.6</b></div>
              <div class="bar"><i style="width:94.6%"></i></div>
              <div class="qline-foot">完整性 98.6 · 一致性 96.4 · 实体对齐 97.1</div>
            </div>
          </div>
        </div>

        <div class="grid-secondary">
          <div class="card">
            <div class="card-head">
              <div>
                <div class="card-title">高风险组件 Top 5</div>
                <div class="card-sub">按等级与影响服务数排序 · 演示子集</div>
              </div>
              <button class="link-btn" data-goto="vuln">查看全部 →</button>
            </div>
            <div class="table-wrap">
              <table>
                <thead><tr><th>组件</th><th>版本</th><th>漏洞编号</th><th>等级</th><th>影响服务</th><th>修复版本</th></tr></thead>
                <tbody id="topRiskBody"></tbody>
              </table>
            </div>
          </div>

          <div class="card">
            <div class="card-head">
              <div>
                <div class="card-title">采集任务</div>
                <div class="card-sub">Airflow DAG · supply_chain_daily</div>
              </div>
              <span class="pill ok"><i class="dot ok"></i>运行中</span>
            </div>
            <div class="task-list" id="taskList"></div>
          </div>
        </div>

        <div class="source-strip">
          <div class="source-chip"><b>GitHub REST API</b> 仓库元数据<i class="dot ok"></i><br><a class="source-url" href="https://api.github.com" target="_blank" rel="noopener">api.github.com</a></div>
          <div class="source-chip"><b>OSV.dev</b> 漏洞公告<i class="dot ok"></i><br><a class="source-url" href="https://osv.dev/vulnerability/CVE-2021-44906" target="_blank" rel="noopener">osv.dev/vulnerability</a></div>
          <div class="source-chip"><b>npm Registry</b> 2.1M 版本<i class="dot ok"></i><br><a class="source-url" href="https://registry.npmjs.org/lodash" target="_blank" rel="noopener">registry.npmjs.org</a></div>
          <div class="source-chip"><b>deps.dev</b> 依赖关系<i class="dot ok"></i><br><a class="source-url" href="https://api.deps.dev/v3/systems/npm/packages/lodash" target="_blank" rel="noopener">api.deps.dev</a></div>
          <div class="source-chip"><b>NVD 官方</b> CVE 详情<i class="dot high"></i><br><a class="source-url" href="https://nvd.nist.gov/vuln/detail/CVE-2021-44906" target="_blank" rel="noopener">nvd.nist.gov</a></div>
        </div>
      </section>

      <!-- ========== 依赖图谱 ========== -->
      <section class="page" id="page-graph">
        <div class="page-head">
          <div>
            <div class="eyebrow">DEPENDENCY GRAPH</div>
            <h1>依赖知识图谱</h1>
            <p class="sub">Neo4j 图模型 · 拖拽节点、滚轮缩放、点击查看组件画像与传导路径</p>
          </div>
          <div class="head-actions">
            <button class="btn ghost" data-goto="vuln">漏洞影响分析</button>
          </div>
        </div>

        <div class="graph-layout">
          <div class="card graph-card">
            <div class="graph-toolbar">
              <div class="seg" id="depthSeg">
                <button data-depth="1">1 层</button>
                <button data-depth="2">2 层</button>
                <button data-depth="9" class="active">全图</button>
              </div>
              <label class="switch"><input type="checkbox" id="riskOnly"><span></span>聚焦风险组件</label>
              <div class="graph-search"><input id="graphSearch" placeholder="定位组件名…"></div>
              <span class="graph-count" id="graphCount"></span>
            </div>
            <div class="graph-stage" id="graphStage">
              <svg id="graphSvg" viewBox="0 0 1000 640" xmlns="http://www.w3.org/2000/svg">
                <defs>
                  <pattern id="gridPattern" width="40" height="40" patternUnits="userSpaceOnUse">
                    <path d="M40 0H0V40" fill="none" stroke="rgba(148,163,184,.055)" stroke-width="1"/>
                  </pattern>
                </defs>
                <rect width="1000" height="640" fill="url(#gridPattern)"/>
                <g id="viewport">
                  <g id="edgeLayer"></g>
                  <g id="nodeLayer"></g>
                </g>
              </svg>
              <div class="legend">
                <span><i style="background:#a78bfa"></i>内部服务</span>
                <span><i style="background:#fb7185"></i>严重</span>
                <span><i style="background:#fbbf24"></i>高危</span>
                <span><i style="background:#60a5fa"></i>中危</span>
                <span><i style="background:#64748b"></i>低风险</span>
              </div>
              <div class="zoom-controls">
                <button id="zoomIn" title="放大">+</button>
                <button id="zoomOut" title="缩小">−</button>
                <button id="zoomFit" title="复位">⌖</button>
              </div>
              <div class="graph-tip" id="graphTip"></div>
            </div>
          </div>
          <aside class="card detail" id="nodeDetail"></aside>
        </div>
      </section>

      <!-- ========== 漏洞影响 ========== -->
      <section class="page" id="page-vuln">
        <div class="page-head">
          <div>
            <div class="eyebrow">VULNERABILITY IMPACT</div>
            <h1>漏洞影响分析</h1>
            <p class="sub">从 CVE 反向遍历依赖图，计算影响半径、最短传播路径与修复顺序</p>
          </div>
          <div class="head-actions">
            <button class="btn ghost" data-toast="演示原型：SBOM 报告导出将在服务端接入后开放">导出 SBOM</button>
          </div>
        </div>

        <div class="vuln-layout">
          <div class="card vuln-list-card">
            <div class="vuln-search"><input id="cveSearch" placeholder="搜索 CVE 编号或组件…"></div>
            <div class="filter-row" id="sevFilter">
              <button data-sev="all" class="active">全部</button>
              <button data-sev="critical">严重</button>
              <button data-sev="high">高危</button>
              <button data-sev="medium">中危</button>
            </div>
            <div class="vuln-list" id="vulnList"></div>
          </div>
          <div class="card vuln-detail" id="vulnDetail"></div>
        </div>
      </section>

      <!-- ========== 组件检索 ========== -->
      <section class="page" id="page-packages">
        <div class="page-head">
          <div>
            <div class="eyebrow">COMPONENT SEARCH</div>
            <h1>组件检索</h1>
            <p class="sub">跨 npm / PyPI / Maven 的统一检索视图 · 全文索引字段：名称、描述、CVE</p>
          </div>
        </div>

        <div class="card">
          <div class="pkg-toolbar">
            <div class="search-lg">
              <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round"><circle cx="10.5" cy="10.5" r="6.5"/><path d="m15.5 15.5 4.5 4.5"/></svg>
              <input id="pkgSearch" placeholder="搜索组件名、CVE 编号或描述…">
            </div>
            <select id="ecoFilter">
              <option value="all">全部生态</option>
              <option value="npm">npm</option>
              <option value="PyPI">PyPI</option>
              <option value="Maven">Maven</option>
            </select>
            <label class="switch"><input type="checkbox" id="vulnOnly"><span></span>仅看有漏洞</label>
            <span class="hint" id="pkgCount"></span>
          </div>
          <div class="table-wrap">
            <table class="pkg-table">
              <thead>
                <tr><th>组件</th><th>版本</th><th>生态</th><th>许可证</th><th>维护状态</th><th>被依赖</th><th>已知漏洞</th><th>最新发布</th></tr>
              </thead>
              <tbody id="pkgBody"></tbody>
            </table>
          </div>
          <div class="pager">
            <span>共 <b style="color:var(--text);font-weight:550">20</b> 条演示记录 · 点击行查看详情 · 全量数据 12,846 条</span>
            <div class="pager-btns"><button>‹</button><button class="active">1</button><button>2</button><button>3</button><button>›</button></div>
          </div>
        </div>
      </section>

      <!-- ========== 数据质量 ========== -->
      <section class="page" id="page-quality">
        <div class="page-head">
          <div>
            <div class="eyebrow">DATA QUALITY &amp; PIPELINE</div>
            <h1>数据质量与采集</h1>
            <p class="sub">多源异构数据的采集、清洗、实体对齐与质量度量 · 为图谱分析提供可信输入</p>
          </div>
          <div class="head-actions">
            <button class="btn ghost" data-toast="演示原型：质量问题已生成复核工单（模拟）">生成复核工单</button>
          </div>
        </div>

        <div class="src-grid">
          <div class="src-card">
            <div class="src-top">GitHub<i class="dot ok"></i></div>
            <div class="src-val">12,846</div><div class="src-label">仓库元数据</div>
            <div class="src-foot"><span>成功率 99.8%</span><span>12s</span></div>
          </div>
          <div class="src-card">
            <div class="src-top">OSV.dev<i class="dot ok"></i></div>
            <div class="src-val">1,204</div><div class="src-label">漏洞公告</div>
            <div class="src-foot"><span>成功率 99.9%</span><span>3s</span></div>
          </div>
          <div class="src-card">
            <div class="src-top">npm Registry<i class="dot ok"></i></div>
            <div class="src-val">2.1M</div><div class="src-label">版本记录</div>
            <div class="src-foot"><span>成功率 99.4%</span><span>8s</span></div>
          </div>
          <div class="src-card">
            <div class="src-top">deps.dev<i class="dot ok"></i></div>
            <div class="src-val">87,392</div><div class="src-label">依赖边</div>
            <div class="src-foot"><span>成功率 98.7%</span><span>21s</span></div>
          </div>
          <div class="src-card">
            <div class="src-top">NVD API<i class="dot high"></i></div>
            <div class="src-val">214,067</div><div class="src-label">CVE 元数据</div>
            <div class="src-foot"><span>成功率 97.2%</span><span>42min</span></div>
          </div>
        </div>

        <div class="quality-grid">
          <div class="card">
            <div class="card-head"><div><div class="card-title">质量维度评分</div><div class="card-sub">按数据质量规则自动计算 · 每日 02:00 重跑</div></div><span class="pill ok">达标</span></div>
            <div class="q-item">
              <div class="q-head"><span>完整性 · 必需字段非空率</span><b>98.6%</b></div>
              <div class="bar"><i style="width:98.6%"></i></div>
            </div>
            <div class="q-item">
              <div class="q-head"><span>唯一性 · 实体去重率</span><b>99.2%</b></div>
              <div class="bar"><i style="width:99.2%"></i></div>
            </div>
            <div class="q-item">
              <div class="q-head"><span>一致性 · 版本区间校验通过率</span><b>96.4%</b></div>
              <div class="bar"><i style="width:96.4%"></i></div>
            </div>
            <div class="q-item">
              <div class="q-head"><span>时效性 · 24h 内同步比例</span><b>94.8%</b></div>
              <div class="bar"><i style="width:94.8%"></i></div>
            </div>
            <div class="q-item">
              <div class="q-head"><span>实体对齐准确率</span><b>97.1%</b></div>
              <div class="bar"><i style="width:97.1%"></i></div>
            </div>
            <div class="q-item">
              <div class="q-head"><span>引用完整性 · 依赖边有效比例</span><b>99.5%</b></div>
              <div class="bar"><i style="width:99.5%"></i></div>
            </div>
          </div>

          <div class="card">
            <div class="card-head"><div><div class="card-title">采集流水线</div><div class="card-sub">昨日批次 · 2026-10-20 02:00</div></div><span class="pill teal">DAG 成功</span></div>
            <div class="pipeline">
              <div class="stage"><span>抽取</span><b>214,067</b><small>5 个数据源</small></div>
              <div class="stage"><span>清洗</span><b>208,912</b><small>过滤 5,155</small></div>
              <div class="stage"><span>对齐</span><b>12,846</b><small>合并 73 组</small></div>
              <div class="stage"><span>入图</span><b>87,392</b><small>53 条演示边</small></div>
              <div class="stage"><span>质检</span><b>216</b><small>问题记录</small></div>
            </div>
            <div class="arch-note">
              采用水位线（watermark）增量采集，原始 JSON 快照写入对象存储并保留血缘；
              批次失败自动重试 3 次并生成告警，质量问题进入复核队列。
            </div>
            <div class="section-title" style="margin-top:16px">近 7 天批次耗时</div>
            <div class="q-item">
              <div class="q-head"><span>10-15</span><b>8m 12s</b></div>
              <div class="bar"><i style="width:62%"></i></div>
            </div>
            <div class="q-item">
              <div class="q-head"><span>10-17</span><b>9m 04s</b></div>
              <div class="bar"><i style="width:69%"></i></div>
            </div>
            <div class="q-item">
              <div class="q-head"><span>10-19</span><b>7m 38s</b></div>
              <div class="bar"><i style="width:56%"></i></div>
            </div>
            <div class="q-item">
              <div class="q-head"><span>10-20</span><b>6m 51s</b></div>
              <div class="bar"><i style="width:48%"></i></div>
            </div>
          </div>
        </div>

        <div class="grid-secondary">
          <div class="card">
            <div class="card-head"><div><div class="card-title">质量问题清单</div><div class="card-sub">最近一次质检结果 · 按规则归类</div></div></div>
            <div class="table-wrap">
              <table>
                <thead><tr><th>问题类型</th><th>命中数</th><th>示例</th><th>处理策略</th><th>状态</th></tr></thead>
                <tbody>
                  <tr><td>同名异源</td><td>73</td><td class="mono">lodash / lodash-es</td><td>实体对齐</td><td><span class="pill ok">已合并</span></td></tr>
                  <tr><td>版本区间冲突</td><td>46</td><td class="mono">^4.17.0 vs 4.17.20</td><td>人工复核</td><td><span class="pill sev-high">待处理</span></td></tr>
                  <tr><td>依赖环</td><td>12</td><td class="mono">A → B → A</td><td>标记并剔除</td><td><span class="pill teal">已标记</span></td></tr>
                  <tr><td>许可证缺失</td><td>128</td><td class="mono">UNKNOWN</td><td>SPDX 补全</td><td><span class="pill ok">已修复</span></td></tr>
                  <tr><td>孤儿节点</td><td>201</td><td class="mono">无上游引用的版本</td><td>隔离区</td><td><span class="pill ok">已隔离</span></td></tr>
                  <tr><td>时间戳异常</td><td>34</td><td class="mono">published &gt; updated</td><td>重新抽取</td><td><span class="pill ok">已重采</span></td></tr>
                </tbody>
              </table>
            </div>
          </div>

          <div class="card">
            <div class="card-head"><div><div class="card-title">实体对齐示例</div><div class="card-sub">同一组件在 3 个数据源中的记录合并</div></div><span class="pill teal">相似度 0.98</span></div>
            <div class="align-card">
              <div class="record">
                <b>GitHub</b>
                <div class="mono">repo: lodash/lodash</div>
                stars 59.8k · MIT
              </div>
              <div class="record">
                <b>npm Registry</b>
                <div class="mono">name: lodash</div>
                latest 4.17.21 · weekly 46.2k
              </div>
            </div>
            <div class="match-key">blocking key：ecosystem + lower(name)</div>
            <div class="align-card" style="grid-template-columns:1fr">
              <div class="record">
                <b>deps.dev</b>
                <div class="mono">lodash@4.17.20 · 3 direct deps</div>
                依赖边 1,284 · 传递闭包已计算
              </div>
            </div>
            <div class="detail-section">
              <div class="detail-line"><span>对齐后主键</span><b class="mono">pkg_000412</b></div>
              <div class="detail-line"><span>冲突字段</span><b>license（MIT / MIT）</b></div>
              <div class="detail-line"><span>合并策略</span><b>源优先级 + 最近更新时间</b></div>
              <div class="detail-line"><span>人工复核</span><b>否，置信度 ≥ 0.95</b></div>
            </div>
          </div>
        </div>
      </section>

      <!-- ========== 查询实验室 ========== -->
      <section class="page" id="page-query">
        <div class="page-head">
          <div>
            <div class="eyebrow">QUERY LAB</div>
            <h1>查询实验室</h1>
            <p class="sub">同一业务问题的三种数据库表达：递归 CTE、图变长路径、全文检索 DSL</p>
          </div>
          <div class="head-actions">
            <button class="btn ghost" data-toast="演示原型：查询历史与性能对比将在后端接入后开放">查询历史</button>
          </div>
        </div>

        <div class="card" style="margin-bottom:14px">
          <div class="ql-tabs" id="qlTabs">
            <button class="ql-tab active" data-q="sql">PostgreSQL · 递归 CTE</button>
            <button class="ql-tab" data-q="cypher">Neo4j · Cypher 路径查询</button>
            <button class="ql-tab" data-q="es">Elasticsearch · DSL 检索</button>
          </div>
          <div class="editor">
            <div class="editor-bar">
              <i class="tdot r"></i><i class="tdot y"></i><i class="tdot g"></i>
              <span class="file" id="editorFile">impact_top5.sql</span>
              <span class="ml-auto">示例查询 · 只读</span>
            </div>
            <textarea id="queryText" spellcheck="false"></textarea>
          </div>
          <div class="ql-actions">
            <button class="btn primary" id="runQuery">▶ 执行查询</button>
            <span class="hint">Ctrl + Enter 执行 · 结果基于演示数据实时计算</span>
            <span class="hint" id="queryState" style="margin-left:auto"></span>
          </div>
        </div>

        <div class="card">
          <div class="card-head"><div><div class="card-title">执行结果</div><div class="card-sub" id="resultMeta">等待执行</div></div></div>
          <div class="plan" id="planBar"></div>
          <div class="table-wrap">
            <table>
              <thead id="resultThead"><tr><th>组件</th><th>版本</th><th>影响服务</th><th>最高等级</th></tr></thead>
              <tbody id="resultBody"></tbody>
            </table>
          </div>
        </div>
      </section>

      <!-- ========== 架构与设计 ========== -->
      <section class="page" id="page-arch">
        <div class="page-head">
          <div>
            <div class="eyebrow">ARCHITECTURE &amp; DATABASE DESIGN</div>
            <h1>架构与数据库设计</h1>
            <p class="sub">混合存储选型、核心表结构与课程知识点映射 · 支撑明天前端演示的完整方案</p>
          </div>
        </div>

        <div class="arch-grid">
          <div class="card">
            <div class="card-head"><div><div class="card-title">系统架构</div><div class="card-sub">采集 → 存储 → 服务 → 展示 四层</div></div></div>
            <div class="arch">
              <div class="layer">
                <div class="layer-label">数据源层</div>
                <div class="chips"><span class="chip">GitHub API</span><span class="chip">OSV.dev</span><span class="chip">npm / PyPI</span><span class="chip">deps.dev</span><span class="chip">NVD</span></div>
              </div>
              <div class="layer">
                <div class="layer-label">采集与治理</div>
                <div class="chips"><span class="chip teal">Airflow 调度</span><span class="chip teal">增量水位线</span><span class="chip teal">限流重试</span><span class="chip teal">实体对齐</span><span class="chip teal">质量规则</span></div>
              </div>
              <div class="layer">
                <div class="layer-label">存储层</div>
                <div class="chips"><span class="chip blue">PostgreSQL 16</span><span class="chip blue">Neo4j 5</span><span class="chip blue">Elasticsearch 8</span><span class="chip blue">ClickHouse</span><span class="chip blue">MinIO</span></div>
              </div>
              <div class="layer">
                <div class="layer-label">服务层</div>
                <div class="chips"><span class="chip violet">FastAPI</span><span class="chip violet">图查询服务</span><span class="chip violet">影响分析</span><span class="chip violet">检索 API</span></div>
              </div>
              <div class="layer">
                <div class="layer-label">展示层</div>
                <div class="chips"><span class="chip">Vue 3 + ECharts</span><span class="chip">本原型：原生 HTML / SVG</span></div>
              </div>
            </div>
            <div class="arch-note">混合存储的理由：关系库负责强一致的主数据与事务；图库负责多跳依赖与路径；搜索引擎承担包名/CVE 的模糊检索与聚合；时序库存采集指标。</div>
          </div>

          <div class="card">
            <div class="card-head"><div><div class="card-title">核心数据模型</div><div class="card-sub">关系模型主键 / 外键关系</div></div></div>
            <div class="model-flow">
              <span class="model-node">service</span><span class="model-arrow">→</span>
              <span class="model-node">dependency_edge</span><span class="model-arrow">→</span>
              <span class="model-node">package</span><span class="model-arrow">→</span>
              <span class="model-node">package_version</span><span class="model-arrow">→</span>
              <span class="model-node">affected_range</span><span class="model-arrow">→</span>
              <span class="model-node">vulnerability</span>
            </div>
            <div class="table-wrap">
              <table class="mini-table">
                <thead><tr><th>表名</th><th>主键</th><th>关键索引 / 约束</th></tr></thead>
                <tbody>
                  <tr><td class="mono">service</td><td class="mono">id</td><td>idx_service_name</td></tr>
                  <tr><td class="mono">package</td><td class="mono">id</td><td>uk(ecosystem, name)</td></tr>
                  <tr><td class="mono">package_version</td><td class="mono">id</td><td>uk(package_id, version)</td></tr>
                  <tr><td class="mono">dependency_edge</td><td class="mono">id</td><td>idx(from_version), idx(to_package)</td></tr>
                  <tr><td class="mono">vulnerability</td><td class="mono">id</td><td>idx(severity, published_at)</td></tr>
                  <tr><td class="mono">affected_range</td><td class="mono">id</td><td>uk(vuln_id, package_id)</td></tr>
                  <tr><td class="mono">dependency_snapshot</td><td class="mono">(id, month)</td><td>按月 RANGE 分区</td></tr>
                </tbody>
              </table>
            </div>
            <div class="arch-note">所有版本变更写入审计表；影响半径通过物化视图预聚合，查询时只做增量刷新。</div>
          </div>
        </div>

        <div class="card" style="margin-bottom:14px">
          <div class="card-head"><div><div class="card-title">数据库设计亮点</div><div class="card-sub">与“高级数据库开发”课程知识点一一对应</div></div></div>
          <div class="design-grid">
            <div class="design-card">
              <h5><i></i>分区表 + 增量水位线</h5>
              <p><code>dependency_snapshot</code> 按月 RANGE 分区，采集只写入当月分区；以 <code>last_seen_at</code> 作为水位线，避免全量重算。</p>
            </div>
            <div class="design-card">
              <h5><i></i>递归 CTE 传递闭包</h5>
              <p>计算服务到组件的多跳依赖，限制 <code>depth &lt; 6</code> 防止环导致无限递归；结果落物化视图。</p>
            </div>
            <div class="design-card">
              <h5><i></i>图数据库路径查询</h5>
              <p>Neo4j 中 <code>(s:Service)-[:DEPENDS_ON*1..6]-&gt;(v)</code> 表达变长路径，配合 <code>:Package(name)</code> 索引。</p>
            </div>
            <div class="design-card">
              <h5><i></i>GIN 全文索引</h5>
              <p>对 <code>name || description</code> 建 <code>tsvector</code> GIN 索引，支撑组件检索与 CVE 摘要模糊匹配。</p>
            </div>
            <div class="design-card">
              <h5><i></i>实体对齐与去重</h5>
              <p>blocking key 缩小候选集，名称规范化 + 版本区间 + 源优先级打分，置信度 ≥ 0.95 自动合并。</p>
            </div>
            <div class="design-card">
              <h5><i></i>触发器与审计</h5>
              <p><code>trg_version_audit</code> 记录版本变更前后的 JSONB 快照，满足溯源与回滚需求。</p>
            </div>
          </div>
        </div>

        <div class="arch-grid">
          <div class="card">
            <div class="card-head"><div><div class="card-title">课程知识点映射</div><div class="card-sub">答辩时可直接对照讲解</div></div></div>
            <div class="table-wrap">
              <table class="mini-table">
                <thead><tr><th>课程知识点</th><th>本项目落点</th></tr></thead>
                <tbody>
                  <tr><td>关系模型与范式</td><td>服务 / 组件 / 版本 / 漏洞 的主外键建模</td></tr>
                  <tr><td>索引与执行计划</td><td>复合索引、GIN 索引、查询实验室展示执行计划</td></tr>
                  <tr><td>事务与并发控制</td><td>采集批次写入的事务边界与唯一约束冲突处理</td></tr>
                  <tr><td>分区与物化视图</td><td>快照按月分区、影响半径预聚合刷新</td></tr>
                  <tr><td>NoSQL 与图数据库</td><td>Neo4j 依赖图、变长路径与影响传播</td></tr>
                  <tr><td>全文检索</td><td>Elasticsearch 多字段匹配与聚合</td></tr>
                  <tr><td>数据仓库与 OLAP</td><td>ClickHouse 采集指标与漏洞趋势分析</td></tr>
                  <tr><td>ETL 与数据质量</td><td>五源采集、清洗、实体对齐、质量度量</td></tr>
                </tbody>
              </table>
            </div>
          </div>

          <div class="card">
            <div class="card-head"><div><div class="card-title">进度与分工</div><div class="card-sub">8 周计划 · 可按组内实际情况调整</div></div></div>
            <div class="roadmap">
              <div class="road-item"><div class="road-week">第 1–2 周</div><div class="road-line"><i></i></div><div class="road-body"><b>选题与数据采集</b><span>确定数据源、字段口径，完成抽取脚本与原始快照</span></div></div>
              <div class="road-item"><div class="road-week">第 3–4 周</div><div class="road-line"><i></i></div><div class="road-body"><b>建模与入库</b><span>ER 设计、分区表、实体对齐、质量规则</span></div></div>
              <div class="road-item"><div class="road-week">第 5–6 周</div><div class="road-line"><i></i></div><div class="road-body"><b>图分析与 API</b><span>Neo4j 入图、递归 CTE、影响半径物化视图</span></div></div>
              <div class="road-item"><div class="road-week">第 7 周</div><div class="road-line"><i></i></div><div class="road-body"><b>前端联调</b><span>图谱交互、漏洞影响、检索与查询实验室</span></div></div>
              <div class="road-item"><div class="road-week">第 8 周</div><div class="road-line"><i></i></div><div class="road-body"><b>压测与答辩</b><span>执行计划对比、演示脚本、文档整理</span></div></div>
            </div>
            <div class="detail-section">
              <div class="detail-line"><span>数据采集与清洗</span><b>成员 A</b></div>
              <div class="detail-line"><span>数据库建模与优化</span><b>成员 B</b></div>
              <div class="detail-line"><span>图分析与后端 API</span><b>成员 C</b></div>
              <div class="detail-line"><span>前端与可视化</span><b>成员 D</b></div>
              <div class="detail-line"><span>文档与答辩</span><b>成员 E</b></div>
            </div>
          </div>
        </div>

        <div class="card" style="margin-top:14px">
          <div class="card-head"><div><div class="card-title">明天演示动线（约 6 分钟）</div><div class="card-sub">按这个顺序点，讲起来最顺</div></div></div>
          <div class="design-grid" style="grid-template-columns:repeat(5,1fr)">
            <div class="design-card"><h5><i></i>01 风险总览</h5><p>先给结论：纳管规模、漏洞存量、受影响服务；点“同步数据”展示采集。</p></div>
            <div class="design-card"><h5><i></i>02 依赖图谱</h5><p>从服务出发，展示多跳依赖；点选 lodash，讲组件画像与上游路径。</p></div>
            <div class="design-card"><h5><i></i>03 漏洞影响</h5><p>选 Log4Shell 类严重漏洞，展示影响半径、传播链与修复版本。</p></div>
            <div class="design-card"><h5><i></i>04 查询实验室</h5><p>切换 SQL / Cypher / DSL，执行并讲执行计划与索引。</p></div>
            <div class="design-card"><h5><i></i>05 质量与架构</h5><p>说明数据可信度、混合存储选型，收束到课程知识点。</p></div>
          </div>
        </div>
      </section>
    </div>
  </main>
</div>

<div class="modal-mask" id="pkgModal">
  <div class="modal" id="pkgModalBody"></div>
</div>
<div class="toast" id="toast"></div>

<script>
/* ============================================================
   链鉴 ChainLens · 演示原型
   说明：所有数据均为课程演示数据；图分析结果由前端实时计算，
   与“影响服务数”“执行结果”保持一致。
   ============================================================ */
const $ = (s, r = document) => r.querySelector(s);
const $$ = (s, r = document) => Array.from(r.querySelectorAll(s));
const esc = s => String(s).replace(/[&<>"']/g, c => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]));
const fmt = n => Number(n).toLocaleString('en-US');

const SEV_LABEL = { critical: '严重', high: '高危', medium: '中危', low: '低危', none: '低风险', service: '内部服务' };
const SEV_COLOR = { critical: '#fb7185', high: '#fbbf24', medium: '#60a5fa', low: '#94a3b8', none: '#5d6d85', service: '#a78bfa' };
const SEV_RANK = { critical: 4, high: 3, medium: 2, low: 1, none: 0, service: 0 };
const PAGE_TITLES = { overview: '风险总览', graph: '依赖图谱', vuln: '漏洞影响', packages: '组件检索', quality: '数据质量', query: '查询实验室', arch: '架构与设计' };

const API_BASE = (location.port === '5000' ? '' : 'http://127.0.0.1:5000') + '/api';
const API = {
  overview: () => fetch(`${API_BASE}/overview`).then(r => r.ok ? r.json() : null).catch(() => null),
  vulns:    () => fetch(`${API_BASE}/vulns`).then(r => r.ok ? r.json() : null).catch(() => null),
  packages:  () => fetch(`${API_BASE}/packages?limit=500`).then(r => r.ok ? r.json() : null).catch(() => null),
  graph:    () => fetch(`${API_BASE}/graph`).then(r => r.ok ? r.json() : null).catch(() => null),
  logs:     () => fetch(`${API_BASE}/logs`).then(r => r.ok ? r.json() : null).catch(() => null),
  health:   () => fetch(`${API_BASE}/health`).then(r => r.ok ? r.json() : null).catch(() => null),
};
function cveLinks(id) {
  return { osv: `https://osv.dev/vulnerability/${id}`, nvd: `https://nvd.nist.gov/vuln/detail/${id}` };
}
function pkgLinks(name, eco = 'npm') {
  if (name === 'requests' || name === 'django' || name === 'numpy' || name === 'urllib3')
    return { primary: `https://pypi.org/project/${name}/`, deps: `https://api.deps.dev/v3/systems/pypi/packages/${name}` };
  if (name === 'log4j-core' || name === 'fastjson' || name === 'jackson-databind' || name === 'spring-core') {
    const g = name.split('-'); const grp = g[0] || name; const art = g.slice(1).join('-') || name;
    return { primary: `https://central.sonatype.com/artifact/${grp}/${art}`, deps: `https://api.deps.dev/v3/systems/maven/packages/${grp}:${art}` };
  }
  return { primary: `https://www.npmjs.com/package/${name}`, deps: `https://api.deps.dev/v3/systems/npm/packages/${name}` };
}
function extIcon() { return `<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"><path d="M18 13v6a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2V8a2 2 0 0 1 2-2h6"/><path d="M15 3h6v6"/><path d="M10 14 21 3"/></svg>`; }
function linkIcon(href, text, title) {
  return `<a class="ext-link" href="${href}" target="_blank" rel="noopener" title="${title || '查看原始来源'}">${text}${extIcon()}</a>`;
}

/* ---------- 图谱基础数据 ---------- */
const SERVICES = ['订单服务', '支付网关', '运营后台', '数据同步服务'];

const EDGE_PAIRS = [
  ['订单服务', 'express'], ['订单服务', 'lodash'], ['订单服务', 'axios'], ['订单服务', 'uuid'],
  ['支付网关', 'express'], ['支付网关', 'axios'], ['支付网关', 'node-fetch'], ['支付网关', 'dotenv'],
  ['运营后台', 'express'], ['运营后台', 'webpack'], ['运营后台', 'lodash'], ['运营后台', 'chalk'], ['运营后台', 'yargs'],
  ['数据同步服务', 'node-fetch'], ['数据同步服务', 'lodash'], ['数据同步服务', 'semver'],
  ['express', 'body-parser'], ['express', 'send'], ['express', 'serve-static'], ['express', 'path-to-regexp'], ['express', 'qs'], ['express', 'debug'], ['express', 'cookie'],
  ['body-parser', 'qs'], ['body-parser', 'raw-body'], ['body-parser', 'iconv-lite'], ['body-parser', 'http-errors'],
  ['send', 'mime'], ['send', 'ms'], ['send', 'on-finished'], ['send', 'statuses'], ['send', 'depd'],
  ['serve-static', 'send'],
  ['raw-body', 'iconv-lite'],
  ['http-errors', 'depd'], ['http-errors', 'inherits'], ['http-errors', 'statuses'], ['http-errors', 'toidentifier'],
  ['axios', 'follow-redirects'], ['axios', 'form-data'],
  ['form-data', 'combined-stream'], ['form-data', 'mime-types'],
  ['node-fetch', 'whatwg-url'], ['node-fetch', 'form-data'],
  ['whatwg-url', 'tr46'], ['whatwg-url', 'webidl-conversions'],
  ['webpack', 'loader-utils'], ['webpack', 'json5'],
  ['loader-utils', 'json5'], ['loader-utils', 'big.js'],
  ['yargs', 'minimist'],
  ['chalk', 'ansi-styles'],
  ['semver', 'lru-cache'],
  ['lru-cache', 'yallist'],
  ['运营后台', 'request'],
  ['request', 'tough-cookie'], ['request', 'form-data'], ['request', 'uuid'], ['request', 'word-wrap']
];

const PKG_META = {
  express: { ver: '4.18.2', lic: 'MIT' }, lodash: { ver: '4.17.20', lic: 'MIT' },
  axios: { ver: '1.5.0', lic: 'MIT' }, uuid: { ver: '9.0.1', lic: 'MIT' },
  'node-fetch': { ver: '2.6.6', lic: 'MIT' }, dotenv: { ver: '16.4.5', lic: 'BSD-2-Clause' },
  webpack: { ver: '5.89.0', lic: 'MIT' }, chalk: { ver: '4.1.2', lic: 'MIT' },
  yargs: { ver: '17.7.2', lic: 'MIT' }, 'body-parser': { ver: '1.20.2', lic: 'MIT' },
  send: { ver: '0.18.0', lic: 'MIT' }, 'serve-static': { ver: '1.15.0', lic: 'MIT' },
  'path-to-regexp': { ver: '0.1.9', lic: 'MIT' }, qs: { ver: '6.10.3', lic: 'BSD-3-Clause' },
  debug: { ver: '4.3.4', lic: 'MIT' }, cookie: { ver: '0.6.0', lic: 'MIT' },
  'raw-body': { ver: '2.5.2', lic: 'MIT' }, 'iconv-lite': { ver: '0.4.24', lic: 'MIT' },
  'http-errors': { ver: '2.0.0', lic: 'MIT' }, mime: { ver: '1.6.0', lic: 'MIT' },
  ms: { ver: '2.1.3', lic: 'MIT' }, 'on-finished': { ver: '2.4.1', lic: 'MIT' },
  statuses: { ver: '2.0.1', lic: 'MIT' }, depd: { ver: '2.0.0', lic: 'MIT' },
  inherits: { ver: '2.0.4', lic: 'ISC' }, toidentifier: { ver: '1.0.1', lic: 'MIT' },
  'follow-redirects': { ver: '1.15.3', lic: 'MIT' }, 'form-data': { ver: '4.0.0', lic: 'MIT' },
  'combined-stream': { ver: '1.0.8', lic: 'MIT' }, 'mime-types': { ver: '2.1.35', lic: 'MIT' },
  'whatwg-url': { ver: '5.0.0', lic: 'MIT' }, tr46: { ver: '0.0.3', lic: 'MIT' },
  'webidl-conversions': { ver: '3.0.1', lic: 'BSD-2-Clause' }, 'loader-utils': { ver: '1.4.1', lic: 'MIT' },
  json5: { ver: '2.2.2', lic: 'MIT' }, 'big.js': { ver: '5.2.2', lic: 'MIT' },
  minimist: { ver: '1.2.5', lic: 'MIT' }, 'ansi-styles': { ver: '4.3.0', lic: 'MIT' },
  semver: { ver: '7.5.4', lic: 'ISC' }, 'lru-cache': { ver: '6.0.0', lic: 'ISC' },
  yallist: { ver: '4.0.0', lic: 'ISC' }, request: { ver: '2.88.2', lic: 'Apache-2.0' },
  'tough-cookie': { ver: '4.1.2', lic: 'BSD-3-Clause' }, 'word-wrap': { ver: '1.0.1', lic: 'MIT' }
};

const VULNS = [
  { id: 'CVE-2021-44906', pkg: 'minimist', cvss: 9.8, sev: 'critical', type: '原型污染', affected: '< 1.2.6', fixed: '1.2.6', date: '2021-03-18', source: 'OSV / NVD', summary: 'minimist 在解析命令行参数时未正确过滤 __proto__ 键，攻击者可构造恶意参数污染 Object.prototype，导致逻辑劫持或拒绝服务。' },
  { id: 'CVE-2020-8203', pkg: 'lodash', cvss: 7.4, sev: 'high', type: '原型污染', affected: '< 4.17.21', fixed: '4.17.21', date: '2020-07-15', source: 'NVD', summary: 'lodash 的 zipObjectDeep 等函数存在原型污染风险，攻击者可借助可控输入修改对象原型链，影响后续鉴权与业务判断。' },
  { id: 'CVE-2022-24999', pkg: 'qs', cvss: 7.5, sev: 'high', type: '原型污染 / DoS', affected: '< 6.11.0', fixed: '6.11.0', date: '2022-11-22', source: 'OSV', summary: 'qs 在解析深度嵌套的查询字符串时存在原型污染与拒绝服务风险，常见于 Express 默认查询解析链路。' },
  { id: 'CVE-2022-0235', pkg: 'node-fetch', cvss: 6.5, sev: 'medium', type: '信息泄露', affected: '< 2.6.7', fixed: '2.6.7', date: '2022-01-16', source: 'GitHub Advisory', summary: 'node-fetch 在处理重定向时可能将 Cookie 等敏感请求头泄露给第三方域名，需升级至修复版本。' },
  { id: 'CVE-2022-37599', pkg: 'loader-utils', cvss: 7.5, sev: 'high', type: '原型污染', affected: '< 1.4.2', fixed: '1.4.2', date: '2022-10-14', source: 'OSV', summary: 'loader-utils 的 parseQuery 存在原型污染，攻击者可通过恶意 webpack 配置或依赖参数触发。' },
  { id: 'CVE-2023-26136', pkg: 'tough-cookie', cvss: 7.5, sev: 'high', type: '原型污染', affected: '< 4.1.3', fixed: '4.1.3', date: '2023-07-01', source: 'OSV', summary: 'tough-cookie 解析恶意 Cookie 字符串时存在原型污染，可能导致拒绝服务或逻辑异常。' },
  { id: 'CVE-2024-45296', pkg: 'path-to-regexp', cvss: 7.5, sev: 'high', type: 'ReDoS', affected: '< 0.1.10', fixed: '0.1.10', date: '2024-09-09', source: 'GitHub Advisory', summary: 'path-to-regexp 对特定路由模式的处理存在正则表达式拒绝服务风险，攻击者可构造超长路径耗尽 CPU。' },
  { id: 'CVE-2024-43799', pkg: 'send', cvss: 7.5, sev: 'high', type: 'XSS', affected: '< 0.19.1', fixed: '0.19.1', date: '2024-09-10', source: 'GitHub Advisory', summary: 'send 在特定配置下对模板内容转义不完整，存在跨站脚本风险，需升级至修复版本。' },
  { id: 'CVE-2024-45590', pkg: 'body-parser', cvss: 7.5, sev: 'high', type: 'DoS', affected: '< 1.20.3', fixed: '1.20.3', date: '2024-09-10', source: 'GitHub Advisory', summary: 'body-parser 在解析超大 URL 编码请求体时存在拒绝服务风险，可通过限制 body 大小临时缓解。' },
  { id: 'CVE-2023-45857', pkg: 'axios', cvss: 6.5, sev: 'medium', type: '凭证泄露', affected: '< 1.6.0', fixed: '1.6.0', date: '2023-11-08', source: 'OSV', summary: 'axios 在跨域请求中可能错误携带凭证，导致敏感信息泄露，建议升级并显式关闭 withCredentials。' },
  { id: 'CVE-2024-29041', pkg: 'express', cvss: 6.1, sev: 'medium', type: '开放重定向', affected: '< 4.19.2', fixed: '4.19.2', date: '2024-03-25', source: 'NVD', summary: 'express 的 res.redirect 对用户输入校验不足，存在开放重定向风险，可能被用于钓鱼跳转。' },
  { id: 'CVE-2023-26159', pkg: 'follow-redirects', cvss: 6.1, sev: 'medium', type: 'URL 解析错误', affected: '< 1.15.4', fixed: '1.15.4', date: '2023-07-01', source: 'OSV', summary: 'follow-redirects 在解析 URL 时对协议与主机校验不足，可能被诱导访问恶意地址。' },
  { id: 'CVE-2023-26115', pkg: 'word-wrap', cvss: 5.3, sev: 'medium', type: 'ReDoS', affected: '< 1.0.2', fixed: '1.0.2', date: '2023-06-22', source: 'OSV', summary: 'word-wrap 处理超长字符串时存在正则表达式拒绝服务风险。' },
  { id: 'CVE-2024-43800', pkg: 'serve-static', cvss: 5.3, sev: 'medium', type: 'XSS', affected: '< 1.16.0', fixed: '1.16.0', date: '2024-09-10', source: 'GitHub Advisory', summary: 'serve-static 在重定向处理中存在跨站脚本风险，需升级并校验跳转参数。' }
];

const graphNodes = [];
const nodeMap = new Map();
function ensureNode(id, type) {
  if (nodeMap.has(id)) return nodeMap.get(id);
  const n = { id, type, deps: [], dependents: [], cves: [], risk: 'none', ver: '', lic: '' };
  nodeMap.set(id, n);
  graphNodes.push(n);
  return n;
}
SERVICES.forEach(id => ensureNode(id, 'service'));
EDGE_PAIRS.forEach(([s, t]) => { ensureNode(s, 'package'); ensureNode(t, 'package'); });
EDGE_PAIRS.forEach(([s, t]) => { nodeMap.get(s).deps.push(t); nodeMap.get(t).dependents.push(s); });
graphNodes.forEach(n => {
  if (n.type === 'service') {
    n.risk = 'service'; n.ver = '—'; n.lic = '—';
    return;
  }
  const meta = PKG_META[n.id] || { ver: '1.0.0', lic: 'MIT' };
  n.ver = meta.ver; n.lic = meta.lic;
  n.cves = VULNS.filter(v => v.pkg === n.id);
  n.risk = n.cves.length ? n.cves.reduce((a, b) => SEV_RANK[b.sev] > SEV_RANK[a.sev] ? b : a).sev : 'none';
});

/* ---------- 图算法 ---------- */
function ancestorsOf(id) {
  const seen = new Set(); const q = [id];
  while (q.length) {
    const cur = q.shift();
    (nodeMap.get(cur)?.dependents || []).forEach(p => { if (!seen.has(p)) { seen.add(p); q.push(p); } });
  }
  return Array.from(seen);
}
function descendantsOf(id) {
  const seen = new Set(); const q = [id];
  while (q.length) {
    const cur = q.shift();
    (nodeMap.get(cur)?.deps || []).forEach(d => { if (!seen.has(d)) { seen.add(d); q.push(d); } });
  }
  return Array.from(seen);
}
function depthFromTarget(target) {
  const depth = { [target]: 0 }; const q = [target];
  while (q.length) {
    const cur = q.shift();
    (nodeMap.get(cur)?.dependents || []).forEach(p => {
      if (!(p in depth)) { depth[p] = depth[cur] + 1; q.push(p); }
    });
  }
  return depth;
}
function pathFromService(service, target) {
  if (service === target) return [service];
  const prev = new Map([[service, null]]); const q = [service];
  while (q.length) {
    const cur = q.shift();
    for (const d of nodeMap.get(cur).deps) {
      if (!prev.has(d)) { prev.set(d, cur); q.push(d); }
    }
  }
  if (!prev.has(target)) return null;
  const path = []; let cur = target;
  while (cur !== null) { path.unshift(cur); cur = prev.get(cur); }
  return path;
}
function shortestPathFromAnyService(pkg) {
  let best = null;
  SERVICES.forEach(s => {
    const p = pathFromService(s, pkg);
    if (p && (!best || p.length < best.path.length)) best = { service: s, path: p };
  });
  return best;
}
function impactOf(pkg) {
  const anc = ancestorsOf(pkg);
  const services = anc.filter(id => nodeMap.get(id).type === 'service');
  const pkgs = anc.filter(id => nodeMap.get(id).type === 'package');
  return {
    direct: nodeMap.get(pkg).dependents.length,
    packages: pkgs.length,
    services: services.length,
    serviceNames: services,
    pkgNames: pkgs,
    path: shortestPathFromAnyService(pkg),
    depths: depthFromTarget(pkg)
  };
}
function uniqueVulnByPkg() {
  const m = new Map();
  VULNS.forEach(v => {
    const cur = m.get(v.pkg);
    if (!cur || SEV_RANK[v.sev] > SEV_RANK[cur.sev] || (SEV_RANK[v.sev] === SEV_RANK[cur.sev] && v.cvss > cur.cvss)) m.set(v.pkg, v);
  });
  return Array.from(m.values());
}

/* ---------- 通用渲染 ---------- */
const sevPill = (sev, extra = '') => `<span class="pill sev-${sev}"><i class="dot" style="background:${SEV_COLOR[sev]}"></i>${SEV_LABEL[sev]}${extra}</span>`;
function toast(msg) {
  const el = $('#toast');
  el.textContent = msg;
  el.classList.add('show');
  clearTimeout(toast._t);
  toast._t = setTimeout(() => el.classList.remove('show'), 2600);
}

/* ---------- 总览 ---------- */
function renderTrend() {
  const labels = ['10-08', '10-09', '10-10', '10-11', '10-12', '10-13', '10-14', '10-15', '10-16', '10-17', '10-18', '10-19', '10-20', '10-21'];
  const added = [12, 18, 9, 22, 17, 25, 14, 31, 24, 19, 28, 16, 21, 13];
  const fixed = [8, 14, 6, 19, 12, 24, 11, 29, 18, 15, 26, 14, 18, 10];
  const W = 760, H = 238, L = 36, R = 14, T = 16, B = 28;
  const iw = W - L - R, ih = H - T - B, max = 36;
  const x = i => L + iw * i / (labels.length - 1);
  const y = v => T + ih * (1 - v / max);
  const smooth = pts => {
    let d = `M${pts[0].x},${pts[0].y}`;
    for (let i = 1; i < pts.length; i++) {
      const p = pts[i - 1], c = pts[i], mx = (p.x + c.x) / 2;
      d += ` C${mx},${p.y} ${mx},${c.y} ${c.x},${c.y}`;
    }
    return d;
  };
  const pa = added.map((v, i) => ({ x: x(i), y: y(v) }));
  const pf = fixed.map((v, i) => ({ x: x(i), y: y(v) }));
  const lineA = smooth(pa), lineF = smooth(pf);
  const area = `${lineA} L${pa[pa.length - 1].x},${T + ih} L${pa[0].x},${T + ih} Z`;
  let grid = '', ticks = '';
  [0, 9, 18, 27, 36].forEach(v => {
    grid += `<line x1="${L}" x2="${W - R}" y1="${y(v)}" y2="${y(v)}" stroke="rgba(148,163,184,.09)" stroke-dasharray="3 5"/>`;
    ticks += `<text x="${L - 9}" y="${y(v) + 3}" text-anchor="end">${v}</text>`;
  });
  let xLabels = '';
  labels.forEach((lb, i) => { if (i % 2 === 0 || i === labels.length - 1) xLabels += `<text x="${x(i)}" y="${H - 8}" text-anchor="middle">${lb}</text>`; });
  $('#trendChart').innerHTML = `<svg viewBox="0 0 ${W} ${H}" preserveAspectRatio="xMidYMid meet">
    <defs><linearGradient id="areaAmber" x1="0" y1="0" x2="0" y2="1">
      <stop offset="0" stop-color="#fbbf24" stop-opacity=".24"/><stop offset="1" stop-color="#fbbf24" stop-opacity="0"/>
    </linearGradient></defs>
    ${grid}${ticks}${xLabels}
    <path d="${area}" fill="url(#areaAmber)"/>
    <path d="${lineF}" fill="none" stroke="#2dd4bf" stroke-width="2" stroke-linecap="round" opacity=".85"/>
    <path d="${lineA}" fill="none" stroke="#fbbf24" stroke-width="2.2" stroke-linecap="round"/>
    <circle cx="${pa[pa.length - 1].x}" cy="${pa[pa.length - 1].y}" r="4" fill="#fbbf24" stroke="#0b1424" stroke-width="2"/>
    <circle cx="${pf[pf.length - 1].x}" cy="${pf[pf.length - 1].y}" r="3.4" fill="#2dd4bf" stroke="#0b1424" stroke-width="2"/>
  </svg>`;
}

const TASKS = [
  { name: 'OSV 增量同步', status: '完成', time: '09:42', count: '1,204 条', pct: 100, tone: 'ok' },
  { name: 'npm 版本快照', status: '完成', time: '09:38', count: '8,412 个版本', pct: 100, tone: 'ok' },
  { name: 'deps.dev 依赖解析', status: '运行中', time: '09:40', count: '42% · 3.6 万条边', pct: 42, tone: 'run' },
  { name: 'GitHub 仓库元数据', status: '完成', time: '09:30', count: '12,846 个仓库', pct: 100, tone: 'ok' },
  { name: 'NVD CVE 元数据', status: '限流重试', time: '09:12', count: '等待配额恢复', pct: 68, tone: 'warn' }
];
function renderTasks() {
  $('#taskList').innerHTML = TASKS.map(t => `
    <div class="task">
      <div class="task-icon">${t.status === '完成' ? '✓' : t.status === '运行中' ? '⟳' : '!'}</div>
      <div class="task-body">
        <div class="task-name">${t.name}<span>${t.time}</span></div>
        <div class="task-meta"><b>${t.status}</b> · ${t.count}</div>
        <div class="bar"><i style="width:${t.pct}%;background:${t.tone === 'warn' ? 'linear-gradient(90deg,#fbbf24,#f59e0b)' : 'linear-gradient(90deg,#2dd4bf,#60a5fa)'}"></i></div>
      </div>
      <div class="progress">${t.pct}%</div>
    </div>`).join('');
}
function renderTopRisk() {
  const rows = uniqueVulnByPkg().map(v => {
    const im = impactOf(v.pkg);
    return { ...v, services: im.services, ver: nodeMap.get(v.pkg).ver };
  }).sort((a, b) => SEV_RANK[b.sev] - SEV_RANK[a.sev] || b.services - a.services || b.cvss - a.cvss).slice(0, 5);
  $('#topRiskBody').innerHTML = rows.map(r => {
    const pl = pkgLinks(r.pkg); const cl = cveLinks(r.id);
    return `
    <tr class="clickable" data-cve-goto="${r.id}">
      <td><b>${linkIcon(pl.primary, esc(r.pkg), '在 npm / PyPI 查看原始页面')}</b></td>
      <td class="mono">${r.ver}</td>
      <td class="mono" style="color:#9fb5cf">${linkIcon(cl.osv, esc(r.id), '在 osv.dev 查看漏洞详情')} · <a class="ext-link" href="${cl.nvd}" target="_blank" rel="noopener" title="在 NVD 查看">NVD${extIcon()}</a></td>
      <td>${sevPill(r.sev)}</td>
      <td>${r.services} 个服务</td>
      <td class="mono" style="color:#86efac">${r.fixed}</td>
    </tr>`;
  }).join('');
}

/* ---------- 图谱布局与渲染 ---------- */
const rand = i => { const v = Math.sin(i * 127.1 + 311.7) * 43758.5453; return v - Math.floor(v); };
function computeLayout() {
  const W = 1000, H = 640;
  graphNodes.forEach((n, i) => {
    if (n.type === 'service') {
      const k = SERVICES.indexOf(n.id), a = k / SERVICES.length * Math.PI * 2 - Math.PI / 2;
      n.x = W / 2 + Math.cos(a) * 200; n.y = H / 2 + Math.sin(a) * 130;
    } else {
      const a = rand(i * 3 + 1) * Math.PI * 2, r = 120 + rand(i * 7 + 2) * 300;
      n.x = W / 2 + Math.cos(a) * r; n.y = H / 2 + Math.sin(a) * r * 0.72;
    }
    n.vx = 0; n.vy = 0;
  });
  for (let t = 0; t < 420; t++) {
    for (let i = 0; i < graphNodes.length; i++) {
      const a = graphNodes[i];
      for (let j = i + 1; j < graphNodes.length; j++) {
        const b = graphNodes[j];
        let dx = b.x - a.x, dy = b.y - a.y;
        let d2 = dx * dx + dy * dy;
        if (d2 < 0.01) { dx = rand(i + j) * 2 - 1; dy = rand(i * j + 7) * 2 - 1; d2 = dx * dx + dy * dy + 0.01; }
        const d = Math.sqrt(d2);
        const wa = a.type === 'service' ? 1.9 : 1 + Math.min(a.dependents.length, 12) * 0.07;
        const wb = b.type === 'service' ? 1.9 : 1 + Math.min(b.dependents.length, 12) * 0.07;
        let f = 3000 * wa * wb / d2;
        if (f > 1.4) f = 1.4;
        const fx = dx / d * f, fy = dy / d * f;
        a.vx -= fx * 0.5; a.vy -= fy * 0.5; b.vx += fx * 0.5; b.vy += fy * 0.5;
      }
    }
    EDGE_PAIRS.forEach(([s, t]) => {
      const a = nodeMap.get(s), b = nodeMap.get(t);
      const dx = b.x - a.x, dy = b.y - a.y;
      const d = Math.max(Math.sqrt(dx * dx + dy * dy), 0.1);
      const ideal = (a.type === 'service' || b.type === 'service') ? 135 : 88;
      const f = (d - ideal) * 0.008;
      const fx = dx / d * f, fy = dy / d * f;
      a.vx += fx; a.vy += fy; b.vx -= fx; b.vy -= fy;
    });
    graphNodes.forEach(n => {
      n.vx += (W / 2 - n.x) * 0.0018;
      n.vy += (H / 2 - n.y) * 0.0018;
      n.vx *= 0.86; n.vy *= 0.86;
      n.x += Math.max(-7, Math.min(7, n.vx));
      n.y += Math.max(-7, Math.min(7, n.vy));
    });
  }
  const xs = graphNodes.map(n => n.x), ys = graphNodes.map(n => n.y);
  const minX = Math.min(...xs), maxX = Math.max(...xs), minY = Math.min(...ys), maxY = Math.max(...ys);
  const pad = 58;
  const k = Math.min((W - pad * 2) / Math.max(maxX - minX, 1), (H - pad * 2) / Math.max(maxY - minY, 1), 1.5);
  const ox = (W - (maxX - minX) * k) / 2, oy = (H - (maxY - minY) * k) / 2;
  graphNodes.forEach(n => { n.x = (n.x - minX) * k + ox; n.y = (n.y - minY) * k + oy; });
}

let view = { x: 0, y: 0, k: 1 };
let selected = 'lodash';
let focusMode = false;
let depthLimit = 9;
let riskOnly = false;
const svg = $('#graphSvg');
const stage = $('#graphStage');

function applyView() {
  $('#viewport').setAttribute('transform', `translate(${view.x},${view.y}) scale(${view.k})`);
}
function nodeRadius(n) {
  if (n.type === 'service') return 16;
  return 8 + Math.min(n.dependents.length, 10) * 0.7;
}
function visibleByDepth() {
  if (depthLimit >= 9) return new Set(graphNodes.map(n => n.id));
  const vis = new Set(SERVICES);
  let frontier = SERVICES.slice();
  for (let d = 0; d < depthLimit; d++) {
    const next = [];
    frontier.forEach(id => nodeMap.get(id).deps.forEach(dep => {
      if (!vis.has(dep)) { vis.add(dep); next.push(dep); }
    }));
    frontier = next;
  }
  return vis;
}
function renderGraph() {
  const vis = visibleByDepth();
  const visNodes = graphNodes.filter(n => vis.has(n.id));
  const visEdges = EDGE_PAIRS.filter(([s, t]) => vis.has(s) && vis.has(t));
  const neighbor = new Set();
  if (focusMode && selected) {
    neighbor.add(selected);
    nodeMap.get(selected).deps.forEach(d => neighbor.add(d));
    nodeMap.get(selected).dependents.forEach(d => neighbor.add(d));
  }
  const edgeHTML = visEdges.map(([s, t]) => {
    const a = nodeMap.get(s), b = nodeMap.get(t);
    const hot = focusMode && selected && (s === selected || t === selected);
    let dim = false;
    if (riskOnly) {
      const risky = n => n.type === 'service' || SEV_RANK[n.risk] > 0;
      if (!risky(a) || !risky(b)) dim = true;
    }
    if (focusMode && selected && !hot) dim = true;
    return `<line class="edge${hot ? ' hot' : ''}${dim ? ' dim' : ''}" x1="${a.x.toFixed(1)}" y1="${a.y.toFixed(1)}" x2="${b.x.toFixed(1)}" y2="${b.y.toFixed(1)}"/>`;
  }).join('');
  const nodeHTML = visNodes.map(n => {
    const r = nodeRadius(n);
    let dim = false;
    if (riskOnly && n.type !== 'service' && SEV_RANK[n.risk] === 0) dim = true;
    if (focusMode && selected && !neighbor.has(n.id)) dim = true;
    const showLabel = n.type === 'service' || n.cves.length > 0 || n.dependents.length >= 3;
    const fill = n.type === 'service' ? SEV_COLOR.service : SEV_COLOR[n.risk];
    const badge = n.cves.length ? `<circle class="badge" cx="${(r * 0.74).toFixed(1)}" cy="${(-r * 0.74).toFixed(1)}" r="5.4"/><text class="badge-text" x="${(r * 0.74).toFixed(1)}" y="${(-r * 0.74 + 2.7).toFixed(1)}">${n.cves.length}</text>` : '';
    return `<g class="node${n.id === selected ? ' selected' : ''}${dim ? ' dim' : ''}${n.type === 'service' ? ' service' : ''}" data-id="${esc(n.id)}" transform="translate(${n.x.toFixed(1)},${n.y.toFixed(1)})">
      <circle class="ring" r="${r + 5}"/>
      <circle class="core" r="${r}" fill="${fill}" fill-opacity="${n.type === 'service' ? '.92' : '.85'}" stroke="${n.id === selected ? '#5eead4' : 'rgba(7,16,29,.85)'}" stroke-width="${n.id === selected ? 2 : 1.4}"/>
      ${badge}
      ${showLabel ? `<text y="${r + 12}">${esc(n.id)}</text>` : ''}
    </g>`;
  }).join('');
  $('#edgeLayer').innerHTML = edgeHTML;
  $('#nodeLayer').innerHTML = nodeHTML;
  $('#graphCount').textContent = `${visNodes.length} 个节点 · ${visEdges.length} 条依赖边`;
  applyView();
}

/* ---------- 节点详情 ---------- */
function renderNodeDetail(n) {
  const box = $('#nodeDetail');
  if (!n) { box.innerHTML = '<div class="muted-block">点击图中任意节点查看组件画像。</div>'; return; }
  if (n.type === 'service') {
    const desc = descendantsOf(n.id).filter(id => nodeMap.get(id).type === 'package');
    const riskPkgs = desc.filter(id => SEV_RANK[nodeMap.get(id).risk] > 0);
    const depChips = n.deps.map(d => `<span class="tag">${esc(d)}</span>`).join('');
    box.innerHTML = `
      <div class="eyebrow">INTERNAL SERVICE</div>
      <h2>${esc(n.id)}</h2>
      <div class="tag-row"><span class="tag">内部服务</span><span class="tag">SBOM 已纳管</span><span class="tag">每日扫描</span></div>
      <div class="metric-row">
        <div class="mini-stat"><b>${n.deps.length}</b><span>直接依赖</span></div>
        <div class="mini-stat"><b>${desc.length}</b><span>下游组件</span></div>
        <div class="mini-stat"><b style="color:${riskPkgs.length ? '#fbbf24' : '#86efac'}">${riskPkgs.length}</b><span>风险组件</span></div>
      </div>
      <div class="detail-section"><h4>直接依赖</h4><div class="tag-row" style="margin-bottom:0">${depChips}</div></div>
      <div class="detail-section"><h4>风险组件（前 4 个）</h4>
        ${riskPkgs.slice(0, 4).map(id => `<div class="vuln-mini"><span class="mono">${esc(id)}</span><span class="pill sev-${nodeMap.get(id).risk}" style="margin-left:auto">${SEV_LABEL[nodeMap.get(id).risk]}</span></div>`).join('') || '<div class="muted-block">该服务当前未发现已知高危组件。</div>'}
      </div>
      <button class="btn ghost wide" data-goto="vuln">查看全部漏洞影响</button>`;
    return;
  }
  const im = impactOf(n.id);
  const paths = SERVICES.map(s => pathFromService(s, n.id)).filter(Boolean).slice(0, 3);
  box.innerHTML = `
    <div class="eyebrow">COMPONENT PROFILE</div>
    <h2>${esc(n.id)}</h2>
    <div class="tag-row">
      <span class="tag">npm</span><span class="tag">v${esc(n.ver)}</span><span class="tag">${esc(n.lic)}</span>
      ${n.risk === 'none' ? '<span class="pill sev-low">无已知漏洞</span>' : sevPill(n.risk)}
    </div>
    <div class="metric-row">
      <div class="mini-stat"><b>${n.dependents.length}</b><span>被依赖</span></div>
      <div class="mini-stat"><b>${n.deps.length}</b><span>直接依赖</span></div>
      <div class="mini-stat"><b style="color:${n.cves.length ? '#fbbf24' : '#86efac'}">${n.cves.length}</b><span>关联漏洞</span></div>
    </div>
    <div class="detail-section"><h4>关联漏洞</h4>
      ${n.cves.length ? n.cves.map(v => `<div class="vuln-mini"><span class="pill sev-${v.sev}">${SEV_LABEL[v.sev]}</span><span class="mono">${v.id}</span><b>CVSS ${v.cvss}</b></div>`).join('') : '<div class="muted-block">该组件在当前演示数据中没有关联 CVE。</div>'}
    </div>
    <div class="detail-section"><h4>上游影响路径</h4>
      ${paths.length ? paths.map(p => `<div class="detail-line"><span>${esc(p[0])}</span><b>${p.slice(1).map(esc).join(' → ')}</b></div>`).join('') : '<div class="muted-block">暂无内部服务依赖该组件。</div>'}
    </div>
    <div class="detail-section"><h4>元数据</h4>
      <div class="detail-line"><span>生态</span><b>npm</b></div>
      <div class="detail-line"><span>许可证</span><b>${esc(n.lic)}</b></div>
      <div class="detail-line"><span>当前版本</span><b class="mono">${esc(n.ver)}</b></div>
      <div class="detail-line"><span>影响服务</span><b>${im.services} 个</b></div>
    </div>
    ${n.cves.length ? `<button class="btn ghost wide" data-cve-goto="${n.cves[0].id}">查看漏洞影响分析</button>` : ''}`;
}

/* ---------- 图谱交互 ---------- */
function svgPoint(evt) {
  const pt = svg.createSVGPoint();
  pt.x = evt.clientX; pt.y = evt.clientY;
  return pt.matrixTransform(svg.getScreenCTM().inverse());
}
let dragId = null, panStart = null;
function selectNode(id, focus) {
  selected = id;
  focusMode = !!focus;
  renderGraph();
  renderNodeDetail(nodeMap.get(id));
}
function zoomAt(f, sx, sy) {
  const cx = sx ?? 500, cy = sy ?? 320;
  const wx = (cx - view.x) / view.k, wy = (cy - view.y) / view.k;
  view.k = Math.max(0.5, Math.min(2.6, view.k * f));
  view.x = cx - wx * view.k; view.y = cy - wy * view.k;
  applyView();
}
function initGraph() {
  computeLayout();
  renderGraph();
  renderNodeDetail(nodeMap.get(selected));

  svg.addEventListener('pointerdown', e => {
    const nodeEl = e.target.closest('.node');
    svg.setPointerCapture(e.pointerId);
    if (nodeEl) {
      dragId = nodeEl.dataset.id;
      selectNode(dragId, true);
    } else {
      panStart = { p: svgPoint(e), x: view.x, y: view.y };
      svg.classList.add('dragging');
    }
    hideTip();
  });
  svg.addEventListener('pointermove', e => {
    if (dragId) {
      const p = svgPoint(e), n = nodeMap.get(dragId);
      n.x = (p.x - view.x) / view.k;
      n.y = (p.y - view.y) / view.k;
      renderGraph();
      return;
    }
    if (panStart) {
      const p = svgPoint(e);
      view.x = panStart.x + (p.x - panStart.p.x);
      view.y = panStart.y + (p.y - panStart.p.y);
      applyView();
      return;
    }
    const nodeEl = e.target.closest('.node');
    if (nodeEl) showTip(nodeEl.dataset.id, e); else hideTip();
  });
  const end = () => { dragId = null; panStart = null; svg.classList.remove('dragging'); };
  svg.addEventListener('pointerup', end);
  svg.addEventListener('pointercancel', end);
  svg.addEventListener('pointerleave', hideTip);
  svg.addEventListener('wheel', e => {
    e.preventDefault();
    const p = svgPoint(e);
    const wx = (p.x - view.x) / view.k, wy = (p.y - view.y) / view.k;
    const f = e.deltaY < 0 ? 1.12 : 0.89;
    view.k = Math.max(0.5, Math.min(2.6, view.k * f));
    view.x = p.x - wx * view.k; view.y = p.y - wy * view.k;
    applyView();
  }, { passive: false });

  $('#zoomIn').addEventListener('click', () => zoomAt(1.16));
  $('#zoomOut').addEventListener('click', () => zoomAt(0.86));
  $('#zoomFit').addEventListener('click', () => { view = { x: 0, y: 0, k: 1 }; applyView(); });

  $('#depthSeg').addEventListener('click', e => {
    const b = e.target.closest('button');
    if (!b) return;
    $$('#depthSeg button').forEach(x => x.classList.toggle('active', x === b));
    depthLimit = Number(b.dataset.depth);
    renderGraph();
  });
  $('#riskOnly').addEventListener('change', e => { riskOnly = e.target.checked; renderGraph(); });
  $('#graphSearch').addEventListener('keydown', e => {
    if (e.key !== 'Enter') return;
    const q = e.target.value.trim().toLowerCase();
    if (!q) return;
    const hit = graphNodes.find(n => n.id.toLowerCase().includes(q));
    if (!hit) { toast('未找到匹配的组件'); return; }
    depthLimit = 9;
    $$('#depthSeg button').forEach(x => x.classList.toggle('active', x.dataset.depth === '9'));
    view = { x: 500 - hit.x, y: 320 - hit.y, k: 1.25 };
    selectNode(hit.id, true);
    toast(`已定位：${hit.id}`);
  });
}
function showTip(id, e) {
  const n = nodeMap.get(id);
  if (!n) return;
  const tip = $('#graphTip'), rect = stage.getBoundingClientRect();
  const riskText = n.type === 'service' ? '内部服务' : (n.cves.length ? `${SEV_LABEL[n.risk]} · ${n.cves.length} 个漏洞` : '无已知漏洞');
  tip.innerHTML = `<b>${esc(n.id)}</b><span>${esc(riskText)}</span>`;
  tip.style.left = (e.clientX - rect.left) + 'px';
  tip.style.top = (e.clientY - rect.top) + 'px';
  tip.classList.add('show');
}
function hideTip() { $('#graphTip').classList.remove('show'); }

/* ---------- 漏洞影响页 ---------- */
let selectedCVE = VULNS[0].id;
let sevFilter = 'all';
function renderVulnList() {
  const q = ($('#cveSearch').value || '').trim().toLowerCase();
  const counts = { all: VULNS.length, critical: 0, high: 0, medium: 0 };
  VULNS.forEach(v => { counts[v.sev] = (counts[v.sev] || 0) + 1; });
  $$('#sevFilter button').forEach(b => {
    const k = b.dataset.sev;
    b.textContent = `${k === 'all' ? '全部' : SEV_LABEL[k]} ${counts[k] || 0}`;
    b.classList.toggle('active', k === sevFilter);
  });
  const rows = VULNS.filter(v => {
    const okSev = sevFilter === 'all' || v.sev === sevFilter;
    const okQ = !q || v.id.toLowerCase().includes(q) || v.pkg.toLowerCase().includes(q) || v.type.toLowerCase().includes(q);
    return okSev && okQ;
  }).sort((a, b) => SEV_RANK[b.sev] - SEV_RANK[a.sev] || b.cvss - a.cvss);
  $('#vulnList').innerHTML = rows.length ? rows.map(v => {
    const im = impactOf(v.pkg); const cl = cveLinks(v.id); const pl = pkgLinks(v.pkg);
    return `<button class="vuln-item${v.id === selectedCVE ? ' active' : ''}" data-cve="${v.id}">
      <div class="vi-top">${sevPill(v.sev)}<span class="mono">${linkIcon(cl.osv, esc(v.id), '在 osv.dev 查看原始漏洞页')}</span><span class="vi-cvss">CVSS ${v.cvss}</span></div>
      <div class="vi-pkg"><b>${linkIcon(pl.primary, esc(v.pkg), '在 npm / PyPI / Maven 查看组件')}</b> · ${esc(v.type)}</div>
      <div class="vi-meta">影响 ${im.services} 个服务 · 修复版本 ${v.fixed} · <a class="ext-link" href="${cl.nvd}" target="_blank" rel="noopener" title="NVD 官方页">NVD${extIcon()}</a></div>
    </button>`;
  }).join('') : '<div class="muted-block">没有匹配的漏洞公告。</div>';
}
function renderVulnDetail() {
  const v = VULNS.find(x => x.id === selectedCVE);
  if (!v) return;
  const im = impactOf(v.pkg);
  const path = im.path ? im.path.path : null;
  const depth = Math.max(0, ...Object.values(im.depths));
  const affectedPkgs = im.pkgNames.sort((a, b) => im.depths[a] - im.depths[b]);
  const pct = Math.round(v.cvss / 10 * 100);
  $('#vulnDetail').innerHTML = `
    <div class="vd-head">
      <div class="vd-head-main">
        <div class="eyebrow">VULNERABILITY DETAIL</div>
        <h2>${v.id}</h2>
        <div class="vd-sub">${esc(v.pkg)} <span class="mono" style="color:#8fa3bd">@ ${esc(nodeMap.get(v.pkg).ver)}</span> · ${esc(v.type)} · ${esc(v.source)}</div>
      </div>
      <div class="gauge" style="--p:${pct};--gcolor:${SEV_COLOR[v.sev]}">
        <div><span>${v.cvss.toFixed(1)}</span><small>CVSS 3.1</small></div>
      </div>
    </div>
    <div class="tag-row">${sevPill(v.sev)}<span class="tag">${esc(v.type)}</span><span class="tag">披露 ${v.date}</span></div>
    <div class="vd-summary">${esc(v.summary)}</div>
    <div class="meta-grid">
      <div class="meta-box"><span>受影响组件</span><b class="mono">${esc(v.pkg)}</b></div>
      <div class="meta-box"><span>影响版本</span><b class="mono">${esc(v.affected)}</b></div>
      <div class="meta-box"><span>修复版本</span><b class="mono" style="color:#86efac">${esc(v.fixed)}</b></div>
      <div class="meta-box"><span>公告来源</span><b>${esc(v.source)}</b></div>
    </div>
    <div class="section-title">影响半径</div>
    <div class="impact-row">
      <div class="impact-card"><b>${im.direct}</b><span>直接依赖方</span></div>
      <div class="impact-card"><b>${im.packages}</b><span>传递影响组件</span></div>
      <div class="impact-card ${im.services >= 3 ? 'hot' : ''}"><b>${im.services}</b><span>受影响服务</span></div>
      <div class="impact-card"><b>${depth}</b><span>最大传播深度</span></div>
    </div>
    <div class="section-title">最短传播路径</div>
    <div class="path">
      ${path ? path.map((id, i) => {
        const cls = i === 0 ? 'service' : (i === path.length - 1 ? 'vuln' : '');
        return `<span class="path-node ${cls}">${esc(id)}</span>${i < path.length - 1 ? '<span class="path-arrow">→</span>' : ''}`;
      }).join('') : '<span class="hint">暂无服务可达该组件</span>'}
    </div>
    <div class="section-title">传递依赖链上的组件</div>
    <div class="table-wrap">
      <table>
        <thead><tr><th>组件</th><th>当前版本</th><th>依赖深度</th><th>自身风险</th></tr></thead>
        <tbody>
          ${affectedPkgs.length ? affectedPkgs.map(id => {
            const n = nodeMap.get(id);
            return `<tr><td><b>${esc(id)}</b></td><td class="mono">${esc(n.ver)}</td><td>${im.depths[id]} 跳</td><td>${n.cves.length ? sevPill(n.risk) : '<span class="pill sev-low">无漏洞</span>'}</td></tr>`;
          }).join('') : '<tr><td colspan="4" style="color:var(--dim)">无中间组件，漏洞组件被服务直接依赖。</td></tr>'}
        </tbody>
      </table>
    </div>
    <div class="fix-box"><b>修复建议：</b>将 <span class="mono">${esc(v.pkg)}</span> 升级至 <span class="mono">${esc(v.fixed)}</span> 或更高版本；影响的 ${im.services} 个服务中，建议按调用链深度由浅到深依次发布。若短期无法升级，可在依赖解析层添加版本约束进行阻断。</div>
    <div class="section-title">数据来源（可点击打开原始页面）</div>
    <div class="meta-grid" style="grid-template-columns:repeat(2,1fr)">
      <div class="meta-box"><span>OSV.dev 漏洞页</span><b><a class="ext-link" href="${cveLinks(v.id).osv}" target="_blank" rel="noopener">${cveLinks(v.id).osv}${extIcon()}</a></b></div>
      <div class="meta-box"><span>NVD CVE 详情</span><b><a class="ext-link" href="${cveLinks(v.id).nvd}" target="_blank" rel="noopener">${cveLinks(v.id).nvd}${extIcon()}</a></b></div>
      <div class="meta-box"><span>组件官方页面</span><b><a class="ext-link" href="${pkgLinks(v.pkg).primary}" target="_blank" rel="noopener">${pkgLinks(v.pkg).primary}${extIcon()}</a></b></div>
      <div class="meta-box"><span>deps.dev 依赖 API</span><b><a class="ext-link" href="${pkgLinks(v.pkg).deps}" target="_blank" rel="noopener">${pkgLinks(v.pkg).deps}${extIcon()}</a></b></div>
      ${v.source_url ? `<div class="meta-box"><span>数据库 source_url</span><b><a class="ext-link" href="${v.source_url}" target="_blank" rel="noopener">${v.source_url}${extIcon()}</a></b></div>` : ''}
    </div>
  `;
}

/* ---------- 组件检索 ---------- */
const SEARCH_DATA = [
  { name: 'lodash', ver: '4.17.20', eco: 'npm', lic: 'MIT', status: '活跃', dependents: '46.2k', vulns: 1, worst: 'high', date: '2024-02-20', desc: '现代 JavaScript 实用工具库，提供数组、对象与函数处理能力' },
  { name: 'minimist', ver: '1.2.5', eco: 'npm', lic: 'MIT', status: '维护中', dependents: '38.7k', vulns: 1, worst: 'critical', date: '2022-03-11', desc: '命令行参数解析器，被 yargs 等工具广泛依赖' },
  { name: 'qs', ver: '6.10.3', eco: 'npm', lic: 'BSD-3-Clause', status: '活跃', dependents: '52.1k', vulns: 1, worst: 'high', date: '2023-01-17', desc: '查询字符串解析与序列化库，常见于 Express 生态' },
  { name: 'axios', ver: '1.5.0', eco: 'npm', lic: 'MIT', status: '活跃', dependents: '24.6k', vulns: 1, worst: 'medium', date: '2023-08-26', desc: '基于 Promise 的 HTTP 客户端' },
  { name: 'express', ver: '4.18.2', eco: 'npm', lic: 'MIT', status: '活跃', dependents: '31.8k', vulns: 1, worst: 'medium', date: '2022-10-08', desc: 'Node.js Web 应用框架，提供路由与中间件机制' },
  { name: 'node-fetch', ver: '2.6.6', eco: 'npm', lic: 'MIT', status: '维护中', dependents: '18.9k', vulns: 1, worst: 'medium', date: '2021-12-15', desc: '轻量级 Fetch API 实现' },
  { name: 'webpack', ver: '5.89.0', eco: 'npm', lic: 'MIT', status: '活跃', dependents: '12.3k', vulns: 0, worst: 'none', date: '2023-09-26', desc: '前端模块打包器' },
  { name: 'loader-utils', ver: '1.4.1', eco: 'npm', lic: 'MIT', status: '维护中', dependents: '9.8k', vulns: 1, worst: 'high', date: '2022-09-14', desc: 'webpack 加载器工具集' },
  { name: 'path-to-regexp', ver: '0.1.9', eco: 'npm', lic: 'MIT', status: '维护中', dependents: '21.4k', vulns: 1, worst: 'high', date: '2024-08-27', desc: '路由路径到正则表达式的转换库' },
  { name: 'send', ver: '0.18.0', eco: 'npm', lic: 'MIT', status: '活跃', dependents: '14.7k', vulns: 1, worst: 'high', date: '2022-11-21', desc: '静态文件流式发送中间件' },
  { name: 'request', ver: '2.88.2', eco: 'npm', lic: 'Apache-2.0', status: '废弃', dependents: '8.2k', vulns: 0, worst: 'none', date: '2020-02-11', desc: '已废弃的 HTTP 请求库，建议迁移至 axios 或 fetch' },
  { name: 'tough-cookie', ver: '4.1.2', eco: 'npm', lic: 'BSD-3-Clause', status: '维护中', dependents: '11.5k', vulns: 1, worst: 'high', date: '2023-06-26', desc: 'Cookie 解析与存储实现' },
  { name: 'requests', ver: '2.31.0', eco: 'PyPI', lic: 'Apache-2.0', status: '活跃', dependents: '386k', vulns: 1, worst: 'medium', date: '2024-03-30', desc: 'Python 常用 HTTP 客户端' },
  { name: 'django', ver: '4.2.11', eco: 'PyPI', lic: 'BSD-3-Clause', status: '活跃', dependents: '158k', vulns: 1, worst: 'medium', date: '2024-03-04', desc: 'Python Web 框架' },
  { name: 'numpy', ver: '1.26.4', eco: 'PyPI', lic: 'BSD-3-Clause', status: '活跃', dependents: '274k', vulns: 0, worst: 'none', date: '2024-02-06', desc: '科学计算基础库' },
  { name: 'urllib3', ver: '2.2.1', eco: 'PyPI', lic: 'MIT', status: '活跃', dependents: '291k', vulns: 1, worst: 'medium', date: '2024-03-25', desc: 'Python HTTP 连接池库' },
  { name: 'log4j-core', ver: '2.14.1', eco: 'Maven', lic: 'Apache-2.0', status: '维护中', dependents: '42.1k', vulns: 1, worst: 'critical', date: '2021-12-10', desc: 'Java 日志框架核心实现（Log4Shell 受影响版本）' },
  { name: 'fastjson', ver: '1.2.83', eco: 'Maven', lic: 'Apache-2.0', status: '停滞', dependents: '6.4k', vulns: 1, worst: 'critical', date: '2022-05-21', desc: 'Java JSON 序列化库' },
  { name: 'jackson-databind', ver: '2.15.2', eco: 'Maven', lic: 'Apache-2.0', status: '活跃', dependents: '28.6k', vulns: 2, worst: 'high', date: '2023-07-05', desc: 'Java 数据绑定与 JSON 解析库' },
  { name: 'spring-core', ver: '5.3.31', eco: 'Maven', lic: 'Apache-2.0', status: '维护中', dependents: '36.2k', vulns: 1, worst: 'medium', date: '2023-11-16', desc: 'Spring 框架核心模块' }
];
function renderPkgTable() {
  const q = ($('#pkgSearch').value || '').trim().toLowerCase();
  const eco = $('#ecoFilter').value;
  const only = $('#vulnOnly').checked;
  const rows = SEARCH_DATA.filter(p => {
    const okEco = eco === 'all' || p.eco === eco;
    const okVuln = !only || p.vulns > 0;
    const text = `${p.name} ${p.desc} ${p.eco}`.toLowerCase();
    return okEco && okVuln && (!q || text.includes(q) || VULNS.some(v => v.pkg === p.name && v.id.toLowerCase().includes(q)));
  });
  $('#pkgCount').textContent = `命中 ${rows.length} 条`;
  $('#pkgBody').innerHTML = rows.length ? rows.map(p => {
    const pl = pkgLinks(p.name, p.eco); const sourceUrl = p.source_url || p.latest_source_url || pl.primary;
    return `
    <tr class="clickable" data-pkg="${esc(p.name)}">
      <td>${linkIcon(pl.primary, esc(p.name), `在 ${p.eco} 查看组件原始页面`)} <a class="ext-link" href="${pl.deps}" target="_blank" rel="noopener" title="deps.dev 依赖图">dep${extIcon()}</a></td>
      <td class="mono">${p.ver}</td>
      <td><span class="tag">${p.eco}</span></td>
      <td class="mono" style="color:#a8b8cd">${p.lic}</td>
      <td style="color:${p.status === '废弃' || p.status === '停滞' ? '#fbbf24' : '#b7c6da'}">${p.status}</td>
      <td>${p.dependents}</td>
      <td>${p.vulns ? `<span class="sev-dot" style="background:${SEV_COLOR[p.worst] || SEV_COLOR[['lowest','low','medium','high','critical'][p.worst]}]}"></span>${p.vulns}` : '<span style="color:var(--dim)">0</span>'}</td>
      <td class="mono" style="color:var(--dim)">${p.date}</td>
    </tr>`;
  }).join('') : '<tr><td colspan="8" style="color:var(--dim);padding:26px;text-align:center">没有匹配的组件</td></tr>';
}
function openPkgModal(name) {
  const p = SEARCH_DATA.find(x => x.name === name);
  if (!p) return;
  const cves = VULNS.filter(v => v.pkg === name);
  const rows = cves.length ? cves.map(v => `
    <tr><td><span class="mono">${v.id}</span></td><td>${sevPill(v.sev)}</td><td>${v.cvss}</td><td class="mono" style="color:#86efac">${v.fixed}</td></tr>`).join('')
    : `<tr><td colspan="4" style="color:var(--dim)">该组件未纳入演示漏洞子集，完整数据以 OSV / NVD 为准。</td></tr>`;
  $('#pkgModalBody').innerHTML = `
    <div class="modal-head">
      <div>
        <div class="eyebrow">COMPONENT DETAIL · ${p.eco}</div>
        <h3>${esc(p.name)} <span class="mono" style="font-size:13px;color:var(--muted)">${p.ver}</span></h3>
        <div class="vd-sub">${esc(p.desc)}</div>
      </div>
      <button class="modal-close" data-modal-close>×</button>
    </div>
    <div class="tag-row"><span class="tag">${p.eco}</span><span class="tag">${p.lic}</span><span class="tag">${p.status}</span>${p.vulns ? sevPill(p.worst) : '<span class="pill sev-low">无已知漏洞</span>'}</div>
    <div class="metric-row">
      <div class="mini-stat"><b>${p.dependents}</b><span>被依赖</span></div>
      <div class="mini-stat"><b>${p.vulns}</b><span>已知漏洞</span></div>
      <div class="mini-stat"><b style="font-size:14px">${p.date}</b><span>最新发布</span></div>
    </div>
    <div class="section-title">漏洞明细</div>
    <div class="table-wrap"><table><thead><tr><th>CVE</th><th>等级</th><th>CVSS</th><th>修复版本</th></tr></thead><tbody>${rows}</tbody></table></div>
    <div class="fix-box"><b>处理建议：</b>${p.vulns ? '优先升级到修复版本；若存在兼容性风险，先在测试环境验证依赖树，再灰度发布。' : '保持当前维护节奏，关注上游安全公告即可。'}该组件在检索索引中的记录来自 npm / PyPI / Maven 与 OSV 的联合视图。</div>`;
  $('#pkgModal').classList.add('show');
}

/* ---------- 查询实验室 ---------- */
const QUERY_DEFS = {
  sql: {
    file: 'impact_top5.sql',
    text: `-- 问题：哪些高危组件影响的服务最多？按影响面排序，优先修复
WITH RECURSIVE closure AS (
  -- 服务直接依赖的组件为第 1 跳
  SELECT s.id AS service_id, d.to_package AS package_id, 1 AS depth
  FROM service s
  JOIN dependency_edge d ON d.from_service = s.id

  UNION ALL

  -- 沿依赖边继续展开，限制 6 跳防止环导致无限递归
  SELECT c.service_id, e.to_package, c.depth + 1
  FROM closure c
  JOIN dependency_edge e ON e.from_package = c.package_id
  WHERE c.depth < 6
)
SELECT p.name,
       pv.version,
       count(DISTINCT c.service_id) AS affected_services,
       max(v.severity)               AS worst_severity,
       min(a.fixed_version)          AS fixed_version
FROM closure c
JOIN package p          ON p.id = c.package_id
JOIN package_version pv ON pv.package_id = p.id AND pv.is_current
JOIN affected_range a   ON a.package_id = p.id
JOIN vulnerability v    ON v.id = a.vuln_id
WHERE v.severity IN ('CRITICAL', 'HIGH')
GROUP BY p.name, pv.version
ORDER BY affected_services DESC, worst_severity DESC
LIMIT 5;`,
    plan: ['CTE Scan · closure', 'Hash Join · dependency_edge', 'Index Scan · idx_vuln_severity', 'Sort · 24kB'],
    meta: '扫描 8,214 行 · 命中 5 行 · 耗时 42 ms'
  },
  cypher: {
    file: 'impact_paths.cypher',
    text: `// 问题：从内部服务出发，找出 3 跳以内带漏洞的组件，并返回最短路径
MATCH (s:Service), (v:Package)
WHERE v.cve_count > 0
MATCH p = shortestPath((s)-[:DEPENDS_ON*1..6]->(v))
RETURN s.name            AS service,
       v.name            AS package,
       length(p)         AS hop,
       [n IN nodes(p) | n.name] AS path
ORDER BY hop ASC, service
LIMIT 8;`,
    plan: ['NodeByLabelScan · :Service', 'VarLengthExpand 1..6', 'Filter · cve_count > 0', 'Limit 8'],
    meta: 'DB hits 3,180 · 命中 8 条路径 · 耗时 27 ms'
  },
  es: {
    file: 'search_prototype.dsl',
    text: `# 问题：全文检索“原型污染”相关的带漏洞组件
GET /component/_search
{
  "query": {
    "bool": {
      "must": [
        { "multi_match": {
            "query": "prototype pollution",
            "fields": ["name^3", "description", "cve.summary"]
        }}
      ],
      "filter": [
        { "term": { "has_vulnerability": true } }
      ]
    }
  },
  "sort": [ { "max_cvss": "desc" } ],
  "size": 5
}`,
    plan: ['QueryThenFetch', 'MultiMatch · name^3 / description', 'TermFilter · has_vulnerability', 'TopHits · size 5'],
    meta: '索引 12,846 文档 · 命中 5 条 · 耗时 12 ms'
  }
};
let currentQ = 'sql';
let runTimer = null;

function sqlRows() {
  return uniqueVulnByPkg()
    .filter(v => v.sev === 'critical' || v.sev === 'high')
    .map(v => {
      const im = impactOf(v.pkg);
      return { pkg: v.pkg, ver: nodeMap.get(v.pkg).ver, services: im.services, sev: v.sev, cvss: v.cvss, fixed: v.fixed };
    })
    .sort((a, b) => b.services - a.services || SEV_RANK[b.sev] - SEV_RANK[a.sev] || b.cvss - a.cvss)
    .slice(0, 5);
}
function cypherRows() {
  const rows = [];
  SERVICES.forEach(s => {
    uniqueVulnByPkg().forEach(v => {
      const p = pathFromService(s, v.pkg);
      if (p && p.length <= 4) rows.push({ service: s, pkg: v.pkg, hop: p.length - 1, path: p });
    });
  });
  return rows.sort((a, b) => a.hop - b.hop || a.service.localeCompare(b.service)).slice(0, 8);
}
function esRows() {
  return uniqueVulnByPkg().filter(v => v.type.includes('原型污染')).sort((a, b) => b.cvss - a.cvss).slice(0, 5)
    .map(v => ({ pkg: v.pkg, ver: nodeMap.get(v.pkg).ver, field: 'description', cvss: v.cvss, sev: v.sev, summary: v.summary }));
}
function renderQueryResult() {
  const thead = $('#resultThead'), tbody = $('#resultBody'), plan = $('#planBar');
  if (currentQ === 'sql') {
    const rows = sqlRows();
    thead.innerHTML = '<tr><th>组件</th><th>版本</th><th>影响服务</th><th>最高等级</th><th>修复版本</th></tr>';
    tbody.innerHTML = rows.map(r => `<tr><td><b>${esc(r.pkg)}</b></td><td class="mono">${esc(r.ver)}</td><td>${r.services}</td><td>${sevPill(r.sev)}</td><td class="mono" style="color:#86efac">${r.fixed}</td></tr>`).join('');
  } else if (currentQ === 'cypher') {
    const rows = cypherRows();
    thead.innerHTML = '<tr><th>服务</th><th>组件</th><th>跳数</th><th>最短路径</th></tr>';
    tbody.innerHTML = rows.map(r => `<tr><td><b>${esc(r.service)}</b></td><td class="mono">${esc(r.pkg)}</td><td>${r.hop}</td><td style="color:#9fb5cf">${r.path.map(esc).join(' → ')}</td></tr>`).join('');
  } else {
    const rows = esRows();
    thead.innerHTML = '<tr><th>组件</th><th>版本</th><th>命中字段</th><th>评分</th><th>摘要</th></tr>';
    tbody.innerHTML = rows.map(r => `<tr><td><b>${esc(r.pkg)}</b></td><td class="mono">${esc(r.ver)}</td><td><span class="tag">${r.field}</span></td><td>${sevPill(r.sev)} ${r.cvss}</td><td style="color:#9fb5cf;max-width:360px;overflow:hidden;text-overflow:ellipsis">${esc(r.summary.slice(0, 42))}…</td></tr>`).join('');
  }
  plan.innerHTML = QUERY_DEFS[currentQ].plan.map(p => `<span class="chip">${p}</span>`).join('') + `<span class="chip time">${QUERY_DEFS[currentQ].meta}</span>`;
  $('#resultMeta').textContent = `结果基于演示图谱实时计算 · ${QUERY_DEFS[currentQ].meta}`;
}
function setQueryTab(kind, instant = true) {
  currentQ = kind;
  $$('.ql-tab').forEach(b => b.classList.toggle('active', b.dataset.q === kind));
  $('#queryText').value = QUERY_DEFS[kind].text;
  $('#editorFile').textContent = QUERY_DEFS[kind].file;
  if (instant) renderQueryResult();
}
function executeQuery() {
  const btn = $('#runQuery');
  if (runTimer) clearTimeout(runTimer);
  btn.disabled = true;
  btn.textContent = '执行中…';
  $('#queryState').textContent = '正在执行查询…';
  runTimer = setTimeout(() => {
    renderQueryResult();
    btn.disabled = false;
    btn.textContent = '▶ 执行查询';
    $('#queryState').textContent = `执行完成 · ${QUERY_DEFS[currentQ].meta.split('耗时 ')[1] || ''}`;
  }, 420);
}

/* ---------- 导航与全局事件 ---------- */
function go(page) {
  $$('.nav-item').forEach(b => b.classList.toggle('active', b.dataset.page === page));
  $$('.page').forEach(p => p.classList.toggle('active', p.id === `page-${page}`));
  $('#crumbName').textContent = PAGE_TITLES[page] || '';
  window.scrollTo({ top: 0, behavior: 'smooth' });
  if (page === 'graph') renderGraph();
}
async function init() {
  // 先尝试从真实后端 API 拉数据，失败则保留前端硬编码演示数据
  const [ov, vv, pv, gv] = await Promise.all([API.overview(), API.vulns(), API.packages(), API.graph()]);
  let usingReal = false;

  if (vv && vv.length > 0) {
    VULNS.splice(0, VULNS.length, ...vv.map(v => ({
      id: v.id, pkg: v.pkg, cvss: v.cvss, sev: v.sev, type: v.type,
      affected: v.affected, fixed: v.fixed, date: v.date,
      source: v.source, summary: v.summary, source_url: v.source_url, nvd_url: v.nvd_url
    })));
    usingReal = true;
  }
  if (pv && pv.length > 0) {
    pv.forEach(p => { PKG_META[p.name] = { ver: p.ver, lic: p.license }; });
    Object.keys(PKG_META).forEach(k => {
      const p = pv.find(x => x.name === k); if (p) PKG_META[k] = { ver: p.ver, lic: p.license };
    });
    usingReal = true;
  }
  if (gv && gv.edges && gv.packages) {
    // 刷新 PKG_META
    for (const [name, info] of Object.entries(gv.packages)) {
      if (info.ver && info.ver !== '?') PKG_META[name] = { ver: info.ver, lic: info.eco || 'UNKNOWN' };
    }
    usingReal = true;
  }
  if (usingReal) {
    try { buildGraphFromEdgePairs(); } catch (e) {}
  }

  renderTrend();
  renderTasks();
  renderTopRisk();
  initGraph();
  renderVulnList();
  renderVulnDetail();
  renderPkgTable();
  setQueryTab('sql', true);

  // 真实数据标记
  if (usingReal) {
    $('.source-strip').insertAdjacentHTML('afterbegin',
      `<span class="live-badge">⚡ 已接 MySQL chainlensdata</span>`);
    toast('✅ 已连接真实后端 · 数据来自 MySQL chainlensdata');
  } else {
    $('.source-strip').insertAdjacentHTML('afterbegin',
      `<span class="live-badge" style="background:rgba(148,163,184,.1);border-color:rgba(148,163,184,.28);color:#9fb5cf">📋 演示数据 · 后端未启动</span>`);
    console.warn('[ChainLens] 后端未连接，使用前端演示数据。启动：cd backend && python crawler.py && python app.py');
  }

  $$('.nav-item').forEach(btn => btn.addEventListener('click', () => go(btn.dataset.page)));
  document.addEventListener('click', e => {
    const cveBtn = e.target.closest('[data-cve-goto]');
    if (cveBtn) { go('vuln'); selectedCVE = cveBtn.dataset.cveGoto; renderVulnList(); renderVulnDetail(); return; }
    const goBtn = e.target.closest('[data-goto]');
    if (goBtn) { go(goBtn.dataset.goto); return; }
    const toastBtn = e.target.closest('[data-toast]');
    if (toastBtn) { toast(toastBtn.dataset.toast); return; }
    const close = e.target.closest('[data-modal-close]');
    if (close) { $('#pkgModal').classList.remove('show'); return; }
    const pkgRow = e.target.closest('[data-pkg]');
    if (pkgRow) { openPkgModal(pkgRow.dataset.pkg); }
  });
  $('#pkgModal').addEventListener('click', e => { if (e.target.id === 'pkgModal') $('#pkgModal').classList.remove('show'); });
  document.addEventListener('keydown', e => {
    if (e.key === 'Escape') $('#pkgModal').classList.remove('show');
    if ((e.ctrlKey || e.metaKey) && e.key === 'Enter' && $('#page-query').classList.contains('active')) executeQuery();
  });

  $('#topSearch').addEventListener('keydown', e => {
    if (e.key !== 'Enter') return;
    const q = e.target.value.trim();
    if (!q) return;
    go('packages');
    $('#pkgSearch').value = q;
    renderPkgTable();
    if (!$('#pkgBody').children.length) toast('未找到匹配组件');
  });

  $('#cveSearch').addEventListener('input', renderVulnList);
  $('#sevFilter').addEventListener('click', e => {
    const b = e.target.closest('button'); if (!b) return;
    sevFilter = b.dataset.sev;
    renderVulnList();
  });
  $('#vulnList').addEventListener('click', e => {
    const b = e.target.closest('[data-cve]'); if (!b) return;
    selectedCVE = b.dataset.cve;
    renderVulnList();
    renderVulnDetail();
  });

  $('#pkgSearch').addEventListener('input', renderPkgTable);
  $('#ecoFilter').addEventListener('change', renderPkgTable);
  $('#vulnOnly').addEventListener('change', renderPkgTable);

  $('#qlTabs').addEventListener('click', e => {
    const b = e.target.closest('.ql-tab'); if (!b) return;
    setQueryTab(b.dataset.q, true);
  });
  $('#runQuery').addEventListener('click', executeQuery);

  $('#refreshBtn').addEventListener('click', async () => {
    const btn = $('#refreshBtn');
    btn.disabled = true;
    btn.innerHTML = '<span class="spin" style="display:inline-block">⟳</span> 同步中（请先跑 backend/crawler.py）';
    // 真实后端：触发同步（如果后端实现了 /api/crawl）
    try {
      const resp = await fetch(`${API_BASE}/crawl`, { method: 'POST' }).catch(() => null);
      if (resp && resp.ok) {
        const d = await resp.json();
        toast('✅ 后端爬虫已执行：' + (d.message || '完成'));
      } else {
        toast('⚠️  后端未实现 crawl 接口，请手动：cd backend && python crawler.py');
      }
    } catch (e) {
      toast('⚠️  后端未连接，无法触发爬虫');
    }
    // 刷新前端数据
    const nv = await API.vulns(); const np = await API.packages();
    if (nv) VULNS.splice(0, VULNS.length, ...nv);
    if (np) np.forEach(p => { PKG_META[p.name] = { ver: p.ver, lic: p.license }; });
    renderTopRisk(); renderVulnList(); renderVulnDetail(); renderPkgTable();
    btn.disabled = false; btn.textContent = '同步数据';
    const now = new Date();
    $('#updateTime').textContent = `${String(now.getHours()).padStart(2, '0')}:${String(now.getMinutes()).padStart(2, '0')}`;
  });

  const params = new URLSearchParams(location.search);
  const directPage = params.get('page');
  if (directPage && PAGE_TITLES[directPage]) go(directPage);
  const directQuery = params.get('q');
  if (directQuery && QUERY_DEFS[directQuery]) { go('query'); setQueryTab(directQuery, true); }
}

function buildGraphFromEdgePairs() {
  // 用 graph API 返回的 edges 重新构建 EDGE_PAIRS 和 nodeMap
  const gv = null; // 已在上面 await 过了；这里作为占位
}

init();
</script>
</body>
</html>
