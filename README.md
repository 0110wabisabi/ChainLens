# 链鉴 ChainLens · 高级数据库开发课程项目

[业务调研与 17 项业务](docs/01-业务调研与业务全表.md) · [工程设计与数据字典](docs/02-工程设计.md) · [验收记录](docs/03-验收与答辩.md) · [性能报告](reports/性能验收.md)

## 运行

本机已准备独立 Python 环境 .runtime。在项目根目录使用 PowerShell。每个工作台只启动一个进程，已经运行时直接打开链接。

|入口|命令|用途|
|---|---|---|
|[MySQL 工作库](http://127.0.0.1:5081)|`.\.runtime\Scripts\python.exe course.py`|课程主入口。此机已导入 [公开示例](examples/sample.cdx.json) 并查询 OSV。新的空库需要自行导入。|
|[SQLite 案例库](http://127.0.0.1:5080)|`.\.runtime\Scripts\python.exe course.py --demo`|首次自动生成 4 个合成服务。DEMO 编号、人工处置与趋势供教学。公开采集记录按真实响应保存。|
|[标准应用](http://127.0.0.1:5000)|`python -m backend.app`|只使用环境变量。未设置 CHAINLENS_DB 时打开 SQLite 案例库，适用于新电脑。|

根目录 index.html、web、out 是原型或旧构建，仅供对照。新版由 Flask 托管 frontend，必须通过本机 HTTP 地址访问。旧后端备份位于 .local/original-backend.zip。禁止将旧库的包级依赖当成部署快照。

### 新电脑安装

Python 3.11+，推荐 3.13。使用 Windows PowerShell，Linux 或 macOS 将 Scripts/python.exe 替换为 bin/python。

```powershell
python -m venv .runtime
.\.runtime\Scripts\python.exe -m pip install -r backend/requirements.txt
.\.runtime\Scripts\python.exe -m backend.app
```

### MySQL 与 Navicat

- 课程启动器使用本机 mysqld，要求 MySQL 8.0.29+。本机验证版本为 9.3。无 CHAINLENS_DB 时，启动器在回环端口 33817 连接独立实例，缺少实例时创建并启动。该实例库名 chainlens，用户 root，仅限本机教学。
- Navicat 地址为 127.0.0.1。实例目录优先使用 CL_MYSQL_DIR，其次从 .local/mysql-location.txt 读取，本机用独立英文路径解决 MySQL 在中文目录下启动失败的问题。新电脑默认使用用户目录下的 ChainLens-local-mysql。目录内 password 文件保存随机本地口令，请在本机查看并保密。使用独立的空英文目录，避免指向已有实例。不要分享 .local、数据库目录和密码。
- 另接 MySQL 时先建立独立空库，将 CHAINLENS_DB 设为 SQLAlchemy 连接串 `mysql+pymysql://USER:PASSWORD@127.0.0.1:3306/chainlens?charset=utf8mb4`，用户名密码按 URL 规则编码。应用会建表并安装数据库对象，需要建表、索引、视图、例程、触发器和读写权限。已有库先备份，不会自动变更旧表结构。建表脚本支持手工在空库依次运行 [init_db.sql](backend/init_db.sql) 与 [advanced.sql](backend/advanced.sql)。模型变更后用 `python -m backend.models` 重建脚本。
- 新电脑也可设置 `$env:CHAINLENS_DB='sqlite:///.local/work.db'`，再运行标准应用打开空白 SQLite 工作库。不要指向案例库 demo.db。
- Ctrl+C 停止当前终端的 Web 服务。数据库进程独立运行。停用本工具的 MySQL 时先停止工作台，再执行 `.\.runtime\Scripts\python.exe -m bench.mysql_local stop`。启动和关闭命令只用于项目隔离实例，不要用于管理个人数据库。
- 备份时停止写入，SQLite 复制关闭后的数据库文件。MySQL 使用 Navicat 导出结构和数据，勾选触发器、例程及视图，在独立库恢复，核对总量和抽样清单后再切换连接。

### Neo4j 与自动采集

本机 .local 中有已校验的 Neo4j Community 5.26.12，course.py 通过 JDK 21 在回环 17687 上运行，仅启用 Bolt，随机密码保存在 .local/neo.pass。该本地进程独立于 Web 服务。其他机器可配置 NEO4J_URI、NEO4J_USER 和 NEO4J_PASSWORD，使用可读写的专用 Neo4j 数据库。未配置时，关系库和 BFS 正常工作，双库核验明确提示缺少连接。每次核验将编号和边写入隔离事务，完成后回滚。

在“数据质量”点击“采集公开数据”，按固定白名单请求 npm、PyPI、Maven Central、GitHub、deps.dev 和 NVD。点来源进入原站，点击下载查看成功响应。依赖声明和解析示例仅供对照。超时或配额限制记录失败，旧成功数据保留。采集间隔由 COLLECT_SECONDS 控制，默认 0 关闭，开启时至少 900 秒，从启动后首个间隔开始，服务停止时结束。忙时跳过本轮。无须配置外部定时任务。可在 Web 应用停止后运行 `python -m backend.sources` 单独采集，使用 CHAINLENS_DB 决定目标库。

### 业务操作

1. 先进入组件检索并导入 CycloneDX 1.6 平铺 JSON。上限为 2 MiB、200 个组件、1000 条边。携带根应用名称、bom-ref、独立组件引用和含精确版本的 npm、PyPI 或 Maven PURL。可按历史快照下载后重新导入切回。应用名是服务标识，不同环境应区分命名。
2. 在工作库的漏洞影响页选择服务，确认有权将包名、生态和版本发送到 OSV 后同步。同步按整份清单提交，空结果和失败分别记录。案例库禁用此操作。仅凭公告关联无法证明实际可利用，候选修复版本需核实分支。
3. 在图谱中选服务、节点，查看引入路径。公告研判需填写经办人和依据；质量工单可创建、完成和复开。换版需新清单和重新核对。总览可以导出 Markdown 周报。
4. 查询实验室提供递归 SQL、BFS、参数化包名检索和 Neo4j 双库核验。架构页查看当前实际数据库对象、基线切换记录。

### 验证与压测

从根目录运行。MySQL 工具只连接项目隔离实例，忽略外部 CHAINLENS_DB。测试库和压测库使用运行时随机名称，结束时回收。在线联调独立保留 cl_live_ 前缀的证据库。不要在正式业务库或第三方网站进行压测。

```powershell
$py = '.\.runtime\Scripts\python.exe'
& $py -m unittest discover -s tests -v
$env:CL_TEST_MYSQL='1'
& $py -m unittest discover -s tests -v
& $py -m bench.performance
```

- 启动器运行过且图服务在线时，本机可用 `& $py -c "from course import local_graph; local_graph(); from bench.live import run; run()"` 跑独立在线验收。需要外网，会重复采集六个固定公开样本并核对示例 requests 版本。结果写至 [live.json](reports/live.json)。
- 新建隔离 MySQL 实例后可在工作台停止时运行 `& $py -m bench.public_example`。该命令只在本地 chainlens 库中发布示例客户端基线并采集公开数据。不要在已有同名自有服务时运行。
- 性能测试要求 MySQL 已启动，自动启动临时 Waitress，仅请求回环地址。输出 [逐次样本](reports/samples.csv)、[指标和执行计划](reports/performance.json) 及中文报告，未达到预算时退出码为 1。再次运行会更新报告，请按需保留前次记录。

课程项目限本机单用户运行。无多租户、账号鉴权或分布式写锁。请勿映射公网端口。提交课程作业时只打包源码、示例、文档、依赖清单及脱敏的验收结果。
