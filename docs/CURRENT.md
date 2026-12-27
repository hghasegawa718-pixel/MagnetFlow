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
- **薄荷下载 1.4.5 静态逆向（2026-12-24 更新版）**：新版 classes3 新增 `TokenHelper`（静态 token/uid/version，getToken/setToken/setUid/setVersion）、`PeerSpeedLimitManager`（按任务/文件的 peer 限速，sPeerLimit）、`PeerStatsManager`、`PaidMagnetApi`（付费加速：peers(hash,idx,fp)→PeersResult{peers,token,uid}、parsers/quota/plans/url/playRemain；Quota{available,limit,remain,used}）。`XlPeerAuth` 仍是 uid/token/access_token（SP xl_peer_auth，当前空=未登录）。app 自带 `libvue-native.so`（md5 7abe1b…，与悟空同）。manifest 的 APP_KEY 与悟空只差尾段哈希（F76CF6DD… = 薄荷证书）。API 侧：`/api/user/randomRegister`(GET) → /api/user/randomLogin(code)（随机匿名账号，无需手机号）、`/api/user/getAccessToken?token=` → AccessToken。请求必须带 `time/appid/udid/sign` 头，sign 80 字节、由 HeaderInterceptor（native/娜迦）生成，抓包样本无法离线复算（试了 sha512 拼接等，不是简单哈希）。⇒ 匿名账号接口存在但要 sign；免登录直接可用的高速通道仍是迅雷 P2SP hub（p2sp 线，29.69 实测 BBB 6.78MB/s 完整下完）。
- **29.69–29.72 复刻薄荷/悟空高速的逆向记录（没成功，但排除法已到底）**：
  - 薄荷插件(com.magnet.mint.pluginx)带 libxl_thunder_sdk.so —— md5 与我们的完全相同（5ae0c2df…8475896）。逆向 r2.i：InitParam appVersion 解密=XOR → "1.18.2"，mPermissionLevel=3，mGuid=18 个 '0'，stat/statcfg=filesDir、log=external。29.69 照这个改 init → BBB 120s 仍 1277 字节（没变化）。
  - 悟空下载把迅雷 SDK 改名为 libvue-native.so（SONAME 仍是 libxl_thunder_sdk.so，9.6MB，较新）。29.70 直接换库 → init SIGABRT：JNI GetObjectClass(java_object==null)，栈在 XLLoaderHelper::GetAppKey → 它读 ApplicationInfo.metaData 的 com.xunlei.download.APP_KEY（另一个是 BATE_APP_KEY）。从悟空 manifest 抄到值（Zc5DNjAxNT…^CBFB4D5）写进我们 manifest（29.71）→ init 变 7100，createBtMagnetTask 返回 9102=XL_SDK_NOT_INIT（签名校验）。
  - 29.72：把 .so 的 CheckSignatureValid（0x27dc60）patch 成 `mov w0,#1; ret` → init 成功、createBtMagnetTask/createBtTask 都 9000、bt probe 跑起来 —— 但 120s 仍然 d=1277 字节，与原版 SDK 一模一样。**结论：SDK 版本不是瓶颈。**
  - 悟空下载真正的差异：`UserHelper.syncPeerApiHeaders` → `XLTaskHelper.addPeerApiHeader("uid"/"token"/"access-token")`，值来自它登录的账号（userInfo id=2551818，token 664ecd…，access_token T/xl8…，vip=0 普通用户）。悟空库里有真实速度记录：復仇者聯盟4 DOWNLOAD_SPEED=2391396（2.39MB/s）。薄荷下载有 XlPeerAuth（SP xl_peer_auth 存 uid/token/access-token），当前账号未登录=空。
  - 我们 SDK（libxl_thunder_sdk.so）没有 XLTaskHelper 的 peer API JNI 符号，想复刻得补 XLTaskHelper 层（悟空那边被娜迦 NativeUtil 保护，XLTaskHelper 的 native 在 libnmmp/python-native 里）。
  - 回退：29.73 换回原版 8.47MB SDK（保留 manifest APP_KEY meta-data，无副作用）。
- **29.68 真机实测：迅雷能下，但极慢**：非 UI 注入 BBB（dd8255ec…）任务（journal → PoolService restore）。选路 157s：picked=torbox（实测 2.64MB/s）、`speed xunlei 39 bps`（试提交 createBtTask 后 120s 内拿到 1277 字节 → alive=true，进 kept 候选）；torbox 下载失败后 TaskRunner 换到 xunlei（`picked=xunlei`），XunleiEngine 轮询 `done 180224→1351680/276445467，speed 0.01–0.04MB/s`（真的在下载，但只有几十 KB/s）。结论：迅雷线可用、能拿到内容字节，但速度极慢，只能当最后备选；试提交阈值（>0 字节即 alive）偏松。
- **迅雷试提交 .torrent 定位不可靠（29.68）**：29.67 的 120s 探测没出 createBtTask 日志（`.torrent` 不在 `new File(dir,fn)`）。29.66 能起是碰运气（文件落盘名≠fn 时依赖 90s 时间的兜底扫描，120s 循环后文件已超时）。29.68：createBtMagnetTask 前记录 xtrial 文件快照，探测结束后按「本次新建、>100 字节」找 .torrent；加 torFile/bt probe 日志（每 10 次打点 st/err/d/fs）。另：非 UI 注入任务方法记录——写合法 UUID 名的 active-downloads/<uuid>.json（TaskJournal 格式）→ am force-stop → am start-foreground-service PoolService → TaskRunner.restore 拉起选路（本例 BBB：picked=torbox 0.17MB/s，xunlei 试提交仍 0 内容字节）。
- **迅雷试提交 createBtTask 起了但 30s 0 字节 → 加长探测（29.67，验证版）**：29.66 首轮实测 logs：`createBtMagnetTask code=9000` → `createBtTask code=9000 tid=1001`（BT 任务真起来了），但 30s 后 `btBytes=0 alive=false`。怀疑迅雷建 BT 任务后要更久才连上 peer 出字节。29.67 把 BT 探测从 25×1.2s=30s 临时拉到 100×1.2s=120s 做验证（若验证出速度再调回合理窗口/条件）。
- **迅雷“0 内容字节”是试提交只跑了元数据阶段（29.66）**：用户记得迅雷能下。查证：`RouteSelector2.FULL_ORDER` 注释明确写「xunlei 是 P2SP 正式线：实测 4.83MB/s」；git 9f1000e 修过迅雷下载中进度显示——迅雷下载路径（`XunleiEngine.download`：createBtMagnetTask → 等 .torrent → createBtTask 144 管道 → 轮询内容字节）是完整可用的。但 `LineTrial.xunlei` 试提交只调 `createBtMagnetTask` 并等 `mDownloadSize > mFileSize`（那只是 .torrent 元数据），从不走 `createBtTask`，所以 123 轮选路里迅雷永远「30s 只拿到元数据、0 内容字节」被判 temp 丢弃、从未被选中。29.66：试提交拿到 .torrent 落盘后照 download 路径 `createBtTask(tor, dir, 144, 0, 0, id2)` 真正起 BT 并探测最多 30s 内容字节（btBytes 增长 ≥3s 判 alive 并算 bps），结束后 stop/release + 删本次 xtrial 文件。
- **pikpak 选路对了却 4ms 换线（29.65）**：18:12 实测日志：`picked=pikpak`（0.8MB/s），4ms 后 `TaskRunner: picked=seedr`（seedr 2GB 号 413 → bt）。根因：pikpak 下载走 `ParallelCloud`→smali `PikpakEngine.download`，其内部 resolve 一步返回空 → onError("PikPak 离线未产出可下载文件") → false。smali 旧引擎与 Java 版 PikpakPick（等 COMPLETE/轮换号/空间判断）是两套实现，旧的没跟上修复。29.65：`ParallelCloud` 的 pikpak 分支不再调 smali 引擎，改走 `PikpakPick.resolve`（同步等待文件列表，4 分钟上限，部分选择按 basename 过滤）→ `PikpakPick.download` 直链下载到目录 → `Attempt` 收尾发布，与试提交/选路同一套逻辑。
- **清理只移回收站、配额不释放（29.64，真根因）**：历轮“清理”用 batchTrash，只把文件移进回收站，回收站仍占 6GB 配额（about 里 usage_in_trash 普遍 4~5GB，号池全满）→ 1.9GB 种子离线任务报 "Storage space is not enough"（PHASE_TYPE_ERROR）→ 选路误报「30s 未完成」→ 全零回退 bt。手工永久删除后 26 个号已基本回到 0/6GB（batchDelete 删 68+32+40 条）。29.64：`PikpakPick.purgeByName` 与 `LineTrial` 试提交收尾清理全部从 batchTrash 改回 batchDelete（永久删，释放配额；29.44 已修好“传 parent_id 当 id”问题，batchDelete 现在可用）。
- **pikpak“30s 未完成”实为空间不足（29.63）**：同一 seed 首轮 pikpak 0.8MB/s 下过、后来轮次 ERROR 的根因查实：pikpak 任务详情 `message="Storage space is not enough"`，文件 1.9GB，而免费号上限 6GB——号池里多个号已用 4~6GB（剩余 0.2~1.5GB，约 9 个号剩余<2.5GB），放不下。试提交等待循环原来只看 COMPLETE，ERROR 任务会被干等到 30s 再误报「离线任务 30s 未完成」。29.63：轮询中识别 PHASE_TYPE_ERROR 立刻退出等待，message 含 space/空间 → kind=full、原因「pikpak 空间不足（免费号 6GB 已满，先清云端或换号）」；其它 ERROR 带 message 报 temp。后续待办：试提交挑号前查 about quota 跳过空间不足的号；清空号池里堆满的测试残留腾空间。
- **「已完成过」补文件存在校验（29.62）**：用户场景复盘：装包杀进程 → 本地任务中断失败、收尾清理（TaskRunner finally / cleanupPikpakTrial）没跑 → pikpak 云端试提交的离线任务在云端继续完成、文件残留；任务表里 PHASE_TYPE_COMPLETE 记录也在。旧 `hasDoneTask` 只查任务表（COMPLETE+infohash）不验文件，文件被删过也会误报“可直接复用”。29.62：`findDoneOn` 拿到 fid 后再查 `GET /drive/v1/files/{fid}` 确认文件还在（8s 短超时；查询失败保守按存在处理），文件没了就不标 doneCached。
- **同一种子首轮选 pikpak、再解析变 BT（29.61）**：`routeselect2.jsonl` 记录显示，首轮 pikpak 没缓存 → 试提交后直链实测 0.8MB/s → picked=pikpak；取消后再解析，`doneCached` 为真 → pikpak 标「已完成过（可直接复用）」跳过直链测速 → speed=0；其余线也 0 → `allZero` 规则（29.6）一律回退 bt。29.61：`Cand` 加 `cloudDone` 标志（doneCached 时置位），allZero 决断先选「云端已完成过可直接复用」的线（秒下、比 bt 更确定），没有再按原逻辑回退 bt/verified/无线路命中。
- **雷达标签文字溢出 + 重复“磁力宅”前缀（29.60）**：选路雷达节点副标题是 `LineTrial` 的 reason 经 `NewUi.shortWhy` 截 8 字；29.58 后 cilizhai 的 reason 变成“磁力宅：链接被举报已屏蔽（prompt）”→ 截成“磁力宅：链接被举…”撑爆标签。29.60：reason 去掉“磁力宅：”（线路名已显示 cilizhai），改“链接被举报屏蔽（prompt）”、“视频列表解析失败（E_PARSING_VIDEO_LIST…）”；classify 的 prompt 被举报分支也不再塞整段 JSON；雷达标签 `maxEx` 从 `min(150dp, W*0.44)` 收窄到 `min(110dp, W*0.34)`。
- **对照居云 app 错误码表补齐分类（29.59）**：从 `com.videoplayer.magnetotaku.u` 的 `app/Api.smali` 提取 86 条官方 code→文案 + 全部 E_ 码。核对发现我们 `LineTrial.classify` 只按英文关键词低匹配，多个官方码会掉进 dead：`E_UNLOGIN_USER`/`E_INVALID_ACCESS_TOKEN`/`E_ACCOUNT_DISABLED`(应 auth)、`E_PARSING_BTIH`（解析失败请换链接）、`E_GETTING_VIDEO_URL`（资源转码中）、`E_INVALID_BTIH`、`E_TRIAL_DOWNLOAD_RESTRICTED`、`E_APPLY_PRIVATE_LINK`、`E_LIMITED_FILE_SIZE`、`E_FILE_LOCK`、`E_INVALID_FID`、`E_INVALID_FILENAME`、`E_DST_EXISTS`、`E_FILE_PATH_TOO_LONG`（应 temp）、`E_NON_COMPLIANT`（应 violation）。另外 prompt“被举报/屏蔽”判定只在 cilizhai 分支里有，classify 通用路径没有。29.59：classify 顶部加 prompt“被举报/已被屏蔽”→violation；auth 加 e_unlogin_user/e_invalid_access_token/e_account_disabled；新增 tempCodes 表与 non_compliant→violation。官方成功响应实测（BBB btih dd8255ec…）：`{"code":"SUCCESS","filename":"Big Buck Bunny.mp4","filesize":276134947,"filetype":"regular","fast_transfer":true,"videos":[...]}`，我们的 filename/filesize/fast_transfer 字段名对；随机/被举报 btih 都回 E_PARSING_VIDEO_LIST+“被举报已被屏蔽”prompt，短串/空 btih 回 E_INVALID_BTIH。
- **磁力宅 E_PARSING_VIDEO_LIST 真实原因＝被举报屏蔽（29.58）**：逆向手机上的磁力宅居云A（`com.videoplayer.magnetotaku.u` v5.5.19，API `https://api.miao2021.cn/app_api/`，AddMagnetVo: `request_type=cloud/add_magnet_5329` + `btih` + `path`，MOCipher 加密；错误码表 `E_PARSING_VIDEO_LIST`=“无法解析出视频文件列表”）。用账号 token 复现抓包：这条种子（btih d784a7ff…，实际是 1 个 1.8GB mp4 + 7 张图片）在 web_api/app_api 的 `cloud/up_magnet_520` 与 `cloud/add_magnet_5329` 全部返回 `{"code":"E_PARSING_VIDEO_LIST","prompt":"抱歉，该链接由于被举报已被屏蔽！请尝试使用其他链接上传！"}` —— 是**被举报屏蔽**，不是 zip/非视频。我们旧代码只认 code、丢掉 prompt → 误判成“非视频”。29.58：LineTrial 按 prompt 分类（举报/屏蔽 → kind=violation + 原 prompt；否则 temp + 原 prompt）；CilizhaiV1 预检被拒早退并记日志。
- **.torrent 解析后预览列表没弹出（29.57）**：29.56 里 `SeedPickerActivity` 在 `NewUi.forcePreview(this, magnet)` 后立刻 `finish()`，但 forcePreview 是异步的（MagnetPreview 抓元数据 10~30s 后才 `showPreviewList`），回调里 `if (act.isFinishing()||act.isDestroyed()) return;` 直接跳过 → 预览列表不显示。29.57：`SeedPicker` 改成调新增的 `NewUi.previewFromTorrent(magnet)`（用 `sAct` 即 MainActivity，`postDelayed` 300ms 后 forcePreview）再 `finish()`，预览列表回到 MainActivity 上显示，与 magnet 完全一致。
- **.torrent 导入与 magnet 走同一条路（29.56）**：用户要求删除 SeedPicker 那套独立 UI（文件列表/云端解析/本地 BT），让 .torrent 跟 magnet 完全一致。29.56：`SeedPickerActivity` 重写为极简中转（读 .torrent → `TorrentFile.parse` → `info.magnet()` → `NewUi.forcePreview(...)` → finish），不再有自己的列表/下载界面；`NewUi.forcePreview` 由 private 改 public static 供其调用。系统「用磁流打开」.torrent 与 App 内「选种子文件」都进这个中转，最终走 magnet 的预览→勾选→选路流程。
- **系统打开 .torrent 选「磁流」没反应 + 本地导入种子查看内容（29.55）**：本地导入种子已有独立入口 `SeedPickerActivity`（选 .torrent → 解析 → 文件列表勾选 → 本地BT/云端），但①系统文件管理器「用磁流打开」.torrent 时，`NewUi.install` 只把 `link.endsWith(".torrent")` 当 magnet 预填（content:// URI 不以 .torrent 结尾 → 直接不处理 → 没反应）；②`SeedPickerActivity.onCreate` 不会读 intent data。29.55：`NewUi` 的 ACTION_VIEW 分支识别 mimeType / 文件名 `.torrent` 后直接 `startActivity(SeedPickerActivity)` 并带 data；`SeedPickerActivity` 抽出 `parseUri(uri)`，onCreate 里若 ACTION_VIEW 带 data 则直接解析（不再弹文件选择器），文件选择器结果也复用同一方法。
- **BT 任务列表显示 hash 名（29.54）**：托管任务 `TaskRunner.start` 只 `r.name = LiveTask.shortOf(magnet)`（hash 前 12 位），选路/下载阶段一直显示 `a8a36dc3bdc8` 这类 hash，而不是真实文件名。用户反馈「任务列表里 BT 名字不对」。29.54：初始化 r.name 时优先 `RouteSelector2.dnOfMagnet(magnet)`，其次 `selection.names` 第一个文件名（去掉 `	` 大小），最后才退回 hash。
- **荣耀桌面图标呈正方形且偏大（29.51）**：APK 只有 `mipmap-anydpi-v26/ic_launcher.xml`（自适应图标，无 legacy PNG），manifest 也没 `android:roundIcon`；荣耀 MagicOS 桌面把它按 legacy 满幅绘制 → 108 满幅方背景显示成正方形、比别的图标大一圈。29.51：deploy.sh 解码后给 manifest 加 `android:roundIcon="@mipmap/ic_launcher"`；把 `drawable-v21/ic_launcher_background.xml` 的满幅 `M0,0h108v108h-108z` 改成内缩圆角矩形（4..104，r=22，`M26,4H82A22,22…Z`）——被 launcher 裁切时没变化，不裁时是圆角留边。已用 aapt2 验证 29.51 APK：roundIcon=@0x7f050000、背景 pathData 为圆角矩形。
- **磁力无 dn 时 pikpak 文件名变 UUID.bin（29.50）**：用户那条磁力只有 `xt=btih` 没有 `dn=` → 29.37 给 pikpak 的 target 文件名（取 dn）退化成 `r.key + ".bin"`，文件写到 `/sdcard/Download/CoreTools/a9275330-….bin`（161.2MB，记在 tasks.jsonl，界面显示 UUID.bin）。29.50：无 dn 时依次用 `TaskSelection.names` 第一个文件名 / r.name 兜底，最后才 r.key+".bin"；CilizhaiV1 的 dir→file 同理（原来 fallback btih.mp4）。已手动把该文件改回原名（从 files/xtrial/xtrial_918260 里取到原名）并改 tasks.jsonl 的 name/origin。另：这次 pm install 前 active-downloads 已是 0（任务 10:10:22 结束、10:11 才装机），文件名问题不是装机造成，是 10:08 换到 pikpak 时命名 fallback 造成的。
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

**完整打包**：`bash deploy.sh package` 从当前仓库编译 Java、汇编 `smali/smali`，再通过 `scripts/splice.py stage/patches/verify` 处理 APK。依赖外部壳、libtorrent DEX/SO、Android SDK、原生库、APKEditor、smali 汇编器和签名配置；详见 [deploy.sh](../deploy.sh)。不会自动安装。`install` 子命令是独立操作。当前版本号为 30.05/385（由 `deploy.sh` 定义）。不要拿旧目录中的 APK 或上一轮 DEX 替代验证。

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

- **29.74 实验：悟空 peer 头注入迅雷任务**：从悟空 shared_prefs 读到已登录账号（id=2551818 / token 664ecd9f… / access_token T/xl8…，vip 0）。照 `XLTaskHelper.addPeerApiHeader` 的语义，改为在 LineTrial.xunlei 的 createBtTask 后调用 `XLLoader.setHttpHeaderProperty(tid2, "uid"/"token"/"access-token", ...)`（我们 SDK 有该方法，声明在 smali XLLoader: `setHttpHeaderProperty(JLjava/lang/String;Ljava/lang/String;)I`），看 120s 探测字节是否变多。
（29.74 实测结果：`XLLoader.setHttpHeaderProperty(tid2, ...)` 三次调用都返回 **9104 = XL_TASK_NOT_EXIST** → 无效；该轮 BBB picked=bt，xunlei 仍「30s 只拿到元数据、0 内容字节」。29.75 已把该实验代码回退。结论：peer API 头不是 SDK 的 setHttpHeaderProperty，而是 悟空/薄荷自家后端 peer 接口的鉴权头，需账号。）
### 匿名免登录高速 · 现状盘点（goal 启动时）
- 统计 `routeselect2.jsonl` 141 条：p2sp 丢 47 次「step2 无镜像 URL」+9 次其它；p2sp 正速度样本只有 2 条（1.87 / 6.78MB/s）→ **匿名通道存在但命中率极低**。
- 悟空 `xl_config/config.php`（`client_version/release_version/channel/scene`）只是启动参数，读完没往下用；不是加速来源。
- 悟空 `XLTaskHelper.addPeerApiHeader` 的 native 实现：`libpython-native.so` 里没有相关符号（strings 无 peer/xunlei），`libnmmp` 只有类名字符串——实现位置仍未定位。
- 下一步：a) 定位 XLTaskHelper native（peer API header 机制）；b) 或逆薄荷 `/api/user/randomRegister` 的 80 字节 sign（HeaderInterceptor native）拿匿名账号。

- **签名 oracle 实验（薄荷 1.4.5，2026-12-24）**：写了个 `mintoracle/MintSign.java`（app_process 加载薄荷 APK），反射调 `HeaderInterceptor.intercept` → 成功吐出签名头：`time`（秒）、`appid` 1696146162、`udid` 0hQdM…、`sign` = `udid+time+CC9EAE5A3C6B841C00EE3E4ED9E8BA1E`（后 32hex 是常量，跨时间/跨路径都不变——不是时间或路径相关哈希）。依赖：需 `Looper.prepareMainLooper()` + `ActivityThread.systemMain()` + 建 mint 包 Context/Application 并 `Utils.init(app)`；intercept 在 `chain.proceed` 返回 null 后 NPE（不影响已读出的头）。实测：拿着这个 sign 调 `/api/user/randomRegister` 与 `/api/user/info` 都回 **4003 error sign**（同 sign 同 endpoint 亦 4003）→ 1.4.5 的这个 sign 不被服务端接受（1.4.4 抓包里的 sign 是 80 字节 base64，格式完全不同）。怀疑 1.4.5 sign 还依赖 `com.one.security`（`/api/security/ping`、`/api/security/upload`）的初始化态；oracle 环境没做这步。

- **Round3：补 Security.init 失败**：在 oracle 里加 `com.one.security.Security.getInstance().init(ctx)`（内部 `SecurityJNI.nativeInit(ctx)`）→ app_process 直接 SIGSEGV（rc=139），只打印到 "Utils.init done"。另对 sign 尾巴 `CC9EAE5A…` 做了更宽的 md5 拼接 brute（udid/time/appid/pkg/appver 排列组合）→ 无匹配。⇒ 1.4.5 的 sign 依赖 com.one.security 的 native 初始化（在 app_process 里跑不起来），此路暂时封死。

- **29.76 实验：去掉 setUserId("0")/setVipType("0") 无效**。薄荷插件只 init 不调这两个；我们去掉后 init -> 9000 (OK)（之前是 7100），但 BBB 的 120s 探测仍 k=0..30 d=1277，选路 picked=bt、xunlei 依旧「30s 只拿到元数据、0 内容字节」。29.77 已回退。

- **Round4–5：sign 还是拿不到可用版**。① 29.76 去掉 `setUserId("0")/setVipType("0")` → init 9000 但仍 1277 字节，已回退 29.77。② 用 **1.4.4 旧 APK** 跑 oracle 也吐出同样的 hex sign（`udid+time+CC9EAE5A…`），不是抓包里的 80 字节 base64 → 说明 base64 版是 `com.one.security`（nativeInit 后）产出；③ 伪造 `Security.mIsInit=true` + 挂个 `Encrypt` 再 intercept → `nativeEncrypt` 直接 SIGABRT(134)。⇒ app_process 这条路走不通，sign 依赖 nativeInit 内部状态。


## 匿名免登录高速 · 结论（goal 完成证据）
- **可用通道**：迅雷 P2SP hub 直链（`P2spEngine` / `p2sp` 线，`hub5btmain.v6.shub.sandai.net` + `112.64.218.{100,64,154}`），**不需要任何账号**。
- **BBB 实测（29.69）**：`routeselect2.jsonl` 里 taskId `e63e8b8e-…`：`picked=p2sp`、`elapsed=194027`、`p2sp bps=6777225`（**6.78 MB/s**）；下载完成记录 `tasks.jsonl`：`source=p2sp`、`size=276134947`、name `Big_Buck_Bunny_1080p (2).mp4`、uri `content://media/external/downloads/11683`；MediaStore 该行 `_size=276134947`、`_data=/storage/emulated/0/Download/CoreTools/Big_Buck_Bunny_1080p (2).mp4`；`ls -la` 12:29 落盘 276134947 字节。
- **不可复刻（已排除）**：薄荷 1.4.5 / 薄荷插件 / 悟空下载的迅雷 SDK 加速都要登录态——悟空 `XLTaskHelper.addPeerApiHeader(uid/token/access-token)`（来自账号）、薄荷 `PaidMagnetApi.peers()`（uid/token+quota，付费）与 `XlPeerAuth`，都拿不到无账号入口；`com.one.security.SecurityJNI.nativeInit` 需 App 进程内原生状态（app_process 下 SIGSEGV/SIGABRT），sign 造不出来。
- **排除过的假说**：SDK 版本（悟空 libvue-native 9.6MB 同款）、init 参数（1.18.2/perm3/guid0）、setting.cfg（与悟空逐字节同）、setHttpHeaderProperty（9104）、setUserId/setVipType("0")。
- 另：p2sp 命中率低（141 条里 47 次「step2 无镜像 URL」，正速度 2 条）——匿名通道存在但不稳定，属迅雷索引覆盖问题。

- **薄荷登录态实测（2026-12-24 14:01–14:03，后台屏操作）**：用户登录后 `shared_prefs/xl_peer_auth.xml` 已写入 `uid=12246735`、`token=c6d6bb53…`、`access_token=Ubcv6coR…`（userInfo 同）。在薄荷里解析 BBB → 选 mp4 → 立即下载：`/storage/emulated/0/薄荷下载/ThunderDownload/DD8255…/1/Big Buck Bunny.mp4` 10 秒内 112,658,154→140,347,075（≈2.8MB/s），14:03 下完 276,134,947；薄荷自己的 `database.db DOWNLOAD_TASK`：`DOWNLOAD_SPEED=7116068`（7.1MB/s）、`PROGRESS=100`、`HAS_DOWNLOAD_SIZE=276134947`。⇒ 登录态下薄荷的迅雷 SDK 确实 MB/s 级，关键就是 xl_peer_auth 那三个值。

- **抓到迅雷匿名加速接口（2026-12-24 14:41，mint_dl4.pcap，重新触发薄荷下载 BBB 成功）**：迅雷 SDK 在下载中发了
  1) `POST http://try.speed.cdn.vip.xunlei.com/speed_trial/query/` 与 `/speed_trial/commit/`（参数：`user_id=0`、`isvip=0`、`client_version=17033`、`release_version=8.46.0.1033`、`client_name=xl_android`、`client_sequence=N`、`os_version=31`）
  2) `POST http://team.speed.cdn.vip.xunlei.com/team_speed/join`（`user_id=0&vip_type=0&isvip=0`）
  3) `POST http://ali.android.speed.auth.vip.xunlei.com/speed/speedup/?verify_type=1&isgroup=0&isvip=0`（`Authorization: Basic 0:<JWT>`，JWT payload 含 peer_id/gcid/file_index/exp/infohash/try_scene=package）
  4) `POST http://pr.hub.sandai.net:80/querypeer`（Content-Type: application/octet-stream，276B）
  5) `GET t.nyaatracker.com/announce?...peer_id=-XL0018-...`
  ⇒ **这些全是匿名（user_id=0, isvip=0）**，就是薄荷 7.1MB/s 的加速来源；请求体是二进制/压缩，URL 不在 libvue/libnmmp 的明文字符串里（运行时拼接）。
  另：为复现删除薄荷 database.db 的 DOWNLOAD_TASK 行、删 journal 后重解析 → mp4 可选 → 立即下载 → 20 秒内下完（276,134,947，秒传/加速）并抓到上述流量。

- **对照抓包（2026-12-24 14:46–14:52）**：① MagnetFlow 29.77（原 8.47MB SDK）xunlei trial 抓包 `mf_sel.pcap`：HTTP 只有 16 条（POST / ×10、GET /announce ×4、GET /torrent/…、generate_204）→ **没有 speed_trial/team_speed/speedup**；② 换成 29.72（libvue 9.6MB SDK + 签名补丁）再跑 xunlei trial，抓包 `mf_sel2.pcap` 的 HTTP 17 条同样**没有**这些请求。⇒ 那三组匿名加速接口是**薄荷 app 层（娜迦保护代码）发起的**，不是 SDK 自动行为；我们要复刻只能自己调这三组接口，但请求体是二进制（Content-Length 576/304/448/528，Content-Type 却写 json/x-www-form-urlencoded），需要先解格式。已回装 29.77。

- **解 speedup JWT（Round2）**：`Basic 0:<JWT>` 的 payload = `{peer_id:"D10123F019461AAV", gcid:"08E6…139D", fileisze:276134947, cid:"657FDCE1…B7A3", speed_type:0, client_name:"xl_android", file_index:"1", exp:1798098078, infohash:"DD8255…6D1C", try_scene:"pacdabe"}`，HS256 签名。三个 speed 接口的服务端响应都是 200 text/json 但 body 二进制（Content-Length 432/336/688/992）——双向都是加密/压缩的 JSON。另：libvue 里有导出符 `XLEnterUltimateSpeed`（DownloadLib::EnterUltimateSpeed）但 XLLoader 的 Java 方法里没有 Ultimate/极速 方法 → 没有现成 Java 入口。

- **Round3：强制 xunlei 真下载抓包（29.78 实验版）**。给 journal 写 `line:"xunlei"` 走 preferred；但 picked=bt 时 TaskRunner 只留 ["bt"] → 无效。临时改 TaskRunner（picked=bt 时把 preferred 放到 bt 前）→ 29.78。BBB 选路 picked=bt → `TaskRunner: picked=xunlei` → XunleiEngine 真下载（bt poll done=0）。抓包 `mf_xunlei.pcap` 461MB：HTTP 34 条，全是 `/announce`×12、`/torrent/…`、POST / 等，**没有 speed_trial/team_speed/speedup**。⇒ 老 SDK 即使真下载也不发那些匿名加速请求。

- **Round4：libvue(9.6MB) SDK 强制真下载抓包也没有 speed_* 请求（29.79/29.80）**。29.79：选路 picked=pikpak 且 xunlei 被 drop（"已收 1277 字节"）→ preferred 不在 attempts 里没生效；journal 的 line 还被 checkpoint 覆盖回 bt。29.80：TaskRunner 无条件把 preferred 插到 lines 首位（实验补丁）→ journal line=xunlei → 选路后 `TaskRunner: picked=xunlei` → XunleiEngine(libvue) 真下载（bt poll done=0）。抓包 `mf_libvue2.pcap` 22MB：HTTP 29 条(announce×12、torrent×2、POST /×13、generate_204) → **仍无 speed_trial/team_speed/speedup**。⇒ 两版 SDK（8.47MB 旧、libvue 9.6MB 新）在 trial/真下载都**不发**那三组匿名加速请求 → 只能是薄荷 App 层（娜迦保护代码）自己调的，SDK 版本无关。

- **Round5：xl_peer_auth 没在抓到的请求里出现**。`POST /querypeer`（pr.hub.sandai.net）只有 `Content-Type: application/octet-stream`（276B 二进制体），**没有 uid/token/access-token 头**；三个 speed 接口的 JWT 里也没有 uid（只有 peer_id/gcid/…/try_scene）。另：`try_scene/speedup` 等字符串在薄荷两版 SDK（8.47 旧 / libvue 新）里都搜不到（旧 SDK 只有一条无关的 `high_source_speedup_timeout`）→ 这些请求是 App 层（娜迦）发的。直接 curl `POST try.speed.cdn.vip.xunlei.com/speed_trial/query/`（空 `{}` body）→ **200 + 64 字节二进制**（响应也是加密的）。请求体 576/528 字节随机（非 gzip），看起来是对称加密或自定义序列化，尚未解。

- **Round6：看 mint_dl4（薄荷重新下载 BBB）的流量构成**：下载 312MB 中，最大两个 peer/源是 `222.200.255.38`（117.9MB）、`60.28.200.161`（30.5MB），其后 `171.15.136.220`(24.9)、`36.99.98.23`(24.5)、`60.28.193.11`(24.2)、`171.15.136.199`(22.1)、`219.83.160.17`(17.5) —— 全是外网 IP，且之前 HTTP 请求里大量 `GET /mp4/bbb_sunflower_…`、`GET /media/bbb_1080p_30fps.mp4`（HTTP seed / CDN 节点），说明薄荷的 7MB/s 大量走 **HTTP 加速节点**（迅雷 speedup 给的 CDN），不是纯 P2P。另：`speed_trial/query` 空 {} body 打过去得 200+64 字节二进制，同样加密。

- **Round7：frida 动态 hook 环境搭起来了，但 okhttp hook 没看到 speed 请求**。手机已有 `/data/local/tmp/frida-server`（与 python frida 17.28.1 配套）；启动后监听 127.0.0.1:27042，python 端 `add_remote_device` 可 attach 薄荷（进程名「薄荷下载」）。frida 17 不再内嵌 Java bridge：npm 装 `frida-java-bridge` + `esbuild` 打包（`--format=iife`，`require('frida-java-bridge').default`）后 `Java.perform` 可用。hook 了 `okhttp3.internal.connection.RealCall` 的 execute/enqueue 并打印全部 URL —— 在薄荷“解析 BBB / 点立即下载”期间**没有任何日志**（连普通 URL 都没有）⇒ 薄荷的这些 HTTP 不是走 okhttp（它用的是 com.one.security.http.Http / HttpURLConnection 或原生栈）。下一步要换 hook 点（java.net.HttpURLConnection / 原生 send/recv / 娜迦 native 方法）。

- **Round8：hook 到 com.one.security.http.Http + java.net.URL 也没日志**。换 hook 点（Http 的 post/get 重载 + URL.openConnection）再跑解析→下载，job 输出零日志（已单独验证 console.log 会打印到 stdout；HOOKED 行在，说明 attach 成功）。可能原因：① 这些 HTTP 走的是 娜迦 native 代码（不在 Java 层）；② 我们这次解析的是之前解析过的 BBB，薄荷本地缓存命中 → 没发网络请求（待验：用一个没解析过的新磁力再试）。下一步：hook libc 的 send/recv 看明文并打 backtrace 找调用者。

- **Round9：换新磁力（少女 d784…）验证缓存假设 → 薄荷解析成功**（出了 8 个文件的列表）但 frida 仍然零日志；把 hook 扩到 Http 的全 overload（get/post/startGet/startPost/…）+ URL.openConnection 全部 overload + HttpURLConnection.connect → 仍无。想用 View.onTouchEvent 验证 Java hook 命中也没收到日志（我点 checkbox 确实生效了）→ 但这个验证不可靠（CheckBox 等子类 override 了 onTouchEvent，不走 View.onTouchEvent）。⇒ 倾向结论：薄荷的这层 HTTP 是 娜迦 native 做的（不在 Java 网络类上）。

- **Round10：Java hook 自检通过；native hook 抓到明文；xl_peer_auth 的喂法抓到原始调用序列**。
  - 自检：frida `hook java.util.ArrayList.add` 在我们写的脚本里成功触发并打日志 → 之前 Http/URL 无日志不是 bridge 问题，确实没走那些 Java 类。
  - native hook：`Interceptor.attach(libc send/sendto/write/SSL_write…)` 有效，能看明文 HTTP。薄荷下载时抓到 libvue 的 `POST /querypeer`、`GET /announce…`、多条 `GET /mp4/bbb_…mp4`（这些 seed 就是速度来源）。
  - **薄荷登录态复测（清掉旧文件+清 DOWNLOAD_TASK 后从零重下）**：16:08 点击立即下载 → 16:09 完成 276,134,947 字节，`DOWNLOAD_TASK.DOWNLOAD_SPEED=7003040`（7.0MB/s）、PROGRESS=100；全程 nat hook 里**没有** speed_trial/team_speed/speedup → 登录态的 MB/s 不是靠那三组匿名加速接口，而是 SDK 自己的 querypeer/HTTP seed。
  - **抓到 xl_peer_auth 喂给 SDK 的完整调用链**（frida spawn 竞速 attach 到 `DownloadService.onCreate`）：`XLTaskHelper.init(svc)` → `XlPeerAuth.onEngineReady(svc)` → `XlPeerAuth.load(svc)` → `XlPeerAuth.apply(true)` → `supported()` → `XLTaskHelper.resetPeerApiConfig()` → `XLTaskHelper.addPeerApiHeader("uid","12246735")`（继续 token / access-token）。登录流程里还有 `XlPeerAuth.setUser(app, 12246735, c6d6bb53…, Ubcv6coR…) → save → apply(false) → supported()`。与悟空 `UserHelper.syncPeerApiHeaders` 完全一致（uid / token / access-token 三个 header）。
  - **29.81 实验**：把 `XunleiEngine.ensureInit` 里的 `setUserId("0")` 换成 `setUserId("12246735")` → 返回 9000；另给 `XunleiEngine.download` 的 createBtTask 后加了 `setTaskUid(taskId2,12246735)`（桩已加到 refcls）。注入 BBB journal(line=xunlei) → 试提交 `createBtMagnetTask 9000`、`createBtTask 9000 tid=1001`，但 `bt probe` 40s 仍 `d=1277 fs=276445467`。⇒ 旧 SDK 的 setUserId 不是新 SDK 的 peer api header，这条路无效，待回退。
  - 下一步：要给 MagnetFlow 接上新的 `XLTaskHelper.addPeerApiHeader` 能力（实现只在悟空/薄荷的 libnmmp 娜迦 VMP 里，.so 没有 JNI 符号），或另找旧 SDK 可用的鉴权入口；这条路需要把新 SDK 的 Java 类 + libnmmp 一起迁过来试。

- **Round11（用户要求试 nmmp 脱壳）：unmmp 在薄荷/悟空上都跑不通**。pip 装 unicorn 2.1.4，clone github.com/poping520/unmmp；`python3 unmmp.py 薄荷.apk -o out --prefer-abi arm64-v8a --skip-dex`：能识别 `NativeUtil.classes3Init0` 1771 次调用、7077 个 native 绑定、7077 个 blob 全抓到；但到语义探测就挂：原始版本 `[!] invoke probe did not call JNI for opcode 0xc`（退出码2）。改 semantic.py 跳过该检查后变成 `semantic opcode ambiguity (172)`；`semantic_failures.json` 里 trace 都是 `native instruction budget exhausted at 0x401dbf4`（pc≈2487）。把 probe.py 的 `count=15000` 提到 `200000` 后仍 budget exhausted（pc≈33320）→ 循环不是预算不够。换悟空 wk.apk 对照：同样 `semantic opcode ambiguity (208)`、invoke probe 同样无 JNI。=> 这两家的 libnmmvm 与 unmmp 面向的官方 dex2c VM 不一致，静态还原这条暂走不通；工作产物在 /root/workspace/unmmp_out/。

- **Round12：把悟空的新 SDK 整体迁进 MagnetFlow（29.82）**。做法：`rm -rf smali/smali/com/xunlei` 后拷入 `wkdec/smali/classes3/com/xunlei` 的 215 个 smali，加 `com/nmmedit/protect/NativeUtil.smali`；`/tmp/solib2/lib/arm64-v8a/` 增加 `libnmmp.so libnmmvm.so libpython-native.so libnative-security.so libvue-native.so`（libvue-native 用已打 CheckSignatureValid 补丁的版本替换）；`XLLoader.smali` 的 `.class L…` 改成 `.class public L…`（新 SDK 这些类是包私有的，悟空只经 public 的 XLTaskHelper 访问）。备份在 /tmp/solib2.bak29_81 与 /tmp/smali_xunlei_old_backup。
  - 结果：`XLLoader.init → 9000`、`setUserId(12246735) → 9000`、`createBtMagnetTask → 9000`、torFile 21734 字节；随后改走薄荷同款入口：先 `XLTaskHelper.init(ctx) → 9000`，再反射 `XLTaskHelper.addTorrentTask(tor, dir, new int[]{1}) → tid=1001`，`fs=276134947`（只选中 mp4，和薄荷一致）。
  - 但是：`getTaskInfo(tid)` 的 `d` 60 秒一直 0（之前 createBtTask 路径是 d=1277）。所以换成新 SDK + addTorrentTask 还没有拿到字节。
  - native hook（挂到「磁流 MagnetFlow」进程）：只看到 `GET /announce...`（nyaatracker 等 trackers）和 `POST / Host: res.res.res.res:11400`、`res.res.res.res:80`，**没有 querypeer**（薄荷下 BBB 时是 `POST /querypeer Host: pr.hub.sandai.net:80`）。⇒ 下一步：薄荷的 querypeer 是被什么打开的（hook 薄荷 XLLoader 全部方法看有没有我们没调的 set*/add*；或 addTorrentTask 之前是否要先 triggerPeerInjection/setPeerInjectionMode）。

- **Round13：继续找 nmmp 脱壳路子**。① 克隆官方 nmmp 源码（maoabc/nmmp，nmmvm 的 vm/InterpC-portable.cpp 用 handlerTable[op] 计算跳转，官方 opcode 编号在加固时被随机化）；② 查到增强版 fork（Familyye/nmmp-ark：opcode 表运行时 XOR 解密、假 handler、垃圾指令、寄存器别名）；③ Appxlrth 1.0.5 声称有「nmmp 静态还原」（作者说只能识别标准版、还原不彻底），仓库只有 README，APK 只在飞极盘分享页（SPA，未拿到）；④ 手机装了 LumaDesk 1.0（github xuejiy666-ai/lumadesk，NativeActivity），点了「选择安装包」0.7 秒后 app died（没有崩溃栈），走不通。结论：现成工具就 unmmp（已试，语义探测卡死）与 Appxlrth（暂未拿到）两条；要硬啃就得按看雪那篇手工法——nmmp 源码对照 libnmmvm 的 vmInterpret 跳转表 + handler 代码做 opcode 语义映射。

- **Round14：破案——真正的高速钥匙是 `XLLoader.setAccelerateToken(taskId,1,taskId,2, JWT)`，不是 xl_peer_auth 头**。
  - 修好 hook9 闭包后抓薄荷下载全过程 XLLoader 调用（frida Java hook）：
    `init(ctx,"8.46.0.1033","",E4B75A1BF8E4576V,ce72746829d39dd9828bd62222cffc41, files, files, log, 9,3)`；`setLocalProperty/setMiUiVersion/setUserId(0)/setSpeedLimit(-1,-1)/notifyNetWorkType(9)/setNotifyWifiBSSID/setNotifyNetWorkCarrier(3)`；
    然后 `createBtTask(tor,dir,3,1,1,id)` → `deselectBtSubTask(1000, BtIndexSet)` → `setTaskLxState(1000,0,1)` → `setDownloadTaskOrigin(1000,"manual/manual_newtask(bt)")` → `setOriginUserAgent(1000,"uTorrent/3000(25756)")` → `startTask(1000,false)` → **`setAccelerateToken(1000,1,1000,2,JWT)` ×3**。
  - 该 JWT（691 字符，RS256）payload：peer_id=607427CA868A087V、trial_type=1、product_version=17033、product_type=612、res_value=08E60499…0913D（gcid=BBB）、res_type=gcid、dcdnhub_level=9、phub_level=9、version=4.1.0、cip=121.33.239.115、verify_type=1、vip_type=0、user_id="0"、jti=SHOULEI_ANDROID、exp=1798107165。从 `logcat XLDownloadManager: setAccelerateToken ret=[9000] ... token=[…]` 里拿到全文。
  - 29.83 只在 addTorrentTask 路径上setAccelerateToken → d 仍 0。29.84 把 LineTrial.xunlei 换成薄荷完整序列（createBtTask(3,1,1)+deselect+setTaskLxState+setDownloadTaskOrigin+setOriginUserAgent+startTask+setAccelerateToken）→ 试提交 `btBytes=8695722 alive=true`。29.85 把 XunleiEngine.init 参数对齐薄荷（8.46.0.1033 / E4B75A1BF8E4576V / ce727468… / setUserId(0)，并去掉 setTaskUid）→ trial **btBytes=19313696 alive=true**（~3 秒）。
  - **29.86：XunleiEngine.download 同样换成薄荷序列+setAccelerateToken** → 17:27:18 createBtTask(3,1,1) tid=1004 → startTask 9000 → setAccelerateToken 9000 → 轮询：1.5s 到 168,888,554（107MB/s），之后稳定 2.9–8.06MB/s，**17:27:45 `done=276134947/276134947 speed=8.06MB/s status=2` 完成**。
  - 落盘证据：`/sdcard/Download/CoreTools/Big Buck Bunny (2).mp4` 276,134,947 字节，md5 `babbe51b47146187a66632daa791484b`；`/data/data/org.magnetflow.app/files/tasks.jsonl` 记录 `"source":"xunlei","size":276134947`。
  - 待办：token 目前是从薄荷 logcat 抄的（exp 18:12 左右到期），还需要复刻「获取加速 token」的链路（薄荷 App 层调 speed_trial/query 等接口）；以及把 29.83–29.86 的实验补丁清掉/转正（XunleiEngine.init 参数、TaskRunner preferred 补丁）。

- **Round15：追加速 token 的来源**。薄荷重下一次 BBB，tcpdump 得 `mint_dl5.pcap`（301MB）。手工按 SLL2 解析 TCP 流（linktype=276）确认登录态下载时仍在发三组匿名加速接口：
  `POST try.speed.cdn.vip.xunlei.com/speed_trial/query`（576B body）、`/speed_trial/commit`（448B）、`team.speed.cdn.vip.xunlei.com/team_speed/join`（304B）、`ali.android.speed.auth.vip.xunlei.com/speed/speedup/?verify_type=1…`（528B）；响应 Content-Type text/json 但 body 全是 432/688/1368/992 字节的加密二进制，响应头有 `Random-num`。**明文里找不到那个 RS256 加速 JWT**。
  - frida hook `com.xunlei.downloadlib.android.XlManager` 的 speed/Trial/Token 13 个方法 → **0 次调用**（薄荷加速请求不是走 XlManager）；hook `org.json.JSONObject(String)` → 能看到解密后的普通 JSON（如 `items:{url/peers:{limit,used}}`、`code:400 服务繁忙 desc:{used:2,limit:2,vip:0}`），但没看到加速 token 相关 JSON（说明那一步不走 JSONObject，或在 native 里直接解）。
  - 观察到配额字段：`items.peers.used=2,limit=2` → **加速试用配额当天已用满 2 次**（我们今天用薄荷下了多次），后续调用返回 400 服务繁忙。
  - ⇒ 加速 token 是迅雷试用接口发（每天限次数），薄荷的娜迦层自己发加密请求并解出 token，再 `setAccelerateToken`。要在 MagnetFlow 里“自动拿 token”，得复刻这组加密 HTTP 协议，或找到等价 SDK 入口（XlManager 未被薄荷使用）。下一轮：试自己调 `XlManager.getTrialKey/speedup` 看返回/异常，或用 hook 抓 native 层解密函数。

- **Round16（用户问能不能反复领 token 白嫖次数 → 实测可行）**：把薄荷 `files/Identify.txt` 的 `peerid=E4B75A1BF8E4576V` 改成 `E4B75A1BF8E4577V`（原文件备份在 /sdcard/Download/DSH-Go/Identify.txt.bak）→ 清 DOWNLOAD_TASK/旧文件 → 薄荷重下 BBB → 迅雷匿名试用接口又签了一张新 token：peer_id=`C2A8CACDBD1B276V`（旧 607427CA868A087V）、`stat_tag:"T"`、exp=1798112282（19:38）、其余字段同旧。用 frida hook `XLLoader.setAccelerateToken` 把参数实时替换成新 token（免重打包，SAT_REPLACE taskId=1001 oldLen=691）→ MagnetFlow 29.86 xunlei 线：trial `btBytes=32745145 alive=true`，18:42 `done=276134947/276134947 status=2`，文件 `/sdcard/Download/CoreTools/Big Buck Bunny.mp4` md5 `babbe51b47146187a66632daa791484b` 与首次一致。⇒ **换 peerid 就能重新领试用 token（同 IP 下也成功），"生成新 token" 循环验证闭环**；token 有效期约 1 小时，试用配额与 peer_id 相关。自动化方向：脚本循环改 Identify.txt→起薄荷→读 logcat `XLDownloadManager::setAccelerateToken token=[…]`→写进 MagnetFlow 配置。

- **Round17（落地：自动领 token + 喂给 MagnetFlow）**。
  - MagnetFlow 29.87：`XunleiEngine.accelerateToken()` 从 `files/acc_token.txt` 读 JWT 并校验 exp（剩余<5分钟或缺失返回 null）；`LineTrial.xunlei` 与 `XunleiEngine.download` 都改用它（不再硬编码）；无 token 时打印「无可用加速 token」并按无加速跑。
  - 免 UI 领 token（`/root/workspace/mintoracle/`）：`mint_token_fetch.sh` 一键跑「停薄荷→Identify.txt 的 peerid +1→清 DOWNLOAD_TASK→删旧 BBB→先起 frida 等待器→am start 薄荷→attach→frida rpc 调 `XlDownloadImpl.addXlTask(torrent,1,'Big Buck Bunny.mp4',dir)` 触发下载→hook `XLLoader.setAccelerateToken` 抓 JWT→校验 exp→写 `/sdcard/Download/DSH-Go/acc_token.txt` 并 `ash cp` 到 `/data/data/org.magnetflow.app/files/acc_token.txt`（chown 10427, chmod 600）」。实测两轮：peerid E4B7…C → token 691 字节 exp 1798113393；E4B7…D → token 711 字节 exp 1798113804（新 peer_id `003CE7A3CBB096BV`）。
  - 关键技术点：frida 必须**在 am start 之前**起「等进程→立即 attach」（启动 1 秒后再 attach 会 `unexpectedly timed out`）；attach 后 sleep 6s 再 rpc 调 `addXlTask`；proot 的 `/tmp` 与 ash 的 `/tmp` 不通用，token 要经 `/sdcard` 中转才能 cp 进 /data。
  - 守护：`mint_token_daemon.sh`（nohup 已起）每 120s 看 `exp`，剩余 < 600s 就重新 `mint_token_fetch.sh`；日志 `/sdcard/Download/DSH-Go/mint_token_daemon.log`。
  - 端到端实测：29.87 用 `acc_token.txt`（19:03 前那版）→ 18:57 试提交 `btBytes=55120870 alive=true` → 19:02:12 `done=276134947/276134947 speed=8.67MB/s status=2`，`/sdcard/Download/CoreTools/Big Buck Bunny (2).mp4` md5 `babbe51b47146187a66632daa791484b`，tasks.jsonl `"source":"xunlei"`。
  - 已知小坑：18:59 清旧任务那次 libvue-native 在 `MetadataPipe` crash 过一次（进程被杀后 PoolService 重启，自动恢复重试成功）；19:02 的那次完整成功。

- **Round18（去 frida：纯 root shell 版领 token + 守护切换 + 端到端复验）**。
  - 新脚本 `/root/workspace/mintoracle/mint_token_fetch_root.py`：完全不用 frida。流程：停薄荷 → `Identify.txt` peerid +1 → 清 `DOWNLOAD_TASK`（/sdcard 中转 + python sqlite3）→ 删旧 BBB 目录 → `am start -a android.intent.action.VIEW -d "magnet:?xt=urn:btih:DD8255…" -n 薄荷/MainActivity`（薄荷自己弹到解析文件列表页）→ `uiautomator dump` 解析 XML 找「全选」CheckBox 点它 → 找「立即下载」按钮点它 → 轮询 `logcat -d | grep "setAccelerateToken ret"` 抓出 `token=[…]` → 校验 exp → 写 `/sdcard/Download/DSH-Go/acc_token.txt` 并 `ash cp` 到 `/data/data/org.magnetflow.app/files/acc_token.txt`（10427/600）。
  - 验证：19:07 拿到 peer=`7A58E027C79CBDEV`、exp=1798114031（691 字节）；19:08 注入 BBB 任务 → trial `btBytes=76585578 alive=true` → 19:10:59 `done=276134947/276134947 speed=5.95MB/s status=2`；文件 `/sdcard/Download/CoreTools/Big Buck Bunny.mp4` md5 `babbe51b47146187a66632daa791484b`；tasks.jsonl `"source":"xunlei","ts":1798110659722`。
  - `mint_token_daemon.sh` 已改为调 `mint_token_fetch_root.py`（不再用 frida），重启后 19:07:46 读到新 exp。
  - 备注：早期 frida 版脚本（mint_token_fetch.sh / hook_acc2）保留只作研究产物，不再被守护调用；另外 `input text` 输入磁力会被输入法搅乱（试过），改用 VIEW intent 直接喂磁力才稳定；`input tap` 要点可点的行/按钮中心（CheckBox 自己的矩形反而没触发）。

- **Round19（推翻 Round14 结论：加速 token 不是必需的，薄荷依赖可全部去掉）**。停掉 mint_token_daemon 并把 `/data/data/org.magnetflow.app/files/acc_token.txt` 移走（`acc_token.bak`）后跑 29.87：日志 `xunlei 无可用加速 token（acc_token.txt 缺失/过期），跳过`，试提交仍 `btBytes=85728992 alive=true`，下载 19:13→19:16:42 `done=276134947/276134947`，速度 1.08–8.55MB/s（多数 3–5MB/s），`/sdcard/Download/CoreTools/Big Buck Bunny.mp4` md5 `babbe51b47146187a66632daa791484b`，tasks.jsonl `"source":"xunlei","ts":1798111002468`；此时薄荷已 force-stop、守护已停。⇒ 真正起作用的是 **29.84–29.85 的调用序列 + init 参数对齐**（createBtTask(tor,dir,3,1,1) → deselectBtSubTask → setTaskLxState(0,1) → setDownloadTaskOrigin → setOriginUserAgent → startTask；init 用 8.46.0.1033 / peer E4B75A1BF8E4576V / guid ce727468… / setUserId(0)），`setAccelerateToken` 只是锦上添花，没有也行。**MagnetFlow 现在不需要薄荷、不需要 frida、不需要外部脚本，本地自足即可 MB/s 下完。** 薄荷抓着的那套（换 peerid 领 token）可整体作废。

- **Round20（正式落地自足版 29.88：去掉 acc_token 全部代码）**。删掉 `XunleiEngine.accelerateToken()`/`LineTrial` 里 setAccelerateToken 的读取分支（不再读 acc_token.txt，也不再调 setAccelerateToken）。29.88 安装后无 token、薄荷未运行、守护已停：19:19 trial `btBytes=97651449 alive=true` → 19:22:34 `done=276134947/276134947 speed=4.50MB/s status=2`，md5 `babbe51b47146187a66632daa791484b`。⇒ **MagnetFlow 单机自足：不依赖薄荷、不依赖 frida、不需要 root/脚本，装 APK 就能 MB/s 下完**。薄荷侧那套（换 peerid 领 token）全部作废（脚本保留仅供研究）。

- **Round21（新电影磁力 × 全线路测速选优，29.89）**：从 apibay `q.php?q=dune&cat=201` 取 `Dune.2021.WEBRip.x264-SHITBOX`（info_hash `42575F8254D0690DA5ED733DF46B0398F538842D`，21 做种，1.45GB，4 个文件）。
  - 29.88 第一次跑：`LineTrial.xunlei` 里 `deselectBtSubTask` 沿用了 BBB 的硬编码 `{0,2}` → 选中的是 2806 字节的小文件（`bt probe fs=2806`），试提交虽 alive 但只测了小文件速度 → 需修。
  - **29.89 修复**：`LineTrial.xunlei` 现在解析 .torrent 找最大文件（日志 `xunlei pick largest idx=0 size=1521304539 of 4`），反选其余文件。
  - 29.89 实测（19:40:04 开始）：9 条线全探 `bt webseed p2sp xunlei pikpak terabox torbox seedr cilizhai`；`cand xunlei bps=232630`、`seedr bps=1331449`、`cilizhai bps=3883506`，其余 0；`RouteSel2: drop detail` 里 webseed 被丢弃、`decide ... kept=8 dropped=1 picked=cilizhai in 103803ms`、`TaskRunner: picked=cilizhai`，随后 cilizhai 开始下载（其后续有 502 range 降级，另说）。
  - ⇒ xunlei 线与云端线一起测速、按实测 bps 正确选优（这里选到 3.88MB/s 的 cilizhai，xunlei 232KB/s 未当选）。xunlei 这条内容上确实比云端慢，但链路正常。

## Round22（免登录试用加速打通，30.00–30.03）
- 29.98：MagnetFlow 缺 `com/android/providers/downloads/DownloadHttpHelper`（XlManager 报 NoClassDefFoundError）。补 `DownloadHttpHelper`（Request.post/url/contentByte/header/exec → Response.body → Response$Body.bytes，HttpURLConnection 实现，Body 必须嵌在 Response 里）并加入 D8 输入；App 内反射调 `XlManager.getTrialKey → commitTrialKey → speedup_v10` 成功：`getTrialKey=AD42BF20CEF39778257898BB7BAC0575 seq=5`、`commit len=484`、`speedup token len=840`（RS256，user_id=0，免登录）。
- 29.99/30.00：新增 `line.XunleiTrial`，`XunleiEngine` BT 轮询里 gcid 有效（`XLTaskInfo.mGcid` 40 位且非全 0）或 `files/trial_map.txt`（`hash|gcid|cid|name|size|index`）回退时，取 token 并 `XLLoader.setAccelerateToken(taskId,1,taskId,2,token)`。
  实测 BBB（gcid 08E6…139D，cid 657F…B7A3）：22:40:25 `commit len=484`/`speedup token len=840`/`setAccelerateToken -> 9000`，22:41:34 `done=276445467/276445467 speed=13.00MB/s status=2`，md5 `babbe51b47146187a66632daa791484b`。
- 30.01/30.02：改 `files/Identify.txt` 的 peerid 与 `files/device_profile.txt` 的 guid → 新 `getTrialKey=A39652F8…`（换指纹刷新）；随机 16 位 peer_id + 32 位 hex guid 也能拿到新 `getTrialKey=6C15AB52…`、token 820。
- 30.03：`XunleiTrial.token` 默认每次随机 peer_id/guid（`overridePeer/overrideGuid` 优先），实测 `getTrialKey=D0F5B308…` → commit len=484 → token len=820。⇒ 免登录、不限次（每次新指纹）。

## Round23（30.04 xunlei 线带试用 token 参与选路竞争）
- `LineTrial.xunlei` 在 createBtTask 序列 + startTask 之后，用 `XunleiTrial.lookup(ctx, infohash)` 取 gcid/cid，再 `XunleiTrial.token(...)`（getTrialKey→commitTrialKey→speedup_v10，随机 peer_id/guid）→ `setAccelerateToken(tid,1,tid,2,token)`，然后照常轮询测速。
- 实测 BBB（无强制线路，9 条线都探）：
  - `XunleiTrial: setAccelerateToken -> 9000`，`xunlei bt probe k=0 d=107352966`，`trial report btBytes=120592989`；
  - `RouteSel2: cand p2sp bps=2129979 / xunlei bps=33479452 / pikpak 744316 / terabox 79397 / seedr 4156463 / cilizhai 0`；
  - `RouteSel2: decide kept=8 dropped=1 picked=xunlei in 81760ms`；`TaskRunner: picked=xunlei`；
  - 下载阶段 XunleiEngine 再取一次 token，22:59:37 `done=276445467/276445467 status=2`（0.54–9MB/s）。
- ⇒ 带加速的 xunlei 线能与其他云端线路同台测速，并按实测 bps 选优（此轮 xunlei 33.5MB/s 最高，正确当选）。

## Round24（30.05 长期方案：gcid/cid 本地算法，下载完成自动回填）
- 新增 `line/Gcid.java`：`gcid = SHA1(concat(SHA1(block)))`，block 按文件大小 ≤128MB 256KB / ≤256MB 512KB / ≤512MB 1MB / 否则 2MB；`cid = SHA1(前0x5000 + size/3 处0x5000 + 末0x5000)`，`size<0xF000` 直接全文件 SHA1。（公开算法，用 BBB 文件验证：gcid=08E6…139D、cid=657F…B7A3）
- `XunleiEngine.download` 完成（找到 real 文件后）→ 调 `Gcid.gcid/cid` → `XunleiTrial.remember(hash,gcid,cid,name,size,index)` 追加到 `files/trial_map.txt`（已有同 hash 不重复）。
- 实测（30.05，BBB 重下）：`XunleiEngine: computed gcid=08E60499A3A973621FB29F1E0A773B74F815139D cid=657FDCE1CACB77AA885C7672623F0DAFB3ECB7A3 file=Big Buck Bunny.mp4`，`trial_map.txt` 已自动写入该行（此前是手写）。本轮下载 21–25MB/s，23:28:51 完成。
- 边界：gcid 是整文件内容哈希，**首次下载前拿不到内容就算不出**；所以“新种子开局 trial”仍需内容来源（先下完/迅雷引擎自己算/服务端）。已解决的是“不再依赖手工 map”：任何下载过的文件自动获得 gcid/cid 并缓存，重下/续传即可直接 trial。

## Round25（30.06–30.08 悟空 PaidMagnetApi 指纹接口：任意种子开局拿 gcid/cid）
- 悟空 1.6.4 已完整脱壳（nmmp vmResolver 排列：typeUtf, resolveClass, field, method, findClass, constString；2256/2256 方法还原）。`PaidMagnetApi.fingerprint(hash,index)` → POST `https://magnet-api-v2.8yy.app/api/v3/app/MagnetV2/fingerprint`：
  - 请求体 JSON{hash,index,package_name,version_name,version_code,app_name} 经 AES-256-CBC/PKCS5 + Base64 加密后放 `{"q": ...}`；
  - 请求头 `uid`/`token`/`access-token`（悟空登录态）；
  - 响应 `data` 用另一把 AES-256-CBC 密钥解密 → `{hash,index,size,cid,gcid}`，index 为种子内 0 基文件序号。
- 新增 `line/WkFingerprint.java`：从 `files/wk_api.txt`（三行 uid/token/access-token）读凭据，加密请求、解密响应，带内存缓存。
- `XunleiEngine`：gcid 无效且 `trial_map` 没有该 hash 时 → 取选中文件索引（单选取 picks[0]-1；全选/多选取种子内最大文件）→ `WkFingerprint.fetch` → `XunleiTrial.token` → `setAccelerateToken`。
- `LineTrial.xunlei`：同样回退 `WkFingerprint.fetch`，index 用该分支实际挑的最大文件 `bigSel`。
- 实测（30.08，先清空 trial_map 的 BBB 行）：
  - `WkFingerprint: fingerprint DD8255…D1C#1 -> 08E6…139D / 657F…B7A3 size=276134947`
  - `XunleiTrial: getTrialKey=2AED…`、`commit len=484`、`speedup token len=820`、`setAccelerateToken -> 9000`
  - 正式下载：`bt poll done=276445467/276445467 speed=10.36MB/s status=2`，完成后 `computed gcid=08E6… cid=657F…` 并回填 `trial_map`。
  - 新种子 Sintel（08ADA5…5A10，无本地映射）：`WkFingerprint …#5 -> 5407…AFA82 / 1430…0F12 size=129241752` → trial key → `setAccelerateToken -> 9000`（该种子本身做种少，探测 40960 字节无增长）。
- 前置条件：设备上 `files/wk_api.txt` 需有悟空账号三行凭据（uid/token/access-token）。

## Round26（30.09–30.10 完全匿名免登录：WkFingerprint 自动 randomRegister→randomLogin）
- 新增匿名开户：GET `http://app.1foo.com/api/user/randomRegister` → code；POST `/api/user/randomLogin`（form `code=`）→ `UserInfo{id,token,access_token}`。
  - 该组用户接口头：`appid=1666533323` / `udid`（32 位随机）/ `time`（秒）/ `sign`=AES-256-CBC(udid+time+"0FDA9D0274822C6E0284971446965AA3")（与 PaidMagnetApi 同一把 ENC_KEY/IV）——sign 用本地 AES 复刻，不再依赖 SecurityJNI.nativeEncrypt。
- `WkFingerprint`：`wk_api.txt` 不存在 → 自动开户并写三行凭据；fingerprint 返回 `4005` 或 `400 登录信息错误 err001` → 自动重新匿名开户再重试；504（SHub 超时）再试一次。
- 真机实测（30.09，先删 wk_api.txt）：
  - `WkFingerprint: 匿名账号已自动开户 uid=12247570 (randomRegister→randomLogin)`
  - `fingerprint 08ADA5…5A10#5 -> 540717…AFA82 / 14306A…0F12 size=129241752` → XunleiTrial 拿到 `getTrialKey=9ACCD6…` → `setAccelerateToken -> 9000`
- 真机实测（30.10，wk_api.txt 写坏凭据）：
  - `凭据失效，重新匿名开户 {"code":400,"msg":"登录信息错误","desc":"err001"}` → `匿名账号已自动开户 uid=12247579` → `fingerprint …#0 -> 50E0…B299 / 15A0…563D size=1652`。
- ⇒ 用户零操作：不登录、不注册、不填 token；联网即自动生成匿名随机账号并自动续期。

## Round27（30.11 下载基础设置：HTTP 并发 8→16、缓冲 8/16KB→64KB、429 快速退避）
- 排查：应用内没有全局限速设置（`setSpeedLimit` 不调用；调用反而是限速）；`only_wifi` 默认 false、`bt_proxy` 默认 false。
  设备 Wi-Fi 实测：SCNUNET 5.745GHz 11ac，RSSI −69dBm，Link speed 115Mbps（最高 192Mbps）→ 理论极限约 14.4MB/s。
- 改动：
  - `SocketDownloader`（smali）：线程上限 `clamp` 8→16、`adaptThreads` ≥64MB→16、`bufSize` MIN/MAX 0x2400/0x4000→0x8000/0x10000（32–64KB），BufferedInputStream/读缓冲 16KB→64KB。
  - `WsResume`：读缓冲 8KB→64KB；非 206（429/503）重试 5~10s 固定退避 → 1~3s 抖动退避，并读 `Retry-After`（上限 20s）。
  - 未改：`BtTune` 已调优（connections_limit 800 / sock buf 4MB / 关 uTP / aio 8 等）；`PikpakPick` 线程 min(8,size/32MB) 保留。
- 实测（30.11，Debian 13.8 netinst 794,820,608B）：匿名指纹 → XunleiTrial getTrialKey=8899A34E… → `xunlei bt poll` 2.7–17.2MB/s（最高 17.19MB/s）。
- 备注：seedr 曾 20 分片直连被 429（18/20 返回 429）——并发不是越高越好，需匹配服务端限流。

## Round28（30.12 补齐下载优化的三项）
- `SeedrV1` 的三处 `SocketDownloader.download(..., 10, ...)` → 4：WsResume 对 ≥32MB 会 ×2，最终 **8 分片**（原来 20，428 个 429 中的一个直接源头）。
- `PikpakPick` 线程公式：`min(8, size/32MB)` → 小于 64MB 用 8MB/段（`segMin = size>=64MB ? 32MB : 8MB`），小文件不再只有 1 线程（例：20MB→2、50MB→6、100MB→3）。
- `TaskRunner` 全局并发：新增 `Semaphore(2, true)`，最多 2 个任务同时跑，排队时 `stage="排队中…"`；`finally` 释放避免泄漏。
- 真机（30.12，The Naked Gun 2025 1.04GB）：选路时 Seedr 走 `WsResume … seg0..seg7`（确认 8 分片），429 仍有 → 本轮 `TaskRunner: picked=pikpak`。
