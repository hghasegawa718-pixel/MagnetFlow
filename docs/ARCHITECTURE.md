# MagnetFlow 开发与排障手册 · 重构前基线

> **当前实现见 [CURRENT.md](CURRENT.md)**。本页保留 `830024e` 与第一轮删除修复的观察，便于追溯回归。旧构建命令、类数量、注册数、状态文件及验证结果不代表后续重构版本。

**读者：** 下一位要改磁流的人。**基线：** `main` 的 `830024e`（2026-12-20，215 个历史提交）及本次工作区的删除修复。发布脚本标注 27.6 / 266，**不是说 27.6 已经带了修复**。

维护这个项目，第一步是分清三件事：**从哪里发起、状态属于谁、最后哪个文件进了包**。新建磁力和重启恢复不是同一路径；一条任务、一条记录、一个磁盘文件也不是一回事。

- [01 按现象找入口](#index) · [02 仓库与调用图](#map) · [03 输入、解析与选择](#preview)
- [04 选路与九线差异](#routes) · [05 下载、并发与恢复](#runtime) · [06 落盘、打开与去重](#storage)
- [07 删除故障复盘与验收](#delete) · [08 页面、服务与工具](#services) · [09 状态文件与诊断](#state)
- [10 构建与验证](#build) · [11 分阶段重构](#refactor) · [12 源码索引与变更历史](#sources)

**证据怎么读：** 下文“现状”来自仓库源码和 Git 差异；“本机验证”指确实运行过的检查；“风险”是代码允许出现的情况，并非每台设备都复现；“建议”是下一步设计。未逐行审计第三方字节码，未在线验证各服务当前可用性。类名优先于易漂移的行号。源文件链接以仓库内本页为基准。

<a id="index"></a>
## 01 · 按现象找入口

| 用户现象 | 从这里开始读 | 最有区分度的证据 |
|---|---|---|
| 按删除没反应 | `NewUi.buildDownload` 的 `refreshDone`、`loop`、`sMulti` | 是否弹出确认框？没有就先查触摸与定时重建，不要先改权限 |
| 提示删除，文件还在 | `confirmDeletion → TaskStore.deleteSelected → TaskDeletion` | 对照文件数、移除行数、失败数，再核对原 URI 与目录 |
| 只想清除列表 | `confirmDeletion(false)` | 文件字节不变；任务历史少一行 |
| 下载后目录有文件，列表没有 | `ParallelCloud.onDone`、各引擎收尾、`TaskStore.addFile` | 是目录还是文件？有无 `dedup`？公共复制是否成功？ |
| 文件选错或不全 | `showPreviewList → Settings → 线路实现` | 预览的相对路径、序号基准、云端返回顺序、最终文件集合 |
| 雷达一直转或选错线 | `ParallelPick.buildRouter → MagnetRouter.probeAll → RouteSelector2.pick` | 比较已注册、探测返回、保留、最终分发四个集合 |
| 暂停按钮变了，字节还在增长 | `LiveTask.paused/pausedNow`、具体下载循环 | 采样同一 Run 的实际写入增量，而非按钮颜色 |
| 划掉后任务不恢复 | `LiveTask.saveLive → PoolService.onStartCommand` | 是否走绑定 Run 的分支？是否存在有效快照及实际分段文件？ |
| 修改源码后手机行为没变 | `scripts/build.sh → scripts/splice.py → deploy.sh` | 校对编译输入、最终 DEX 中的类和版本，不只看 APK 文件名 |

<a id="map"></a>
## 02 · 仓库与调用图

### 2.1 基线规模和代码所有权

`830024e` 的 `poolsrc` 有 82 个 Java 源文件、30,407 行（按换行符统计）；本次增加 `TaskDeletion`。`smali` 有 438 个文件，其中 `com/coretools/magnet` 下 150 个，包含匿名类和内部类。`refcls` 有 24 个编译参考类；`assets/wk` 有 9 张格式/选择图标。**这几组数字不是同一种“业务类数”。**

| 路径 | 主要职责 | 修改前的判断 |
|---|---|---|
| `poolsrc/com/coretools/magnet/` | 新 UI、任务、路由、存储、服务和部分引擎 | 当前业务开发首选；下文 Java 类默认在这里 |
| `poolsrc/com/coretools/magnet/line/` | 4 个 Java 线路类 | 与 `smali/.../line` 按运行时类名交叉核对 |
| `smali/smali/com/coretools/magnet/` | Activity、旧下载服务、路由、监听接口、BT 桥、部分线路 | 是仓库快照；现有 Java 编译脚本不汇编这个目录 |
| `refcls/` | `LineEngine`、`DownloadListener`、`LineProbe` 等编译期类型 | 能编译只证明签名可见，仍要对照打包后实现 |
| `poolsrc/androidx/`、`poolsrc/com/xunlei/` | 兼容类型与 SDK 桥 | 不在现有业务 javac 的两个 glob 内 |
| `scripts/`、根脚本和 `*.py` | 编译、壳包拼接、部署期改写 | 部分输入在仓库外，具体见第 10 节 |

最大的维护压力集中在 `NewUi`（基线 4,154 行）、`CilizhaiV1`（2,273）、`PoolMaint`（2,123）、`HeadlessFlow`（1,956）、`LineTrial`（1,715）。拆分先围绕**数据所有权和副作用**，不以每个文件减到某行数作为目标。

### 2.2 两条主要执行路径

```text
MainActivity.onCreate → NewUi.install → buildDownload
  ├─ askMagnet → forcePreview → MagnetPreview → showPreviewList
  │                                      └─ Settings 写本次勾选
  └─ startMagnet → TaskRunner.start → LiveTask.RUNS[key]
                     └─ ParallelPick.buildRouter → probeAll → RouteSelector2.pick
                           ├─ bt → ParallelBt.runBt → BtDownload → BtSession
                           ├─ 其他 → ParallelCloud.run → engineOf → download
                           └─ 无匹配/取消/异常 → 结束 Run（注意异常分支）
                完成产物 → TaskStore / PubMove → URI + tasks.jsonl → 历史卡片

旧 Activity 工作线程 / 恢复 / 部分测试入口
  └─ DownloadService → 引擎 → DownloadListener → LiveTask 静态状态
                    └─ 部分入口启动 RetryWatch，与 RetryPlan 配合换线
```

最短阅读路径：[NewUi](../poolsrc/com/coretools/magnet/NewUi.java) → [TaskRunner](../poolsrc/com/coretools/magnet/TaskRunner.java) → [ParallelPick](../poolsrc/com/coretools/magnet/ParallelPick.java) → [RouteSelector2](../poolsrc/com/coretools/magnet/RouteSelector2.java) → [ParallelBt](../poolsrc/com/coretools/magnet/ParallelBt.java) / [ParallelCloud](../poolsrc/com/coretools/magnet/ParallelCloud.java) → [TaskStore](../poolsrc/com/coretools/magnet/TaskStore.java)。

`2a726c2` 之后普通新建入口直接调用 `TaskRunner.start`；反射写回旧 `editMagnet` 只是同步输入框。`ParallelPick` 的 **buildRouter** 仍在用，不代表 **start** 那条旧排队路径也在用。恢复入口则可见 [PoolService](../poolsrc/com/coretools/magnet/PoolService.java) 和 [DownloadService](../smali/smali/com/coretools/magnet/ui/DownloadService.smali)。排错前先记入口，不要把两条流程拼成一条。

<a id="preview"></a>
## 03 · 输入、解析与文件选择

### 3.1 三种来源，三个容易混淆的点

1. **手动/剪贴板**：`askMagnet` 构造对话框，`forcePreview` 先走 `normalizeMagnet`。接受 `magnet:`、40 位十六进制、32 位 Base32。前缀通过不等于参数已校验。剪贴板磁力是在预填之后写入，可能盖掉外部输入。
2. **外部打开**：`install` 读 `ACTION_VIEW`，约 400 ms 后预填；根部署脚本为 `singleTask` 的 `onNewIntent` 加入口。接收到 HTTP 或 `.torrent` 字符串不代表 `normalizeMagnet` 会把它解析成种子。遇到外部打开失败，先确认 URI 类型和实际走到的分支。
3. **选本地种子**：`SeedPickerActivity` 用 `TorrentFile.readAll/parse` 得到列表。`startLocal` 用 BT 掩码；已有云端列表时 `startCloud` 直接交给 `PikpakPick.download`；另一分支把磁力放入 `cfg.pending_magnet`，由 `watchPendingMagnet` 轮询消费。该页另用 `SeedSelect`，不是标准磁力预览的 `Settings` 三件套。

### 3.2 谁赢得预览

[MagnetPreview.start](../poolsrc/com/coretools/magnet/MagnetPreview.java) 同时尝试缓存（能取 hash 时）、`XunleiEngine.magnetFiles`、`TeraboxEngine.previewFiles` 和 DHT。约 4 秒后若还没出结果，再启动 `PikpakPick.resolve`。`AtomicBoolean.compareAndSet` 门控的是**首个终态**，不只是成功；DHT 先回错误也可能压住迟来的成功。UI 收到结果后回主线程展示，失败时可重试或跳过预览。关闭加载框不等于所有后台线程已取消。

### 3.3 选择数据契约

| 表达 | 示例（虚构） | 读写约定 |
|---|---|---|
| 预览列表 | `A/demo.mp4`、`B/sub.srt` | 保留路径，UI 位置从 0 起 |
| `cfg.sel_idx` | `1,3` | 文件序号从 1 起，解析时去重排序；空值正常表示整包 |
| `cfg.sel_total` | `4` | 原始列表总数，不是视频过滤后的可见数 |
| `cfg.sel_names` | `demo.mp4\t1024\nsub.srt\t80` | 尾名、Tab、字节数；换行分项。丢失父目录 |
| `ParallelBt.pickOf` | `[1,0,1,0]` | 数组下标从 0 起；1 为保留，0 为忽略 |

`partialPick()` 要求选中数组非空、总数已知且选中数小于总数。`showPreviewList` 提交前检查内部 `downloads` 和公共 `Download/CoreTools` 顶层的名字与大小；全命中才拦截。它不递归，不能证明哈希相同，也不必然识别系统自动重命名的副本。

**并发风险：** [Settings](../poolsrc/com/coretools/magnet/Settings.java) 把选择同时写进进程静态变量与偏好，不属于某个 Run。`forcePreview` 用旧 `taskSlotBusy()` 判断何时清空，而新 `TaskRunner` 不占这个槽。A 正在探测，B 打开预览并清空勾选，A 随后才调用 `pickOf`，就可能拿错选择。回归时用两个列表不同且有相同序号的种子交错测试。

<a id="routes"></a>
## 04 · 选路与九线差异

### 4.1 先区分“支持、注册、命中、入选”

`RouteSelector2.buildTable()` 列 9 条；`ParallelPick.buildRouter()` 的 `names` 数组列 8 个引擎，不含 `XunleiEngine`。构造、加载和 `add` 用反射，异常可能被忽略，实际数量还会更少。根部署脚本给旧 `MainActivity`、优先表和探测上限补了迅雷，不等于修改了这个 Java 数组。迅雷能用于**预览**也不代表能被**当前下载入口**选中。

[MagnetRouter.probeAll](../smali/smali/com/coretools/magnet/engine/MagnetRouter.smali) 提交并行任务后依次读取 Future。单个 Future 的超时不等于总超时。仓库原始 smali、部署后的超时补丁和最终包需要分开核对。`timeout-probe` 可能丢失原引擎名称。

### 4.2 按 `decide` 的执行顺序读

1. 汇总 `LineProbe`。大小优先 `TorrentCache.realSizeOf`，再用传入值，最后用探测值中位数。`pick` 常传 0。
2. 全局门槛：有效大小、可用空间均大于 0 且可用空间小于整包大小的两倍时标记 `disk_too_low`。`pick` 在 `logRow` 前返回空，缺一行决策日志不一定是探测卡死。
3. 检查池可用数、`RouteViolation` 负缓存、命中情况、部分勾选能力和线路容量。PikPak、`isDiskLine` 在能算出选择大小时用选中量，其他云线按整包。全局磁盘检查仍按整包。静态容量表是代码假设，不是实时剩余配额。
4. 有直链的路径可做吞吐测试；`trialAll` 逐个调用 `LineTrial.probe`，不是所有阶段都并行。已测到速度的可跳过试提交。返回 `null`、提交成功、临时不可用、明确失败是不同状态。试提交可能有远端副作用，单测要替换网络层。
5. 比较器 `CMP` 先比本轮 `bps`，继而首字节延迟、限流标志、种子级验证、近期失败、线路类型、试提交耗时、大小是否未知、探测延迟，最后按名称等打破平局。**提交快不是下载快**；历史中位速度不是此比较器首选。
6. 记录 `kept/dropped/speeds/picked/confidence`。`confidence=verified` 表示候选中存在本轮正吞吐，不是所有线路都验证过。排序后还补读一次异步速度但没有重排，日志中第一名不一定是最后显示的最高速。`LineTrial.lastSpeedSince` 的线路和时间维度也要注意并发串值。
7. 未命中的不确定 P2SP 可留在展示列表但跳过最终选择。全零速时仍可能选有效候选；`pick` 没匹配到选择才尝试返回 BT 探针。磁盘不足或异常另行返回空。比较 `decide.picked` 与 `TaskRunner` 的 `picked=`，两者可能不同。

### 4.3 线路实现矩阵

| 标识 | 当前主要落点 | 选择和交付边界 |
|---|---|---|
| `bt` | `BtEngine` 探测；实际走 `ParallelBt → BtDownload → BtSession` | 元数据到达后设置文件优先级；完成时优先按选中尾名集合入库，同名跨目录需测试 |
| `webseed` | `WebseedEngine.smali → WsResume`，`WsParam` 解析 `ws=` | 整包源，命中后遇部分选择会被排除；Range 可用性影响续传 |
| `p2sp` | `P2spEngine.smali → SocketDownloader` | 整包源；部分勾选过滤，未命中但可重试的显示项不当作有效下载 |
| `xunlei` | `line/XunleiEngine`，SDK 桥和原生库 | 有预览与子任务取消选择逻辑；新建路由未列此类，核对入口后再判断可用性 |
| `pikpak` | `line/PikpakEngineV2`、`PikpakPick` | 部分接口把 1 基转 0 基；下载侧按名字和大小匹配，存在大小兜底，匹配不全要核对错误回调 |
| `terabox` | `line/TeraboxEngine.resolve/download` | 可发送 `selected_idx`；下载分支对返回列表按大小降序取第一个。云端选多个不等于手机落多个 |
| `torbox` | `TorboxEngine.smali → TorboxV1` | 有序号筛选，核对服务端顺序和预览是否一致；另有 `TorboxPick` 辅助路径 |
| `seedr` | `SeedrEngine.smali → SeedrV1` | 涉及名字、大小和序号匹配；区分远端任务完成和本地入库 |
| `cilizhai` | `CilizhaiEngine.smali → CilizhaiV1.downloadPicked` | 有 picks 即走选择路径，单选 1 也不例外；已有名字但全部失配时不盲退序号 |

**加线路的检查表：** 注册表与构造器 → `LineEngine` 签名和探测名 → 容量及部分选择能力 → 试提交的副作用与取消 → `download` 返回值和终态回调 → 输出文件集合 → HUD 和失败原因 → 部署后类是否仍可反射。单改线路卡片只改变展示。

<a id="runtime"></a>
## 05 · 下载、并发与进程恢复

### 5.1 活跃任务与兼容状态

[LiveTask](../poolsrc/com/coretools/magnet/LiveTask.java) 同时有 `RUNS`（ConcurrentHashMap）、`CUR`（InheritableThreadLocal）、`featuredKey` 和旧的静态字段。`TaskRunner` 用 `t-<hash>` 作键，取不到 hash 才退时间戳。线程绑定后 `start/progress/finish` 的 Run 分支会提前返回；`mirrorFeatured()` 将部分字段复制到旧主卡片，不复制全部标志。子线程可继承绑定，复用旧线程池时不应假设上下文自然正确。

| 动作 | 新 Run 路径 | 兼容路径或风险 |
|---|---|---|
| 开始 | 建 Run，写 `RUNS`，设 featured，启动工作线程 | 相同 hash 再次 `put` 会覆盖；旧回调按 key 删除可能误清新 Run |
| 进度 | BT 监听或动态代理更新 `done/total/rate/stage` | 旧静态 `progress` 有快照路径；多字段 volatile 不是一致性快照 |
| 暂停 | `pauseRun/resumeRun` 或 `requestPause/requestResume` | `pausedNow()` 检查 Run，`paused()` 只读静态位；标志改变不代表引擎停写 |
| 取消 | 子卡 `cancelRun(key)`；探测后检查 `r.cancel` | 主卡还用 `HttpAbort.abortAll`、控制文件和全局重试清理，可能影响其他任务 |
| 收尾 | Run 分支或监听移除 `RUNS[key]` | 旧 `finish` 则清 `live.json`、处理占位记录和其他清理；不要假设两者等价 |

注意主卡结束后的下一张：`mirrorFeatured` 在查不到 Run 时直接返回；其他卡片生成还嵌在主卡显示分支中。排查“后台还在跑，卡片没了”时看 `RUNS` 数量、`featuredKey` 与布尔状态三个值。

### 5.2 两类引擎的终态契约

- **BT**：`ParallelBt.runBt` 以 `files/downloads/dl-<hash>` 为目录启动 `BtDownload`。后者另起线程、创建会话、异步调优、轮询状态。完成条件是 `total>0 && done>=total` 或 `progress>=1 && done>0`；`0/0` 不是完成。当前源码中元数据 300 秒判断被常量关闭，但另有 60 秒无进展和连续空状态分支。错误文字“换线”不是已启动下一引擎的证据。
- **非 BT**：`ParallelCloud` 名字虽叫 Cloud，实际接收所有非 BT 路线。它反射 `engineOf` 和 `download(String, File, DownloadListener)`。监听接口为 `onStart(String,File,long)`、`onProgress(long,long,double)`、`onDone(File,long)`、`onError(String)`，见 [DownloadListener](../smali/smali/com/coretools/magnet/engine/DownloadListener.smali)。
- **必须核对终态**：`engineOf == null` 时 `ParallelCloud.run` 早退，调用者未消费返回值；引擎返回 true 却没有终态回调时也可能遗留 Run。反方向，部分引擎内部已经入库，`onDone` 还会再尝试。建议最终只允许一个组件提交结果，区分下载完成、发布中、发布成功和失败。

### 5.3 换线不等于续传

[RetryPlan](../poolsrc/com/coretools/magnet/RetryPlan.java) 管候选和当前线，[RetryWatch](../poolsrc/com/coretools/magnet/RetryWatch.java) 在旧路径观察进度和成败；`MainActivity$5`、`PickTest`、`PoolService.resumeNextLine` 中可见启动点。当前 `TaskRunner` 与 `ParallelCloud.onError` 没有对等的直接启动逻辑。不要以测试入口能自动换线推断普通 UI 也会。

`RouteSelector2` 有每个 hash 的 `RANKED` 和 `routeorder`，也有全局 `lastRanked`；`fullCsvOf` 会考虑 `RetryPlan.current`。恢复时核对此磁力的候选，而非只看上一条决策。`PoolService` 在多个生命周期钩子检查不到 24 小时的 `live.json`，用 Intent 把磁力、线路、候选交给旧服务。`saveLive()` 遇绑定 Run 直接返回，因此这不是完整的多任务恢复方案。

`WsResume` 探测 Range，将各段起止和当前位置写到 `<文件>.wsstate`，可从位置重连；不支持 Range 时有重下路径。BT 另有会话恢复数据。**恢复了卡片、恢复了原线路、从断点继续写入**要分别验证。至少核对重启前已写入的有效字节、重启后的起始位置和最终文件内容。

<a id="storage"></a>
## 06 · 从字节到可打开文件

```text
下载临时目录 → 引擎完成回调或主动登记
  → TaskStore.addFile / addFiles / addFilesByName
  → PubMove.moveOne → 公共 Download/CoreTools/ 或原路径
  → TaskStore.add → files/tasks.jsonl → NewUi.openTask
```

1. **产物选择**：`addFile` 收到目录时找最大文件；`addFiles` 递归并按时间与后缀过滤；`addFilesByName` 使用尾名集合。BT 先尝试尾名，缺清单时依据是否有选择走时间过滤或 `moveAll`。`PikpakEngineV2`、`SeedrV1`、`TorboxV1`、`CilizhaiV1` 还可能提前批量登记。不能仅看 `onDone(File)` 就断言所有线路都只存最大文件。
2. **去重**：`addFile` 过滤状态文件、处理占位名。当前的五分钟去重条件只比大小与时间，注释虽说“同名同大小”，实际没有比名字。两条不同的等长文件可能只入库一条。UI 提交前的查重是另一套判断。
3. **公开发布**：[PubMove](../poolsrc/com/coretools/magnet/PubMove.java) 在 API 29+ 插入 Downloads，置 `IS_PENDING=1`，复制后更新为 0，返回 `content://` 项 URI；旧系统直接移动或复制，返回未编码的 `file://` 绝对路径。`moveOne` 失败时 `addFile` 回退原路径。源文件删除结果、发布更新行数和写流失败后的 pending 项还缺少系统化处理。
4. **入库**：`TaskStore.add` 最近在前，最多 100 行；截断旧记录不删除实体。一次 add 的多个文件共用一个 `ts`。`addFailed` 也写历史，通常 `size=0, uri=""`。`list` 过滤 `running=true`，而 `listRunning` 又从 `list` 取 running，按当前实现得不到这些占位行。活跃卡主要另读 LiveTask。
5. **打开**：`openTask` 可验证 URI、按显示名查找或触发媒体扫描。显示名查询仅取首项，适合排查打开故障，不能复用为删除授权。重名文件在其他目录也可能存在。
6. **兜底扫描**：`sweep` 检查内部和外部专属 downloads 的顶层文件，不递归进入每个 `dl-<hash>`。跳过近期 5 分钟内修改项，比较 3 次、间隔 3 秒的实际占用字节。稳定不等于完整；只有收到正确回调才是主路径。本次让稳定等待离开任务写锁，单次扫描互斥，有活跃 Run 时跳过。

**一条历史记录示例（合成，非真机数据）**

```json
{"name":"demo.mp4","size":1024,"uri":"content://media/external/downloads/42","source":"bt","ts":1800000000000}
```

它没有独立任务 ID、原始相对路径、完成校验值或远端对象 ID。不能靠一行记录安全推断同磁力的所有文件。不要按标题递归删除目录。

<a id="delete"></a>
## 07 · 删除故障复盘与验收

### 7.1 把“删不了”拆成四种现象

| 现象 | `830024e` 的具体原因或嫌疑点 | 本次工作区处理 |
|---|---|---|
| 没有确认框 | `b34ff67` 只挡住 1 秒刷新；4 秒循环仍会调用 `refreshDone → removeAllViews`，可能在按压中拆掉按钮 | 两个轮询、后台刷新都避开多选；过期页面停止刷新，按住时不再排队重绘 |
| 确认后长时间没有反应 | 旧 `synchronized sweep` 等待每个候选约 9 秒，和历史写入共用锁；另有主线程同步扫描 | 提示处理中，后台操作；扫描等待不持历史锁，UI 强制收尾改为延迟扫盘 |
| 记录消失、文件仍在 | `1b9eb47` 先移记录再删文件，丢掉 `deleteFileFor` 的返回值；`false` 或 0 行曾被解释成文件已不存在 | 先检查并删除原目标；失败保留行，分别报告已删文件、移除记录、未完成数 |
| 选一条却关联多条 | 旧 `sPicked` 只存 `ts`，批量 `add` 复用时间戳 | 按 `ts + size + URI长度 + URI + name` 区分旧行；完全相同的重复键停止处理 |

**证据边界：** 代码能直接证明上述分支存在，尚未用故障手机上的原始条目复现具体是哪一种。如果旧版本已经移除了历史记录，新逻辑不会凭文件名找回或删除遗留文件。

### 7.2 现在的删除契约

- `NewUi.confirmDeletion` 在弹框前冻结目标；全选以当时展示集合为准。用户取消不执行。确认后退出多选，防止并发重复确认，`ui-del` 线程使用应用 Context。
- `TaskStore.deleteSelected` 在写锁内取历史快照，在锁外调用 [TaskDeletion.prepare](../poolsrc/com/coretools/magnet/TaskDeletion.java)。仅删记录模式不访问文件。没有实体的空地址零字节行只移记录，不算“已删文件”。
- `content://` 仅处理应用发布形态的 Downloads 单项 URI；先检查原项大小和 `Download/CoreTools/`，`ContentResolver.delete` 返回 1 才算成功。不把媒体库集合、同名首项或查询失败当成可删目标。
- `file://` 按历史写法剥离前缀，保留 `#`、`?`、`%`，检查规范路径、文件类型、大小及允许的下载根目录。路径和大小仍不是文件内容指纹；同路径同大小的替换文件需额外身份机制。
- `Result.commit` 在写锁内重读当前历史，只移除成功键；保留运行中、未选、批次期间新加的行和解析失败行。同目录临时文件同步后替换，一批写一次。文件删除和历史替换不是跨系统事务：若写历史失败，会明确提示，先核对后再仅删记录。
- 权限不足、URI 已失效、内容已变化或完全重复的旧行不会自动扩大范围。当前版本没有加入系统授权回调或模糊匹配。未来若引入 MediaStore 系统确认，需要保存待处理键，等系统回调后复查，用户取消时保留记录。

### 7.3 删除验收表

本机 JVM 测试见 [TaskDeletionTest](../tests/TaskDeletionTest.java)。真实文件测试仅在独立临时目录内进行；媒体库成功、零行和权限异常由替身模拟。真机验收用专门创建的测试记录，最后一步由操作者确认。

| 用例 | 期望结果 |
|---|---|
| 长按进入多选，停留超过 8 秒 | 两个删除按钮计数一致，跨 1 秒和 4 秒周期仍能弹框；取消后不改数据 |
| 同时间戳同名、不同 URI，勾其中一条 | 只处理所选 URI，另一条及其内容原样保留 |
| 仅删记录 | 历史减一，原文件可打开、大小不变，媒体删除调用数为零 |
| 本应用发布文件 + 权限不足文件 + 失败占位行 | 成功数、保留数分开；占位仅算记录。检查历史和文件两边 |
| 失效 URI、不同目录同名项 | 失败行留存，同名文件保持原样；不按名字猜删 |
| 文件已变、目录、根外文件、非法集合 URI | 不执行文件删除，提示核对 |
| 删除期间另一个任务完成 | 新行仍在；重启再看列表；核对 `TaskStore` 的 `deleteSelected files=… rows=… failed=…` |

“我的 → 清理下载残留”是 `Tools.cleanTemp`，清缓存是 `Tools.clearCache`，取消正在下载是 `LiveTask`，云端清理是 `CloudPurge/CloudCleanup`。这四种操作都不是这里的历史删除。

<a id="services"></a>
## 08 · 页面、后台服务与辅助功能

| 功能 | 实现和调用链 | 维护注意事项 |
|---|---|---|
| UI 与主题 | `MainActivity.onCreate → NewUi.install` 预建四页，底栏切可见性；`applyTheme/openDrawer` 读取 `ui.theme` | `sPages/sRefresh/sHudOverlay` 含 Activity 关联对象，重建和重复 Intent 后要看旧回调是否退出 |
| 下载管理 | `buildDownload` 渲染分段、主卡、并发卡、历史和多选；`RouteHudOverlay` 读阶段快照与最后决策 | 计时刷新还有业务动作；单一 HUD 不代表并行任务各有独立决策 |
| 账号池 | `buildAccounts`、`showLineAccounts`、`onResumeRefresh`、`HealthReport.recent` | 状态文件和部分账号文件 mtime 触发重建；区分历史体检时间与本次实际可用 |
| 线路页 | `buildLines → lineDetail` | 卡片的说明和静态上限不是当前 Router 的实际注册清单 |
| 我的与设置 | `buildMine/openSettings → Settings`、`Tools` | 包括网络、BT 代理、仅 Wi-Fi、通知、巡检、存储和日志。部分统计/清理直接在 UI 线程做 |
| 网络 | `Net.allowedNow`、`NetBind`、`NetProxy`、`NetSelfCheck` | Wi-Fi 条件、进程网络、代理选择、出口诊断分开排查；`Tools.testProxy` 的正 HTTP 状态包含 4xx/5xx |
| 通知 | `ProgressNotifier` 显示进度；`DownloadWatcher` 监听关闭写入/移动，稳定后按开关发通知；`Alert` 负责提示 | Watcher 优先外部专属目录，内部目录仅作回退，不会自动覆盖所有新任务子目录 |
| 文件清理 | `DirCleanup.sweepAsync` 清空子目录；`Tools.cleanTemp` 清临时后缀及空文件、预览缓存 | 后者也优先外部专属目录；没释放字节不代表没处理空文件。应排除活跃文件 |
| 云端清理 | `CloudPurge` 单任务调度；`CloudCleanup` 较大范围清理，另有线路专属实现 | 旧 `LiveTask.finish`、巡检、手动动作是不同入口；本地删除不调用它们。把远端清理同 UI 删除分开审查 |
| 备份和日志 | `PoolAlarm → Backup.export/restoreLatest`、`Tools.exportLogs` | 备份包含敏感数据及历史；恢复代码合并账号等，不等于恢复下载文件或重建历史。导出先清旧备份有丢失风险 |

### 后台为什么可能重复执行

`NewUi.install` 同时启动 `PoolAutoRefill`、安排 `PoolAlarm` 并拉起前台 `PoolService`。闹钟到点再安排下一轮并发 `ACTION_TICK`；服务还有 `pool-svc` 循环和 30 秒 tick 去重。`Settings.intervalMs` 默认 10 分钟，限制在 5–120 分钟；独立看护和手动按钮也可进入 `PoolMaint.runAll`。

`runAll` 异步执行，所以 `PoolService.cycle` 记录的 `last_cycle_ms` 更接近触发时刻。需要确认任务真的完成时，查看 `PoolMaint.dump` 输出和新一轮 `HealthReport`，而非只看常驻通知。`PoolService` 同时挂着 `AutoTest/RouteLab/PickTest` 等调试入口；独立的 `picktest-poll` 有自己的生命周期。建议发布版将调试任务与正式调度隔离，统一互斥、取消和完成通知。

<a id="state"></a>
## 09 · 状态文件、定位方法和证据

相对文件默认位于 `Context.getFilesDir()`；`cfg`、`ui`、`routeorder`、`poolmaint` 是 SharedPreferences 名，不是同名 JSON。应用包名以最终构建为准。

| 数据 | 写入 / 读取 | 适合回答的问题 |
|---|---|---|
| `tasks.jsonl` | `TaskStore` / UI、Watcher、备份等 | 记录是否真的存在、有没有 URI？一行不是一个完整任务 |
| `downloads/dl-<hash>/`、外部专属 `downloads`、公共 `Download/CoreTools` | 各引擎、`PubMove` | 内容处于下载、复制还是已发布阶段？ |
| `live.json` | 旧 `LiveTask.saveLive` / `PoolService` | `magnet,name,line,done,total,t` 是兼容快照，不是 Run 全量表 |
| `cfg.pending_magnet`、`pending_magnet.txt`、`pending_queue.jsonl` | 种子页 / 旧排队逻辑 / NewUi 轮询 | 新任务是否来自遗留队列？JSONL 可有 `m,idx,tot,names` |
| `ctl_cancel`、`ctl_pause`、`nextline.txt` | 控制和兼容恢复 | 是否有遗留控制标记或下一线路意图？不等于引擎已停 |
| `routehud.json` | `RouteSelector2.writeHud` / 雷达 | 最近阶段及各节点状态；多个任务共享快照 |
| `routeselect2.jsonl` | `logRow` / HUD 与诊断 | `kept,dropped,speeds,picked,confidence,elapsed_ms`；最后一行未必属于眼前任务 |
| `routestats.json`、`violations.json`、`routeorder` | `RouteStats`、`RouteViolation`、`RouteSelector2` | 近期失败、线路负缓存与候选顺序，别混成一张评分表 |
| `submit.log`、`bt.log` | `SubmitLog`、`BtDownload` | 预览命中、提交、部分 PARPROG 和 BT 进展；未必随工具导出 |
| `accounts/`、`poolstatus.json`、`poolmaint.log`、`health.jsonl` | `TokenStore`、`PoolMaint`、`HealthReport` | 前者是敏感数据；后几项区分汇总、维护结果与历史。汇总口径 `ok|target|total|dead` |
| `accounts/cilizhai_token.txt` | 登录页保存（覆盖写最新 token）/ `CredentialLoader.loadPool` 下载链读取 | 磁力宅 token 的下载链唯一来源；jsonl 只供体检。两处不一致就出现"有号但不下" |
| `cleanup.json` | `CloudCleanup` / `lastCleanText` | 最近的云清理结果，不是手机文件删除回执 |

**最少记录模板**：版本及入口、时间窗、临时任务代号、选择项数、探测数、最终线路、两次已写字节、终态回调、发布 URI 类型、历史变化、文件变化。仅保留排错所需字段。日志中可能有完整磁力、文件名和链接，备份可能含明文凭据；提交 issue 前移除这些内容。

**例：雷达显示选中，过一会卡片消失。** 先看对应时间 `TaskRunner picked`，再查 `ParallelCloud` 是否找到引擎、`onError` 或返回 false；若 `onDone` 已触发，查 `TaskStore` 的 `addFile skip/dedup` 与 `PubMove`。这比仅查最后一行 `routeselect2.jsonl` 更能区分“错选、下载失败、发布失败、只丢了显示”。

<a id="build"></a>
## 10 · 构建与验证：先证明编译的是这份代码

### 10.1 推荐的无安装检查

在仓库根目录运行 [check-local.sh](../scripts/check-local.sh)。它从当前 checkout 编译，输出到新建临时目录，不覆盖外部工程，不调用打包、签名或安装。脚本的默认路径适配当前维护环境，换机器使用变量显式指定。

```bash
# 只跑 JVM 测试：JDK 17 和 org.json JAR 即可
JAVA_HOME=/usr/lib/jvm/java-17-openjdk-arm64 \
  bash scripts/check-local.sh --test-only

# 同时验证 Android 业务 Java 与 D8
JAVA_HOME=/usr/lib/jvm/java-17-openjdk-arm64 \
  bash scripts/check-local.sh

git diff --check
git status --short --untracked-files=all
```

| 配置 | 需要的输入 |
|---|---|
| `JAVA_HOME` | JDK 17 根目录（含 `bin/java`、`bin/javac`）；Java 编译目标 `--release 8` |
| `JSON_JAR` | 桌面 JVM 可用的 org.json，默认 `$MF_LIBS/json.jar` |
| `MF_LIBS` | `json.jar`、`onnxruntime-classes.jar`、`webkit-classes.jar` 所在目录，默认 `/root/workspace/pp/pikpak-handover/libs` |
| `MF_BUILD` | 默认 `/root/build`；需 `android-all.jar` 和 `bt/android-14/lib/d8.jar`。类型参考使用仓库 `refcls` |

**本机验证（2026-12-20）：** 9 项 JVM 断言通过，编译业务目录及 `line/` 共 77 个 Java 文件，D8 min-api 21 输出非空 `classes.dex`。仍有 AndroidX 注解缺失、弃用与未检查操作警告。JDK 21 执行 javac 成功，但搭配本机旧 D8 时在匿名类报内部 NPE；切 JDK 17 重新编译后通过。这个检查不是已签 APK 或真机验收。

### 10.2 当前发布链路

```text
仓库 poolsrc ──需显式核对/同步──→ 外部 /root/build/poolsrc
   javac + D8 → dexout/classes.dex ──────────────┐
外部壳、主 DEX、libtorrent DEX/SO、Manifest ───→ splice.py
   → app-final.apk → 资产与原生库 → APKEditor 解包
   → 迁包与补丁 → 重建 → 对齐 → 签名 → 拷贝 → 安装
```

- [scripts/build.sh](../scripts/build.sh) 立即切换到 `/root/build`，重建 `cls`、`dexout`，随后还调用外部 `pack.py` 和签名。它不是本仓库的纯编译命令。部分管道会吞掉编译错误，只看到末尾文本不足以判断成功。
- [scripts/splice.py](../scripts/splice.py) 使用外部 `app-merged.apk`，替换 `classes.dex` 为 `classes_new.dex`，`classes2.dex` 与原生库依赖临时目录，`classes3.dex` 才是本次 Java 产物。若壳没有第三 DEX，该脚本的追加分支只有 `pass`。Manifest 取自 `linked3.apk`，仓库没有完整独立 Android 工程。
- 根 [deploy.sh](../deploy.sh) 版本为 27.6/266，先拼包，不做 javac；将 `com.coretools.magnet` 改为 `org.magnetflow.app`，调整入口、路由和补丁，结尾**自动覆盖安装**。`scripts/deploy.sh` 仍是 27.5/265。不要把两个脚本当作同一个版本。仅做验证不要执行部署脚本。
- 部署还引用外部 `sockdl_patch.py`、`tbreg_patch.py`、`probeall_patch.py`、`lt_access_patch.py`。后者将部分静态字段读写改为线程感知访问器。匹配依赖具体字符串、类描述符和寄存器形态；修改方法名或字段后，应验证补丁命中数和最终类，而非只看脚本退出码。

### 10.3 本机发现的版本漂移

本次编辑前，Git 与 `/root/build/poolsrc` 不同目录，82 个对应文件没有共用 inode。按字节比对，`BtDownload` 的外部副本多了暂停/恢复循环，`PickTest` 有差异，`TaskStore` 有一条注释差异（实际条件都是 5 分钟）。外部 `probeall_patch.py` 与仓库的 `deploy_patch_probeall.py` 比对一致，和同名的仓库短脚本不同。**不要用整目录覆盖来同步。** 先保留差异，按功能合并，再以仓库为唯一编译源。

只读核过本地旧 `MagnetFlow-27.6.apk`：SHA-256 `c100aaf3772f449ea22864ee678a50cc638c9caf94d5d185444192d03d40c6ac`。三份 DEX 的 class_defs 数分别为 438、573、391。主 DEX 含 `MainActivity/DownloadService/MagnetRouter`，第三 DEX 含 `TaskRunner/NewUi/LiveTask/TaskStore/XunleiEngine`，未含本次 `TaskDeletion`。这只描述已检查的本地旧文件，不代表手机已装版本或远端 release。

**发布前闸门**：确认 Git 基线和未跟踪的新类 → 业务编译与测试 → 检查壳和所有外部输入版本 → 签名后核对包名、版本、证书、第三 DEX 的新类与调用点 → 测试数据升级与重启 → 最后才发布。旧脚本把这些步骤合在一起，建议先拆开。

<a id="refactor"></a>
## 11 · 分阶段重构：每步都要能单独退回

| 顺序 | 最小变更 | 完成标准 |
|---|---|---|
| P0 · 构建来源 | 统一 checkout 输入；分离 `check/build/package/install`；记录外部依赖摘要 | 干净构建能说明每个 DEX 来自哪里；检查命令永不装机；缺输入立即失败 |
| P0 · 历史与删除 | 已抽出 `TaskDeletion`。下一步为新行加永久 `recordId`，旧行只读兼容，所有历史写入统一原子替换 | 同毫秒、同名、同大小、部分失败、写入异常均有测试；完全重复旧行也能独立选中 |
| P0 · 完成与发布 | 用 `DownloadResult.outputs[]` 表示产物；一个 `Publisher` 独占发布和入库，记录原始相对路径 | 两个不同等长文件都保留；重复回调不重复入库；复制中断仍有可恢复源文件 |
| P1 · 每任务上下文 | 把 `TaskSpec(id,hash,selection,dir)` 做成不可变输入，`Run` 只放运行态；hash 与任务 ID 分离 | 两条相同 hash、不同勾选并行，取消 A 不影响 B；旧回调不会移除新任务 |
| P1 · 统一路由 | `EngineRegistry` 一处声明线路 ID、选择能力、探测和工厂；纯函数比较候选，测速结果先冻结再排序 | UI、构造器、候选表一致；全零速、晚到速度、空间不足都能离线重放 |
| P1 · 状态与恢复 | 所有入口统一处理成功、失败、取消和下一次尝试；按任务存快照，替换全局控制标志 | 并发任务重启后独立恢复，取消任务不复活，单次下载只产生一个终态 |
| P2 · UI 与服务 | 将列表、选择、HUD、设置从 `NewUi` 分离；增量刷新，移除 UI 强制收尾；合并巡检触发 | 页面重建不新增存活轮询，主线程不扫盘，多选跨定时周期保持稳定 |
| P2 · 日志与备份 | 按任务写结构化事件；脱敏、轮转；备份先写新再替换旧 | 能按任务串起各阶段，不输出个人链接或凭据；导出失败仍有旧备份 |

**推荐的目标状态机（设计，不是已实现的枚举）**

```text
PREVIEW → SELECTED → PROBING → DOWNLOADING ⇄ PAUSED
                          │          ├→ PUBLISHING → COMPLETED
                          │          └→ RETRYING → PROBING
                          └────────────→ FAILED / CANCELLED
历史操作独立：记录保留 → 请求删除 → 文件成功 → 移除记录
                              └→ 文件失败 → 保留记录及原因
```

最先写“描述现状的测试”，再改入口。建议回归集：两任务并行交换完成顺序；相同 hash 重入；预览超时后晚到成功；同名不同目录；整包空间不足但勾选很小；回调先后重复；只删除记录；发布中进程退出；备份写到一半中断。每次只迁移一段，保留旧数据读取能力，不让旧新发布器同时写同一产物。

<a id="sources"></a>
## 12 · 源码索引与历史路标

以下按职责列出当前两个业务编译目录的 77 个顶层源文件名，**列入清单不是说每个类都在主链调用**。动态注册和补丁类也要核对最终产物。后续新增类时，同步补上职责、入口和回归用例。

| 模块 | 类名（省略 `.java`） |
|---|---|
| 交互、选择与任务 | `NewUi`、`Settings`、`TaskRunner`、`LiveTask`、`ParallelPick`、`ParallelBt`、`ParallelCloud`、`SeedPickerActivity`、`SeedSelect` |
| 预览与元数据 | `MagnetPreview`、`TorrentCache`、`TorrentFile`、`TrackerBoost`、`Trackers` |
| 选路、评估、重试 | `RouteSelector2`、`RouteSelector`（旧）、`LineTrial`、`RouteStats`、`RouteViolation`、`RetryPlan`、`RetryWatch` |
| 传输与兼容 | `BtDownload`、`BtProbe`、`BtTune`、`NativeFix`、`WsParam`、`WsResume`、`HttpAbort` |
| Java 线路类（`line/`） | `BtEngineV2`、`PikpakEngineV2`、`TeraboxEngine`、`XunleiEngine` |
| 线路辅助 | `PikpakPick`、`CilizhaiV1`、`ClzAmon`、`SeedrV1`、`TorboxV1`、`TorboxPick` |
| 成品、记录与通知 | `PubMove`、`TaskStore`、`TaskDeletion`、`DirCleanup`、`DownloadWatcher`、`ProgressNotifier`、`Alert` |
| 后台与账号状态 | `PoolService`、`PoolAlarm`、`PoolAutoRefill`、`PoolMaint`、`TokenStore`、`HealthCheck`、`HealthReport`、`CilizhaiLoginActivity` |
| 服务适配与兼容组件 | `HeadlessFlow`、`JwtCheck`、`PkSign`、`SeedrRefill`、`TeraboxRelogin`、`TorboxHttpReg`、`PoolDump` |
| 远端清理 | `CloudPurge`、`CloudCleanup`、`CilizhaiPurge`、`SeedrPurge`、`TorboxPurge`、`TeraboxPurge` |
| 网络、维护和诊断 | `Net`、`NetBind`、`NetProxy`、`NetSelfCheck`、`Backup`、`Tools`、`SubmitLog` |
| 调试与实验 | `AutoTest`、`PickTest`、`RouteLab`、`SpeedLab` |

**smali 导航**：`ui/MainActivity` 是旧生命周期和新 UI 的交接点；`ui/DownloadService` 及 `$1/$2` 看服务、重试、进度和完成回调；`engine/MagnetRouter` 看分发，`engine/LineEngine` 看接口，`model/LineProbe` 看字段；`bt/BtSession` 看会话桥；`line/` 看 `BtEngine/WebseedEngine/P2spEngine/PikpakEngine/SeedrEngine/TorboxEngine/CilizhaiEngine`；`cred/` 为兼容账号层。保留旧类不代表它优先于 V2。

| Git 路标 | 应该查看的变化 |
|---|---|
| `492c173` → `d83c617` → `b34ff67` → `1b9eb47` | 仅删记录、改后台、保护秒级重绘、先移记录。最后两次修复各只解决一部分问题 |
| `9cf195d` → `40a6adb` → `5d39c5c` → `db7b4db` | 旧队列演变为独立 Run、线程感知访问、非 BT 并发下载 |
| `67856b1` → `2a726c2` | 修正选路结果被覆盖；新建统一由 TaskRunner 发起 |
| `c5ec925` → `830024e` | 磁力宅从序号改成优先名字，并修复单选第一项绕过选择分支 |

查历史时，先用 `git log --oneline -- <路径>` 缩小范围，再用 `git log -S '方法名' -- <路径>` 找调用链切换，最后 `git show <提交> -- <路径>` 看条件本身。提交标题、旧注释和按钮文案只是线索；以代码、最终产物和对照测试分别证明“写了什么、装了什么、运行了什么”。
