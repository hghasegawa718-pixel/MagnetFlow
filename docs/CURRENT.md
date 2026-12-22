# MagnetFlow · 当前开发与验收指南

工作区基线：`830024e` 之后的本地重构。这里记录源码行为，不是已发布版本说明。旧包中的实现、原始故障和提交历史见 [历史手册](ARCHITECTURE.md)。**本机 70 项离线断言、Java/D8、Smali 与未签名构建通过**；Android 真机行为尚未验收，详见[验证记录](#evidence)。

> **工作铁律：每次改代码，同步更新本手册**（根因、行为变化、版本号、验证记录）和 [ARCHITECTURE.md](../docs/ARCHITECTURE.md) 相关条目。只改代码不写手册 = 改动没完成。

## 1. 任务由谁负责

```text
NewUi / SeedPickerActivity → TaskSelection → TaskRunner.launch
    ├─ LiveTask.Run：UUID、所属目录、选择快照、暂停/取消、发布计数、HUD
    ├─ TaskJournal：恢复参数，非文件字节进度
    ├─ ParallelPick.buildRouter → RouteSelector2 → RouteRound.attempts
    │     ├─ ParallelBt.runBt → BtDownload.doRun → 会话停止和线程池回收
    │     └─ ParallelCloud.run → LineEngine.download → Attempt.complete
    └─ TaskStore → PubMove + TaskStorage → 历史、完成通知与列表刷新
```

- [TaskSelection](../poolsrc/com/coretools/magnet/TaskSelection.java) 固化序号、总数和 `尾名<Tab>字节数`，序号从 1 开始；数组对外复制。新任务不再借用前一次 UI 写入的 `cfg.sel_*`。种子页把 `pending_magnet/idx/total/names`（均带 `pending_` 前缀）一次提交，下载页接收。旧 `Settings` 访问器优先读取线程绑定的 Run，兼容未绑定的旧服务。
- [TaskRunner](../poolsrc/com/coretools/magnet/TaskRunner.java) 按 UUID 标识一次执行，以磁力身份和选择快照检查活跃重复；同 hash 不同选择可各自运行。临时目录为 `files/downloads/dl-<UUID>/<线路>/`，不跨引擎复用半成品。完成一条线路后先看取消、已发布和发布错误。已经发布部分文件时不自动换线重下，数量不足单独提示。
- **后台不冻结**：`TaskRunner.execute` 的整条链（选路探测 → 逐线路下载）全程持 partial WakeLock（`magnetflow:task`，最长 3 小时），并在收尾 finally 释放。没有它，熄屏/切后台后系统把进程丢进 freezer，探测线程整体冻结（pool-maint 曾实测卡 `do_freezer_trap`），表现就是"切到后台雷达转、但选路永远选不中、也不自动开下"。选路完成后的自动下载不需要任何 UI 确认，盯着雷达只是观感。
- [UiTaskControls](../poolsrc/com/coretools/magnet/UiTaskControls.java) 在操作前核对渲染时绑定的 Run；旧卡片不应取消新任务。主卡结束后 `featured()` 从其余任务补位。`HttpAbort` 只断开登记在目标 Run 下的连接；原生 SDK、未登记的连接或复用线程池不自动获得此保证。
- `LiveTask.anyActive()` 同时检查新任务表、旧服务和旧任务槽，供清理前判断。旧服务的静态进度不再镜像主卡；没有绑定 Run 的暂停、取消只修改旧服务状态。`ParallelPick.start` 转交统一调度器，不再另建一套以 hash 为键的任务表。兼容服务的取消、换线与进度判断直接维护在仓库 `DownloadService*.smali` 中，不再依赖解包工具生成的跳转标签。
- [TaskJournal](../poolsrc/com/coretools/magnet/TaskJournal.java) 按 `files/active-downloads/<UUID>.json` 保存版本、磁力、上次线路、选择、暂停和时间戳。服务工作线程每进程恢复一次，跳过过期（24 小时）、损坏、错名快照。先重做探测，仅当旧线路仍通过本轮检查时优先使用。旧 `nextline.txt/live.json` 经 `PoolService.resumeLegacy` 走兼容服务，避免在三个生命周期钩子中重复启动。
- **崩溃对账**：启动前 `TaskJournal.recover` 用历史 `taskId` 过滤已发布但尚未清理快照的任务，避免整包重下。仅发布部分文件则另记中断，让用户只选缺失项。只比较任务 ID，不会因为相同磁力、文件名或大小而吞掉另一任务。
- **恢复限制**：快照是异步写入；公开复制后、写入历史前仍有窗口。历史被移除或超出保留上限后不能凭空恢复发布证据。已保存的选择不能替代 `.wsstate`、BT 或 SDK 的断点数据。不能用“卡片恢复”证明“实际从断点续传”。

<a id="routes"></a>
## 2. 线路、预览和多文件

[PreviewGate](../poolsrc/com/coretools/magnet/PreviewGate.java) 按来源记录失败。第一个非空结果胜出；所有有效来源都失败或达到 50 秒期限时才发出一次失败。慢线程可能仍在运行，迟到的结果不得更改终态。

[RouteRound.Engine](../poolsrc/com/coretools/magnet/RouteRound.java) 列出九个引擎。构造失败、接口不匹配和 `name()` 不符通过 `ParallelPick` 日志报告，注册表长度不代表可用数。当前任务的测速作用域与候选顺序独立，先补收迟到速度再排序。未知、未命中或空间不足的候选不进入新任务的尝试列表；没有合格项时不强制捡回被过滤的 BT。本地暂存与公开副本按选中量预留两份，选中大小未知才参考整包。远端配额是另一项独立判断。

**试提交后必须实测再选**：`decide` 的顺序是 直连测速(runSpeedTest) → 试提交(trialAll) → 云线真测速（seedr/torbox 并行 `measureAfterTrial`，窗口 40s/join 50s）→ 异步云线（pikpak/terabox/cilizhai speedProbe 写 `sLastBps`）回收（50s）。测不到速度时 CMP 才回退试提交耗时；窗口延长后优先按实测 bps 选最优。**全零时的决断（28.7 → 29.3 → 29.6）**：本轮所有候选 bps==0 时——**优先选 BT（本地线，有进度、可换线）**，不选“试提交 OK 但没测到速度”的云线（试提交 OK 只=任务受理成功，seedr/torbox 转存慢，选了就卡“准备中”，用户实测）；没有 BT 候选才退回 verified 云线；连 verified 都没有 → picked=none。**试提交本身的取舍**：保留——它的“失败”结论可靠（xunlei 无字节/pikpak 30s 无缓存/磁力宅未激活/terabox 解析失败都是真淘汰），没有它会把死线选进候选；但“OK”不可靠（仅受理），不能当“能下”的证明，排序仍以实测 bps 为准。**测速窗口 28.9 从 90s/100s 缩回 40s/50s**：转存已完成的线几秒就能测到速度，冷种 40s 测不到等 90s 也一样，白拖选路时间（全零有闸兜底）。pikpak 试提交等 COMPLETE 固定 **30s**（曾放宽 60s，用户要求改回：冷种 60s 也转不完，白拖选路时间），超时标 temp“离线任务 30s 未完成”。实测过的任务/文件不删除，下载阶段复用同一个 task/file_id。

| 路径 | 现在需要重点检查的行为 |
|---|---|
| BT | 收到元数据后按实际清单映射优先级；部分选择失败不降级为整包。核对内核的 pause/resume 签名和真实写入量 |
| 迅雷 | 新路由有注册项；读取绑定 Run 的总数和文件名，按实际 torrent 清单重映射，退出时清理遗留 SDK 任务。仍依赖原生库和最终包接口 |
| TeraBox | 托管任务不再只取最大文件。按远端实际清单重算索引，再按返回列表核对文件名、大小和数量；逐个下载并汇总进度。重名冲突停止，不猜测 |
| PikPak | 托管任务按选择校验输出；不因另一个文件等长就当作命中。多文件未全部发布时不进入其后续清理分支 |
| 磁力宅、Seedr、Torbox | 保留各自适配；共享 `Settings` 访问器和发布校验。仍需分别核对云侧顺序和多层目录 |
| Webseed、P2SP | 整包源；部分选择不应当作支持精确选择的来源 |

[SelectedOutputs](../poolsrc/com/coretools/magnet/SelectedOutputs.java) 负责按名字和已知大小做一对一映射；缺项、含糊或重复时不要退回序号。同尾名同大小的不同子目录仍需升级到完整相对路径及服务端文件 ID。`LineTrial` 的新速度表依赖线程继承，旧线程池和其他全局服务状态仍需单独核对。雷达优先读取绑定 Run 的 `hud`；共享 `routehud.json` 只用于兼容和诊断。

<a id="delete"></a>
## 3. 文件发布、删除和历史

1. [TaskStorage](../poolsrc/com/coretools/magnet/TaskStorage.java) 统一 `tasks.jsonl` 的互斥读改写。写入使用锁文件、同目录临时文件、同步和替换。历史最多保留 100 条普通记录，运行中占位单独筛选。通过 URI 和记录 ID 去重，不以大小相同为依据。
2. [TaskStore](../poolsrc/com/coretools/magnet/TaskStore.java) 单文件路径不再猜目录里的最大文件。`addFile` 按源路径加锁；`PubMove.copyOnly` 完成公开复制后先写历史，成功才清源。MediaStore 更新失败清理本次 pending 项；旧系统独占创建编号文件。`moveAll/moveOne` 仍保留旧调用的搬移语义，不能假设全部入口已有跨文件事务。
3. 新历史有 `recordId`，托管任务另有 `taskId`，两者不可混用。旧记录按复合键兼容。长按整行进入多选；自动刷新避开按压和多选。仅删记录不访问存储；连文件删时只处理可信的下载根目录或 MediaStore 单项 URI，失败保留行。不会按名字猜删、清空父目录或删除云端副本。
4. [DownloadWatcher](../poolsrc/com/coretools/magnet/DownloadWatcher.java) 只在成功写入历史后通知，不把短暂停写当成完成。`sweep` 不再搬运看起来稳定的临时文件；缺少完成回调时应修复引擎，不再靠 UI 强制收尾。`UiCompletedFiles` 识别编号文件并要求名字、大小对应，每个文件只能匹配一次。
5. 删除失败看 `TaskStore` 的 `deleteSelected files=… rows=… failed=…`；若权限不足或 URI 失效，应先核对文件管理器和原媒体项，再决定是否仅删记录。此版没有新增系统授权弹窗。旧包已经删掉的历史不会自动恢复。
6. 旧历史中若多行指向完全相同的 URI，只选其中一行时会保护未选引用，可单独使用「仅删记录」。勾选所有相关行、大小一致且键可区分时，仅发一次文件删除请求，成功后再移除对应多行；拒绝访问时不重复请求。不同 URI 即使看起来同名，也不合并猜测。

## 4. 服务与维护

`PoolService` 统一服务循环、闹钟 tick 和关闭处理，调试入口仅在 debuggable 时启动；`PoolMaint` 以原子门闩互斥，服务的 `last_cycle_ms` 在工作线程收尾时写入，不代表各条线路都成功。`HealthReport.summary` 按每条线路最近 N 条汇总。

`Maintenance` 负责提交日志事件白名单、轮转、备份写新和临时文件保护。清理覆盖内外专属目录与预览缓存，活跃或可恢复时跳过，只处理超过一天的临时后缀并排除带续传状态的文件。备份导出不再先删旧版。旧备份仍含敏感信息，诊断报告不应附带它们；其他日志未经全面审计，不要上传整份运行目录。

### 4.1 号池的存储与判定链（2026-12-20 补）

**一个线路的"有没有号"不是一处说了算**，账号页、体检和下载链各自读不同的文件，改号池逻辑前先把这条链读一遍：

| 环节 | 读什么 | 写什么 |
|---|---|---|
| 登录页 `CilizhaiLoginActivity.saveAndVerify` | `accounts/cilizhai_accounts.jsonl`（按 token 去重、新号放行首） | 同时写 `accounts/cilizhai_token.txt`（最新 token 全文，覆盖） |
| 体检 `PoolMaint.load` | 先 `accounts/<line>_accounts.jsonl`，非空直接用；空才退回 `cred/CredentialLoader.loadPool` | `saveTokens` → `TokenStore.save` 更新池文件 |
| 下载/探测链 `MagnetRouter.engineOf` → `CilizhaiEngine.token()` | `CredentialLoader.loadPool("cilizhai")` → **只读 `accounts/cilizhai_token.txt` 全文** | 不写 |

历史坑（已修）：
- 登录页只写 jsonl、不写 txt → 账号页/体检显示有号，**下载链读 txt 拿旧 token → "无 token 不给下"**。现在保存时双写。
- jsonl 的 cilizhai 行只有 `token/line/saved_at`，没有 `email`；`loadFile` 过去要求 email 才会收行 → 新 token 整行被丢。现在 cilizhai 行有 token 即收。
- cilizhai 的拉黑键是 **token 全文**（`denylist_cilizhai.jsonl`），不是 email。
- pikpak：`TokenStore.save` 对池里没有的行只追加 `email/access_token/refresh_token`，**丢 password** → 下一轮池文件非空、不回退 cred 层，无密码的号 refresh 失败被 prune → 池空 → 回退 cred 层 revive（有密码）→ 又写无密码行，**每两轮大起大落一次**。现在保存时带 password。
- `checkPikpak` 判死前有保护：refreshOK 但 captcha 不可用/429/5xx 记 unknown 不判死；`refresh_token` 是一次性的，refresh 成功后必须立即持久化，否则下一轮用旧 rt 报 400 把能救的号判死。

### 4.2 补号风控与执行要点

- 触发补号的三个正式入口：账号页「立即体检 + 补号」按钮、`PoolService` 的 `ACTION_TICK` 广播（30 秒去重，组件名 `org.magnetflow.app/.PoolService`）、`PoolAutoRefill` 看护。都汇到 `PoolMaint.runAll(ctx, true)`；`RUNNING` 原子门闩拒绝并发轮。
- 真正是否补号还看 `Settings.autoRefill`；目标数 `pikpak=Settings.pikpakTarget`（默认 8，风控严调小）、terabox=4、seedr=4、torbox=12、cilizhai=1；每轮每条线最多补 3 个。
- 补号前有三道闸：`netDown`、`sRegionBlocked`、`unreachable()` 目标域探测，任一命中即 SKIP（VPN 规则模式没覆盖域名时，探测能拦住白跑注册）。
- pikpak 补号走 `HeadlessFlow`（离屏 WebView + CDP + 天御验证码）；torbox 走 `TorboxHttpReg` 纯 HTTP；seedr 走 `SeedrRefill`（失败退避 30 分钟）；terabox 注册 code=24 是"今日该 IP 已注册"，压到明天 01:00 再试。
- **天御 409（`error_code=10` too frequent）双维度限流，device 只是其中一维**：实测同一出口 IP 下，App 固定注册设备持续 409，换随机 device 打同一 captcha/init 立即 200（device 维）；但当天累计打 8-9 次后，**新 device 也 409**（IP 维，报告 `HANDOVER.md` 4.5 同结论：21 分钟不够，要等几小时）。风控中不要反复点补号——每打一次都在延长窗口；单换设备号救不了 IP 维度的限流。注册设备号在 `SharedPreferences` 键 `xl-acc-device-id`（体检签名另用 `cfg.pk_device_id`，两者不要混）；device 必须与 captcha_sign 配套（`_re_tools/gen_sign.py`，sign 短时有效需 1 分钟内用）。
- 验收补号看三处证据对齐：`poolmaint.log`（每轮覆盖写，最后一轮）、`poolstatus.json`（`usable|target|before|dead`，网络不通的线路保留上轮值）、`health.jsonl`（每线路每轮一条）。界面数字可能是旧渲染，以这三处为准。
- **选路侧的号池判定**：`RouteSelector2.poolOk` 读 `poolstatus.json` 的 usable 字段（0 才 drop“无号可用”）；雷达节点 probe 读 `CredentialLoader.loadPool`（pikpak 即池文件，不做过期过滤）。试提交（`LineTrial.pikpak`）逐个号用 Bearer 打 `drive/v1/files`，`unauthenticated` 归 auth——现在 auth 时先 `PoolMaint.pkRefresh` 换新 token 写回池并重试一次（rt 一次性，必须立即写回），不再把“token 旧”误报成账号失效/无号可用。
- **poolstatus 滞后兜底（28.3）**：体检轮写 `poolstatus.json` 有延时，选路读旧值会把有号的线一票“无号可用”。现在 `poolOk==0` 时再数池文件行数（`accountRows`，cilizhai 看 txt），有号就放行交给试提交实测，note 标注“池状态旧，按试提交判定”。同理，体检轮的 `STATUS`/`HealthReport` 现在在补号**之后**写（之前补号成功的号不计入 usable，界面永远显示 0）。
- **HUD 旧快照（28.4）**：雷达读共享的 `routehud.json`。新任务启动（`TaskRunner.launch`）先调 `RouteSelector2.resetHud` 写“9 线 probing”初始快照再弹雷达，否则新任务头几秒会显示上一条任务的判死结果（用户以为刚提交就被判“30s 未完成”）。
- **探测过程实时显示（29.0，29.2 改进）**：顶部日志框原来读旧 Activity 的反射字段 `tvLog`，27.7 重构后没人写 → 一直空白。现在 `RouteSelector2.writeHud` 把过程步骤写进 `routehud.json` 的 `probe_log`（“开始探测 9 条线路 → N 线探测完成，保留 M 条候选 → 过滤无效候选 → 云盘试提交完成 → 实测测速中 → 选路完成：X → 逐线结论：判死/保留+原因”），`RouteHudView.applyHud` 读取并显示在顶部日志框；状态框（probeBox）的 phase/sub 也按 stage 更新（探测中/试提交/测速/选路完成），不再只有“探测中”一句。**29.2 修文字重叠**：雷达节点只画短原因（`shortWhy` ≤8 字），完整原因进顶部日志框；遮罩/日志框/状态框背景加深（0xF2/0xEE）不再透出底下的页面文字。另修 `writeHud("probe")` 没传 live 导致日志误写“保留 0 条候选”。
- **云线转存要透传状态（28.5）**：torbox 试提交秒建任务，但云端转存冷种要几分钟到几十分钟（`TorboxV1.waitCached` 轮询 metaDL→checking→downloading→cached）；此前 UI 一直“准备中”无进度，看着像卡死。现在轮询每轮把 `LiveTask.s_stage("torbox 云端转存中 · <state>")` 透传到任务卡。stalled/checking 连续超时会明确失败交 RetryPlan，不无限等。
- **pikpak 直链过期自动刷新（29.1）**：pikpak 直链（medias.link.url）有效期只有几分钟，下载大文件到一半链接失效 → 旧逻辑死磕旧 url/直接失败，字节停在 72% 不动像卡死。现在 `PikpakPick.refreshUrl(ctx, fileId)` 按 file_id 重新调 `GET /drive/v1/files/{id}?usage=FETCH` 拿新直链；`PikpakEngineV2.fetch` 在 HTTP 错误（非 200/206/416）和读超时/断连时先刷新 url 再重试（带 Range 续传，不重写已写字节）。
- **迅雷试提交窗口 30s（29.10）**：`LineTrial.xunlei` 的等待循环从 12×1.2s≈14s 改成 25×1.2s=30s（冷种 14s 内常常只有元数据、还没出内容字节，窗口太短会把能下的线误判成无速度）；文案同步“迅雷 30s 只拿到元数据…/xunlei 30s 未见元数据”。
- **真机后台屏第 11–20 轮（每轮取消后都查 active/本地/五线）**：11 The General 1926→torbox 1,355,405（pikpak 残留→29.32 fileId 清理）；12 Nosferatu 1922→torbox 1,129,042（全清）；13 Metropolis 1927→torbox 1,042,262，torbox 429 换 seedr，取消后 seedr 残留（→29.33 dn 兜底）；14 Plan 9 1959 全零→bt，pikpak 残留（→29.34 归一化名匹配，本地 131MB 半成品）；15 Carnival of Souls 1962 全零→bt（云端全清，本地 52MB）；16 Charade 1963 全零→bt（全清，本地 49MB）；17 Detour 1945 全零→bt（全清，本地 42MB）；18 Caligari 1920→seedr 563,453，取消后 seedr+terabox 残留（seedr 截断名 → 29.35 前缀匹配，本地 37MB，terabox 复核时已不存在）；19 BBB 720p 全零→bt（全清）；20 Sintel HDRip 全零→bt（全清）。取消不删本地半成品（BT 会留），每轮手动删。
- **新磁力实测又发现：PikPak 重名自动加 "(1)"（29.48）**：新磁力 Safety Last 1923（ED89EE…，picked=pikpak 1,374,290，后换 bt 下到 430MB 取消）→ 取消 2.5 分钟后 round_check：seedr/torbox/terabox/cilizhai 0，pikpak 1 个号（okuniewskisanderman237）残留 `Safety.Last.1923.1080p.BluRay.H264(1).AAC-RARBG…`。根因：PikPak 重名文件自动加 "(1)"，与 dn（…H264.AAC）和选名（…H264.AAC-RARBG.mp4）字面/归一化都匹配不上。29.48：CloudPurge.alnum 与 PikpakPick.normAlnum 前先去掉 `(数字)` 后缀。
- **29.47 真机验证通过**：His Girl Friday（picked=pikpak 575,139）→ 取消 → 日志 `CloudPurge: purge 开始 line=pikpak name=His+Girl+Friday+(Comedy+1940)+Cary+Grant+720p+HD`（TaskRunner 收尾触发了）+ `pikpak 已删 5 个`（两轮）；2 分钟后 round_check：seedr/torbox/terabox/cilizhai/pikpak **全 0 命中**（pikpak 35 号，4 失效）。这条磁力此前反复残留 pikpak（sherfydyas196+5g64po90 等号），现在清干净了。
- **最大根因：托管任务收尾不调 CloudPurge（29.47）**：29.46 验证（His Girl Friday，picked=pikpak 698,769，取消）后 seedr 0 但 pikpak 1 个号（sherfydyas196+5g64po90）残留；日志里**没有** `finish 触发云端清理`，也没有任何 `line=pikpak` 的 purge → 查 `LiveTask.finish()`：`Run R = CUR.get(); if (R != null) { ... RUNS.remove(R.key,R); return; }` —— 托管任务走这个分支直接 return，而 CloudPurge 那段在后面的旧静态字段分支里，所以 picked 线在成功/取消/全失败后从不触发清理（只有 RouteSelector2 的“非 picked 云线”和 TaskRunner 失败换线前的清理在跑）。29.47：TaskRunner 用 try/finally 包住逐线循环，收尾时对当前云线按磁力 dn 调 `CloudPurge.purgeAsync`（取消 return 也会进 finally）。
- **残留仍偶发：清理只清第一个命中账号（29.46）**：29.45 后 His Girl Friday 第一次仍见 seedr 残留、下一轮才消失。查代码：`SeedrPurge.purgeByName` 遍历账号时 `if (n>0) return n;` → 第一个有命中的 seedr 号删完就退出，试提交换号建在其它号的同名文件夹没清（TeraboxPurge/TorboxPurge 同样早退）。改成遍历全部账号累计；同时 CloudPurge 重试窗口从 3 次（0/20/65s）拉到 6 次（0/15/30/60/120/180s ≈ 6.5 分钟），因为 seedr 云条目可能延迟出现。
- **云端清理真机验证通过（29.45 之后）**：① Sherlock Jr（picked=cilizhai 549,949→取消，90s 后查）：seedr/torbox/terabox/cilizhai/pikpak **全 0 命中**（pikpak 34 号，5 失效）。② His Girl Friday（picked=seedr 1,003,022→取消）：先看到 seedr 残留、下一轮 picked=bt 后 decide 清理再查 → 五线 **全 0**（pikpak 35 号 6 失效 0 命中）。③ Plan 9（dn 带 +，picked=pikpak 1,141,159→取消，90s 后）：五线 **全 0**（pikpak 35 号 4 失效 0 命中）。注：29.45 的 seedr list_contents query 修复后仍见过一次 seedr 残留，下一次非 picked 的清理才删掉，说明 seedr 删除可能也是异步/延迟生效，需注意；这三条最终复查均为干净。
- **seedr 清理 list_contents 参数拼错（29.45）**：29.44 真机验证：Sherlock Jr 取消后五线 0 残留（pikpak 34 号 0 命中）✓；再跑 His Girl Friday（picked=seedr 677,024 后取消）复查：pikpak 0 命中但 **seedr 仍留 `His Girl Friday (Comedy 1940) Cary Grant…`**。日志 `seedr 云端 folders=0 files=0` 即使账号里有文件夹 → SeedrPurge.purgeByName 的 list_contents 把 func/content/access_token 全塞 multipart body；手工清成功用的是 query 带 access_token+func、body 带 content_type=folder&content_id=0。29.45 改成同样的写法。
- **pikpak 清理传错 id（29.44）**：29.43 真机验证（Sherlock Jr，picked=cilizhai 972,717 后取消）：日志 `pikpak 已删 4 个 ok=true`（batchTrash），90s 后复查 4 个号（milesnorwood9179+iz0u8、starowitzsi209+idn6zkz、hustedtnorthington0476、braitmanbradsher76+0wz）仍有 Sherlock → 因为 purgeByName 对命中的**文件**传的是 `parent_id`（= My Pack 系统目录，删不动），而不是自身 id；且文件夹命中被跳过。29.44：命中文件/文件夹都用自身 `id` 放进 ids（与之前手动清残留成功的做法一致，之前 python 就是直接 trash 条目 id）。
- **pikpak 删除接口不生效（29.43）**：29.42 真机验证（同一 Sherlock Jr 磁力，picked=cilizhai 1,456,770? 456,770 后取消）：日志 `pikpak 已删 3 个 ok=true`，但 90s/几分钟后复查 3 个号（milesnorwood9179+iz0u8、starowitzsi209+idn6zkz、hustedtnorthington0476）仍有 Sherlock 文件夹 → `files:batchDelete` 返回成功但文件没删。改 `files:batchTrash`（之前手测清残留就是用 batchTrash 才从 trashed=false 列表消失），PikpakPick.purgeByName 与 LineTrial.pikpak trial 清理两处都改。
- **pikpak 残留第 2 个根因：云端名≠dn（29.42）**：第 29 轮 Sherlock Jr 取消后 80s 检查：seedr/torbox/terabox/cilizhai 全 0，pikpak 仍 2 个号残留 → 云端名 "Sherlock Jr 1924 MoC Bluray BDrip 1080p..." vs dn "Sherlock.Jr.1924.REMASTERED.1080p.BluRay..."，字面 contains 与 normAlnum 都不匹配（REMASTERED、MoC Bluray BDrip 等词不同）→ 按名删 0。29.42：CloudPurge 在 dn 兜底仍失败时，改用 TaskSelection.names（预览选中的真实文件名）逐个 purge；清理线程 ThreadLocal 取不到 Run → LiveTask 增加静态 sSelNames（Run 构造时存），purgeAsync 调用线程先快照 selNames/dn。
- **云端清理残留根因 + 修复（29.41）**：10 轮实测里 seedr/pikpak/terabox 反复残留，定位到两条根因：① 磁力 dn 里空格写成 `+`（"Plan+9+from+Outer+Space+1959"），而云端名是空格（"Plan 9 from Outer Space 1959"）；`SeedrPurge.norm` 只 lowercase+trim，`TeraboxPurge`/`TorboxPurge` 也是字面 contains → 按名删 0。修：CloudPurge 加 `alnum()`（只留小写字母数字），三条线的删除匹配都先按 alnum 双向 contains 再判。② 试提交是异步的，decide 结尾的清理可能跑在云端条目创建前；另外 picked 云线（seedr/pikpak）失败换 bt 后，decide 那轮清理只清“非 picked”的线 → 原线残留。修：CloudPurge.purgeAsync 改成最多 3 次（0s / +20s / +65s）直到成功；TaskRunner 在云线失败换线前按磁力 dn 清该线。
- **取消时 App 崩溃（29.40）**：第 22 轮（Nosferatu tinted 1922，picked=cilizhai 1,534,732 > pikpak 1,000,300）cilizhai 下载到 11MB/1.51GB @1.0MB/s，点取消后进程直接退出：`AndroidRuntime LiveTask$Cancelled at ParallelCloud$Attempt.onProgress(ParallelCloud.java:70) at CilizhaiV1$5.run`——onProgress 在引擎线程里 `throw new LiveTask.Cancelled()` 没人 catch。29.40：onProgress 里暂停中断/取消只 `return` 不抛；引擎自身 LiveTask.cancelled() 检查照常停。该轮检查：崩溃导致清理没跑，cilizhai + pikpak 云端各留 Nosferatu（cilizhai 已手删 SUCCESS，pikpak 复核根目录无条目、待再查）。
- **第 21 轮（The General 1926 WAF，复测中）暴露的 4 个问题（29.36–29.39）**：① picked=cilizhai 900,841 后 20 秒 0 字节换线 pikpak —— 根因 CilizhaiV1 把 ParallelCloud 传的目录（downloads/<id>/cilizhai）当文件写 → `FileNotFoundException EISDIR`；29.36 在 run() 开头把目录 target 转成 `dirtarget/dn` 文件。修后同磁力复测：cilizhai 写到 21.4MB / 1.37GB @1.3MB/s，不再 EISDIR。② 换线 pikpak 后标题只剩 “pikpak”、无法下载：pikpak 引擎把目录 target 直接给 SocketDownloader → onStart name=目录名；29.37 ParallelCloud 对 pikpak 把 target 改为目录/dn 文件；PikpakPick 等待云端解析的 3s sleep 拆成 10×300ms 并每步 cancelled() 检查（取消耗时久）。③ seedr/torbox/cilizhai 的 onStart 传的是线路名（"seedr"/"torbox"/"cilizhai"）→ 卡片标题显示线路名；改成真实目录/文件名。④ 多文件选择（预览 8 个文件）时 cilizhai 只出单个 mkv、任务卡片只显示一个文件名：29.38 RouteSelector2 多选（Settings.selectedFiles().length>1）时丢弃 cilizhai；29.38 NewUi 主任务卡片多文件时标题 “N 个文件” 并把 selection.names 每个文件（名+大小）全部列出。
- **PikPak 清理名字归一化匹配（29.34）**：第 14 轮（Plan 9 from Outer Space 1959，全零 → bt；BT 下到 118MB 取消）检查：pikpak 号 savellisengstock169+pp… 残留 `Plan 9 from Outer Space (1959) (1080p BluRay x265…)`（无 fileId 时按名清，名带括号年份/编码 → contains 不中）。29.34：`PikpakPick.purgeByName` 比较时加一层归一化（只留小写字母数字后 contains）。同时该轮本地取消留 131MB BT 半成品（取消不删本地，手动删）。
- **换线后取消未清云端修复（29.33）**：第 13 轮（Metropolis 1927，picked=torbox 1,042,262 > seedr 640,559 > cilizhai 102,527）torbox 下载阶段全 COOLDOWN_LIMIT 429 → 换 seedr 加种 → 准备中取消 → seedr 号 wilcoxson… 残留 Metropolis 文件夹（检查发现后手动删）。根因：`CloudPurge.purgeAsync` 用 LiveTask.name 清理，准备中 name 是“抓取元数据中/2 个文件”不是种子名 → 按名删 0。29.33：purge 返回 false 时用磁力 `dn=`（URL 解码）兜底再 `purge` 一次。
- **第 11 轮检查发现 PikPak 残留 + fileId 清理（29.32）**：第 11 轮（The General 1926，picked=torbox 1,355,405；pikpak 931,449；cilizhai 499,405）取消后五线检查：seedr/torbox/terabox/cilizhai 无残留，但 pikpak 号 braitmanbradsher76+gdzlubayhv 里还有 The General 1926 文件夹+mp4+jpg。原因：29.29 的清理只删 task（delete_files=true），实测文件仍在 My Pack；按名 purgeByName 又因 dn≠云端名删不到。29.32：speedProbePikpak 记住 fileId（sPkFileId），cleanupPikpakTrial 删 task 后再 `POST drive/v1/files:batchDelete {ids:[fileId]}`（captcha action POST:/drive/v1/files:batchDelete）。手动 batchTrash 清掉该号残留。
- **10 轮后逐线复查 + dropped 云线清理修复（29.31）**：10 轮取消后复查云盘：pikpak 6/16 号有 Sintel / Tears of Steel / Agent 327 / Elephants Dream 残留（文件夹+文件，trashed=false 过滤）；seedr 1 号有「Agent 327 Compleet CBR」8,885B（随后 19:11 seedr purgeAll n=1 清掉）；torbox 55 号 mylist 全空、terabox list 空、cilizhai files=[]；本地私有 downloads 留 R1 28.5MB / R5 42.7MB 两个取消半成品（取消不删本地，已手动删掉）。根因：29.28 的清理循环只遍历 live（kept），被 dropped 的线（pikpak 试提交 30s 未完成等）没清。29.31 改成遍历 all（含 dropped）对非 picked 云线都 CloudPurge.purgeAsync(ctx,line,dn)。手动把 6 个号残留文件/文件夹 batchTrash 清理，复查 15 个可查号 hits=0。
- **真机后台屏 10 轮选路实测（goal，29.29/29.30）**：从 apibay 取公开电影磁力逐轮提交→预览→立即下载→看 routehud/routeselect2 记录→取消。结果（picked 均=本轮最高实测 bps，或全零落 bt）：1 Sina 1080p→pikpak 473,606B/s（seedr 426,542、torbox 115,493）；2 Sintel 720p 全零→bt；3 Tears 720p 全零→bt；4 Tears 1080p→cilizhai 1,396,204（torbox 996,939、pikpak 792,259），下载阶段 E_INVALID_PATH 换 torbox→BAD_TOKEN；5 Tears 1080p WEBRip→torbox 279,130；6 Elephants Dream→torbox 279,386；7 BBB 1080p→torbox 1,026,487；8 Agent 327→pikpak 816,405；9 Agent 327 Compleet 全零→bt；10 Tears BRRip 全零→bt。耗时 94–177s。29.30 修完后第 5 轮 torbox 下载成功（token#2 可用，poll cached 209.4MB）。
- **10 轮实测发现并修的 3 个 bug（29.30）**：① `SeedrPurge.send` 调用方传相对路径 `/oauth_test/token.php` → `new URL` 抛 MalformedURLException，回退 IP 直连也是 no protocol → 选路后清 seedr 试提交全失败；send() 开头补全 `https://www.seedr.cc`。② cilizhai 试提交测速后 `finally` 里 purgeFid 删了文件，但 `rememberProbe` 记的直链还在 → 下载阶段 `takeProbed` 复用死链 → 失败换线（第 4 轮 picked=cilizhai 后 3.5s 换 torbox）；加 `CilizhaiV1.clearProbe(btih)`，purgeFid 后同步清 probeUrl。③ `TorboxV1.allTokens(engine)` 只用 engine.credPool（任务开始时的旧快照），试提交 BAD_TOKEN 后 refresh 写回 accounts 文件的新 token 用不上 → 下载 55 个号全 401；allTokens 先读 `accounts/torbox_accounts.jsonl` 最新 access_token 再并池子。
- **PikPak 残留复核更正（goal round 2）**：`GET /drive/v1/files` 不带 `filters={"trashed":{"eq":false}}` 会把已进回收站的条目也列出来 → 之前误以为 `batchDelete` 没删掉（文件还在列表里）。用 `trashed eq false` 复查：sherfydyas196/lingsebers24 两个号的 `Hell Yes…mpg` 已不在（`GET /drive/v1/tasks/{id}` 显示 deletefile/trash 任务 `PHASE_TYPE_COMPLETE`），`My Pack` 里只剩别的东西；13 个可查号（另有 1 个 revoked）递归文件与离线任务均无 Hell 残留。逐线终态：seedr 5号 space_used=0、torbox 55号 mylist 空、terabox list 空、cilizhai get_files_h5 files=[]、pikpak 13号无残留。
- **PikPak 试提交按 task id 清理 + 残留实查（29.29）**：`LineTrial.speedProbePikpak` 记录 `sTok/sTid("pikpak")` + `sPkDev/sPkCid/sPkPc`；`RouteSelector2.decide` 在 picked!=pikpak 时调 `LineTrial.cleanupPikpakTrial(ctx)` → `DELETE /drive/v1/tasks?task_ids=..&delete_files=true`（captcha action `DELETE:/drive/v1/tasks`，PC 用 pkCaptchaPc / 普通用 PkSign.tokenFor）。**PikPak 云端实查（用 PkSign 同款 chained-MD5 签名申请 X-Captcha-Token，Python 复刻）**：17 个号里 14 个 token 未过期可查、3 个过期、1 个 revoked；发现 2 个号（sherfydyas196+cek7w8tawb@outlook.com、lingsebers24+a1ciwkxxz1@outlook.com）云端仍有 `Hell Yes!!!!!!!! 17Yr…mpg`（40,979,092 B，在 My Pack 里）。手动 DELETE 了 3 个“Hell Yes”离线 task（delete_files=true，返回 200 {}）：**任务消失了但文件还在 My Pack**；再对文件 id 调 `files:batchDelete`（返回 task_id）15s 后文件仍在；删 My Pack 被拒 `file_operate_system_folder`（系统文件夹）。→ 结论：29.29 仅删 task 不够，PikPak 文件残留未解，需要按 file id 的异步删除任务轮询/其它接口。
- **选路后清掉未选中云线试提交任务（29.28）**：`RouteSelector2.decide` 定完 picked 后，对 `live` 里不是 picked 的云线（pikpak/terabox/torbox/seedr/cilizhai）且这轮试提交过（trialMs>=0 或 verified）的，用 `dnOfMagnet(magnet)`（URL 解码后的 dn）调 `CloudPurge.purgeAsync(ctx, line, dn)` 清理（pikpak 试测会 keep task/file 不删，是最大残留源）。另修 `CloudPurge.DONE`：原来永久记住 line|name，同名文件第二次任务会“跳过重复清理”；改成 purge 完成 finally 里 remove，只挡同一任务 finish 的并发重复调用。
- **磁力宅也自动删云端刚下的文件（29.27）**：用户明确“磁力宅肯定要删”。去掉两处“cilizhai 不自动删”的跳过：① `LiveTask.finish` 不再 `if (!"cilizhai".equals(ln))`，下载完成/取消都会 `CloudPurge.purgeAsync`（CloudPurge 的 cilizhai 分支 → `CilizhaiPurge.purgeByName`）；② `CloudCleanup.run` 末尾补调 `cilizhai(ctx)`（按 MIN_AGE 清旧残留，写 cleanup.json 的 cilizhai_removed/blocked）。同时 `CilizhaiPurge` 名字匹配同 Seedr 一样解码 URL 编码、小写归一、双向 contains + 去扩展名，并保留 btih（infohash）兜底。
- **Seedr 云盘自动删除失败根因+修复（29.26）**：用户那一轮 seedr 下载**已完成**（公共文件被用户手动删了），但云端文件夹还在（space_used=40,979,092，folder 1442143932）。实查：CloudPurge 的删除接口有效（同款 token.php→resource.php func=delete multipart delete_arr 手动删 `{"success":true}`、复查 space_used=0）；失败原因是**名字匹配**：完成时 LiveTask.name 是 URL 编码（`Hell%20Yes%21…%29.mpg`，29.23 及之前），云端文件夹名是截断+空格（`Hell Yes!!!!!!!! 17Yr Boyfriend Getting 16 Yr Girl`）→ SeedrPurge 的 `nm.contains(name)`/`name.contains(stripExt(nm))` 都不成立 → 删 0。29.26：`SeedrPurge.purgeByName` 对入参和云端名都做 URL 解码（`+`→`%2B` 防误转空格）、小写归一、双向 contains + 去扩展名后再比。注：之前 29.25 回复里“下载到 24% 被杀所以没触发 finish”是错的，以本条为准。
- **雷达动态测速状态（29.25）**：`RouteHudView.applyHud` 在 stage=speed 时，未出 bps 的线路（state=trial/alive/speed）节点小字显示“测速中”（不再提前写“无实测·试提交”）；stage=trial 显示“试提交中”；probe/drop 显示“探测中”。`onDraw` 给这三种进行中文案按 400ms 轮转追加 0–3 个点（雷达每帧 invalidate，动画自动走）。测完才落“无实测·试提交xxxms”。
- **Seedr 任务名显示直链 URL 修复（29.24）**：`WsResume.download()` 在 `onStart` 里传的是整条 url（两个分支：多段/单段）→ `ParallelCloud.onStart` 直接 `run.name = name` → 卡片标题变成 `https://nw35.seedr.cc/ff_get/...`。29.24：`WsResume` 改传 `decName(file.getName())`，`SeedrV1` 的 `fetch_file` name 也 URL 解码（`%20`→空格）。注：本轮选路实况：试提交 seedr 504ms / pikpak 3342 / cilizhai 492 / terabox 1041 / torbox 4745（耗时≠速度）；最终 bps：seedr 1.3MB/s、pikpak 0.9MB/s、cilizhai 0.3MB/s（后两者是截图后才回），terabox/torbox 只有试提交 OK；picked=seedr 合理；总耗时 131s。
- **Terabox 注册：清全部 WebView cookie + 纠正 code=24 误判（29.23）**：读《TeraBox邮箱注册闭环实测_最终结论》（zip 内）：邮箱注册通（mail.tm 同出口同天多账号成功），成功流程每次用**全新 Chromium context（空 cookie）**+页面内 fetch（pcftoken+jsToken+Origin/Referer）。App TeraboxRegistrar 原来只 `clearCookie(terabox.com, ndus)`，百度设备 cookie（BAIDUID/BIDUPSID 等）仍在 → sendcode 返回 `code=24 today register suc before`，被误当“每 IP 每天 1 个号”压到明天。29.23：register() 在 loadUrl 前加 `CookieManager.getInstance().removeAllCookies(null)`（.locals 25→27，v25/v26 scratch）；PoolMaint 的 code 24 分支去掉“压明天 01:00”，改成 15 分钟冷却后再试（清 cookie 新上下文）。注：报告也标注“连续多号限频阈值未测”。
- **并行 BT 任务卡补类型图标（29.22）**：`NewUi.buildDownload` 的“并行 BT 任务卡片（第二条及以后的磁力）”只加了文件名一行，没有 ImageView → 第二条起（如 `.zip`）卡片左侧空白无图标；第一条主卡/完成卡有图标。29.22 给并行卡补上与主卡一致的 `assetBitmap(iconAsset(pn))`（zip/rar/7z → format_compress），38dp 图标 + 标题左 10dp。
- **下载中视频镜像走 Video 集合（29.21）**：29.20 插在 `MediaStore.Downloads` 集合（`media_type=NONE`，相册/视频 App 里看不到，用户称“打不开”）。29.21 对视频后缀（mp4/mkv/wmv/avi/flv/mov/ts/m4v/3gp/webm）改插 `MediaStore.Video.Media.EXTERNAL_CONTENT_URI`（失败退回 Downloads），`RELATIVE_PATH` 仍是 Download/CoreTools，显示名 `[下载中] 文件名`。实测：小米自带播放器能播该 3,230,347 字节的半截 wmv（ffprobe 认 wmv3/wmav2 320x240 70.1s，首帧显示）；MX Player 对它打不开（截断的 ASF 头 FileSize=3,885,707 ≠ 实际 3,230,347，MX 更严）。
- **下载中镜像到公共下载目录（29.20）**：`LiveMirror.start(ctx, r, line)` 在 `TaskRunner.execute` 每线下载开始时启动（`runBtNow` 转纯BT 也启）。每 3 秒按 `done/total` 比例把 App 私有下载文件（`files/downloads/dl-*/line/`）的前缀经 MediaStore 写入公共 `Download/CoreTools/[下载中] 文件名`（IS_PENDING=0 可见可打开），让半截视频能在文件管理器直接看个大概。**稳定性**：下载本体仍走私有目录（libtorrent/HTTP 路径不动）；镜像线程纯只读+尽力写，异常只记日志；显示名带 `[下载中] ` 前缀避免与完成后 `PubMove` 正式文件同名冲突；任务结束/取消/换线时线程退出并删除镜像条目（正式文件仍由 PubMove 发布）。
- **PikPak 试号去掉 4 个上限（29.19）**：`LineTrial.pikpak` 原来 `if (tried >= 4) break` 最多试 4 个号；号池 15 个/usable 8，前 4 个恰好 auth 失效 / `task_daily_create_limit`（每日离线创建次数用完 error_code 11）时直接落 last → trialAll 归成“无号可用”，雷达 pikpak 显示“无号可用”。29.19 去掉上限，所有号（跳过 denied/冷却）都试完才判“无号可用”。日志实证 17:14：rhh@ruutukf.com unauthenticated 16 → oku/hus/mol@outlook.com task_daily_create_limit 11。
- **GitHub tracker 列表补充（29.18）**：抓 ngosang/trackerslist（all 180/best 40）+ XIU2/TrackersListCollection（all 282/best 176），对比现有 67 条得到 118 个新（51 HTTP/S + 67 UDP）。HTTP/S 全量探测：36 个 200+bencode 通过（加入），3 个明确拒绝（tr.nyacat.pw http/https "Client not allowed"、tracker.qingwapt.org "Browser access blocked"），其余超时/非 bencode 弃。67 个 UDP 全加（未逐条实测）。**29.18 合计 170 条**（67 + 103）。`Trackers.VERIFIED` 不变，注入仍走 TrackerBoost → addTracker。
- **内置 tracker 清单全量补（29.15 / 29.16 / 29.17）**：读用户《Tracker站_确认版.csv》（348 行：39 Tracker站 + 3 站兼磁力搜索引擎 + 305 私人/半私人）。29.15 起对 CSV 公开站抓页面（urllib + awr get-many 渲染，含 JS 壳 open.ftorrent 拿到 `udp://open.ftorrent.com:443/announce` + `https://open.ftorrent.com/announce`）逐个提 announce 并实测（HTTP 带假 info_hash，200+bencode 即通）。**29.16 合计 64 条**。**29.17**：对 CSV 全部 348 站（609 个 URL，含 305 私人站）再全量抓一遍 + 常见端口/路径探测，最后新增 3 条：`http://tracker.nyaa.vc:6969/announce`（实测 bencode 200）、`http://metal-tracker.com:2710/announce`、`http://tracker.linuxtracker.org:2710/announce`（后两条应答 unregistered，tracker 活着但只认自家种）。**29.17 合计 67 条**。
- **内置 tracker 清单补充（29.15 初版）**：原有 `Trackers.ALL` 38 条（含 VERIFIED 6）。`Trackers.VERIFIED` 不变；`ensure()` 仍不把 tracker 塞进 magnet（靠 `TrackerBoost` addTracker 注入）。
- **选路中途取消提速（29.14）**：选路阶段的等待有很多不可中断的阻塞——`MagnetRouter.probeAll`（9 线串行 future.get 8s，最坏 ~72s）、`trialAll` 里串行 `LineTrial.probe`（xunlei/pikpak 30s 等当前线跑完才查取消）、云测速 `th[i].join(50s)`（40s 窗口没取消检查）——点了取消要等这些超时才停。29.14：`TaskRunner.probeAllCancelable`（线程 + 200ms 轮询 r.cancel）、`RouteSelector2.probeCancelable`（试提交线程 + 200ms 轮询 cancelled，cancelled 在 trialAll 的 catch 里 rethrow）、云测速 join 改 200ms 轮询 cancelled。现在取消约 200ms 内生效，不再等 30s/50s/72s 的自然超时。
- **后台保护入口（29.13）**：HyperOS 的 Greezer（LM FZ 瞬态冻结 / cached-app freezer）会在切后台时把整个进程冻在 `do_freezer_trap`，wake lock 被系统 `disabled reason: greeze`，前台服务也扛不住。29.13 在「我的」页顶部加「后台保护」板块：显示 `PowerManager.isIgnoringBatteryOptimizations` 是否已在 Doze 白名单（未开启红色提示"切后台会被 HyperOS greeze 冻结"）；「允许后台运行（忽略电池优化）」→ `ACTION_REQUEST_IGNORE_BATTERY_OPTIMIZATIONS`；「小米：自启动 / 省电无限制 / 锁后台」→ `com.miui.securitycenter/com.miui.permcenter.autostart.AutoStartManagementActivity`（失败退应用详情页）。本机 root 已补：`cmd appops set org.magnetflow.app 10008 allow`（自启动）、`dumpsys deviceidle whitelist +org.magnetflow.app`、`settings put system com.miui.game.allowlist org.magnetflow.app`。
- **BT 不自动中断（29.11 / 29.12）**：`BtDownload` 原来 done 连续 60 秒不变就 `l.onError("bt 60 秒无进展，换线")` + `LiveTask.finish()` + break（任务下到 3.23MB/3.89MB=83% 时中断=被误杀，用户要求 BT 完全由用户决定是否中断）。**29.11** 删掉该判死，只在每 60 秒记一条 `stall 60s ... (keep waiting, no auto-kill)` 日志继续等；**29.12** 把 `status()==null` 连续 20 次自动 `onError("BT 会话连续无响应")`+finish 也去掉（只记日志继续等）。BT 只响应 user cancel/pause；不再有自动换线/判死（RetryWatch 的 timeout 本来只对 xunlei 生效）。
- **选路 picked=bt 即纯 BT（29.9）**：选路选到 BT（或全零兜底选 BT）后，`TaskRunner.execute` 的候选列表只留 `bt`——**BT 失败不自动换云线**，恢复任务时也不再被 `preferred`（上次的 seedr 等）顶到首位。原因：29.8 前 `lines = attempts(...)` 里 `if (lines.remove(preferred)) lines.add(0, preferred)`，恢复时 preferred=seedr 会把 picked=bt 顶掉，任务卡突然从 bt 变 seedr（“本来全选纯 BT 怎么突然走了 seedr”）。现在 `if ("bt".equals(first)) lines = [bt]`。
- **准备中任务「转纯 BT」按钮（29.5，29.7/29.8 修立即生效）**：29.4 的 seedr 60s 自动弹窗已去掉（`seedrStallWatch` 删除）。改为：任务卡（主卡 + 并行卡）在**准备中**阶段（`isPreparing`：stage=准备中/含“云端转存”/选路中/尝试下一条线路）把**暂停**按钮换成**转纯BT**（暂停对 0 字节任务没意义）；点它弹确认框“确定要转纯 BT 吗？”→ 确定后 `run.preferBt=true` + `HttpAbort.abort(run)`。**29.7**：`LiveTask.cancelled()` 也返回 `R.preferBt`，各引擎等待循环（seedr waitForFolder、torbox waitCached、pikpak resolve…）立刻退出当前线阻塞，execute 随后转 `ParallelBt.runBt`。**29.8**：①恢复任务（`launch recovery`）不再把旧线路填进 `r.line`（否则卡片显示“选路中·seedr”误导；preferred 仍传给 execute）；②`isPreparing` 纳入“选路中/尝试下一条线路”；③选路阶段点转纯BT → `cancelled()` 抛异常被 execute 的 catch 接住 → `runBtNow(ctx,r)` 直接纯 BT（不再判“下载异常”失败）。
- **seedr 队列满不自动清空（28.8）**：根因两层——① `queue_full_added_to_wishlist` 响应里已经带了新任务（`wt.id`），noSpace 分支却只调 `SeedrPurge.purgeAll`（清云端文件/文件夹，不清任务队列），wishlist 任务越积越多；② `PoolMaint.sweepSeedrTasks` 只清 finished/error/failed，**卡死的 running 任务永远清不掉**（实测 4 个号各挂 1 个 running 任务 → 全部 queue_full）。修复：sweep 所有状态都清（保留 30 分钟内更新过的）；试提交 noSpace 时立刻按 wt.id delete_torrent。注意 `/api/v0.1/tasks` 的任务队列 ≠ `list_contents` 的云端文件，purgeAll 管不到队列。

<a id="build"></a>
## 5. 验证与构建

在仓库根目录执行。下面是复测命令；三个检查入口按需任选一个，后一个包含前一个的工作。

```bash
export JAVA_HOME=/usr/lib/jvm/java-17-openjdk-arm64
for f in deploy.sh scripts/*.sh; do bash -n "$f" || exit 1; done
python3 - <<'PY'
import ast, pathlib
for path in [*pathlib.Path('.').glob('*.py'), *pathlib.Path('scripts').glob('*.py')]:
    ast.parse(path.read_text(), str(path))
code = pathlib.Path('deploy.sh').read_text().split("python3 - <<'EOF'\n",1)[1].split('\nEOF\n',1)[0]
ast.parse(code, 'deploy.sh embedded python')
PY
git diff --check
git status --short --untracked-files=all
bash scripts/check-local.sh --test-only
bash scripts/check-local.sh
bash scripts/check-package-local.sh
```

`--test-only` 自动发现 `tests/*Test.java`，用 org.json 和纯 JVM 源码运行，不请求网络或手机权限。测试数据统一写入本次输出目录的 `fixtures/`。`JAVA_HOME`、`JSON_JAR`、`MF_LIBS`、`MF_BUILD` 可覆盖默认依赖路径。完整检查继续编译业务 Java 和 D8，再用 Python 3 解析新生成的 DEX 类定义表，逐个核对两个业务目录的源类，不依赖外部壳或签名。`scripts/build.sh` 兼容转发，`bash deploy.sh check` 也可直接调用。

`check-package-local.sh` 转发到 `bash deploy.sh check-package`，与正式打包使用同一条签名前路径。它还会汇编 Smali、拼接壳、解包迁包、应用部署补丁、重建未签名 APK，并核对三份 DEX、资源和补丁锚点；它不要求签名配置，不签名、不安装。

| 测试入口 | 主要断言 |
|---|---|
| [TaskDeletionTest](../tests/TaskDeletionTest.java) | 删除部分失败、越界、同时间戳、仅删记录、保留并发新行 |
| [TaskStorageTest](../tests/TaskStorageTest.java) | 并发写入、历史上限、等长文件、同名不覆盖与失败保源 |
| [TaskJournalTest](../tests/TaskJournalTest.java) | 选择快照、顺序变化、缺项、重复名字、暂停、取消和过期恢复 |
| [RouteRoundTest](../tests/RouteRoundTest.java) | 九线注册表、候选隔离、迟到测速、容量计算和预览竞争 |
| [UiCompletedFilesTest](../tests/UiCompletedFilesTest.java) | 编号文件、同名不同大小、同一文件不重复计数 |
| [MaintenanceTest](../tests/MaintenanceTest.java) | 备份冲突、HTTP 状态、脱敏、活跃保护和零字节临时项 |
| [TaskIsolationTest](../tests/integration/TaskIsolationTest.java) | 使用已编译业务类，验证并发选择、子线程继承、旧服务控制隔离、取消、主卡补位；完整编译时运行，不打入 DEX |

**完整打包**：`bash deploy.sh package` 从当前仓库编译 Java、汇编 `smali/smali`，再通过 `scripts/splice.py stage/patches/verify` 处理 APK。依赖外部壳、libtorrent DEX/SO、Android SDK、原生库、APKEditor、smali 汇编器和签名配置；详见 [deploy.sh](../deploy.sh)。不会自动安装。`install` 子命令是独立操作。当前版本号为 29.48/328（由 `deploy.sh` 定义）。不要拿旧目录中的 APK 或上一轮 DEX 替代验证。

<a id="evidence"></a>
## 6. 本机验证记录 · 2026-12-21（28.5/275 构建）

| 检查 | 本次结果 |
|---|---|
| 工作区 | `git diff --check`、Shell 语法、Python 语法及部署内嵌 Python 解析通过 |
| JVM | 6 组纯 JVM 测试 62 项 + 1 组编译后并发集成测试 8 项，合计 70 项通过。删除组 15 项，使用临时文件和模拟媒体库 |
| 编译 | JDK 17.0.21.1，`--release 8`；D8 覆盖 86 个业务源类。两条 AndroidX `RestrictTo.Scope` 缺失警告及弃用、未检查操作提示，未阻断编译 |
| 重建 | 签名前打包链路（smali 汇编、拼壳、迁包、补丁锚点、三份 DEX）通过；28.0–28.5 各版本均已签名并真机覆盖安装（versionCode 270–275） |
| 真机 | 28.2 起 seedr“队列满”不再判死；补号成功后 poolstatus 的 usable 立即更新；28.3 选路不再因旧 poolstatus 一票“无号可用”；28.4 雷达新任务从“探测中”开始；28.5 torbox 转存状态透传任务卡。真机实测：VPN 开启后一轮补号 pikpak +3（usable 7/8）、seedr 4/4、torbox 10/12 |

上一轮（2026-12-20，27.9 之前）的临时未签名归档 SHA-256 为 `82bdf390ea0f796526d65e4b68812e0f7082f1d04e3e8c3508c59e8c5e2e4c93`，仅供当时产物核对，不是发布包校验值。未签名、未安装、未执行真实下载或真实数据删除。

**真机验收顺序**：仅用专门创建的测试数据。先确认新包和第三 DEX，再测一条小文件的发布及删除；混入失效 URI 和同名异目录文件，对照历史、原项和剩余文件。再交错提交两个不同选择的任务，核对真实写入、暂停和取消的作用范围。最后在确认已有非零落盘后测进程重启，比较线路、字节偏移和最终内容。只有上述结果齐全才将对应项记为通过。
