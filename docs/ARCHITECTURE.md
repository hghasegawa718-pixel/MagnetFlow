# 磁流 MagnetFlow 架构

```
┌────────────────────────── UI（NewUi）──────────────────────────┐
│ 传输页 / 账号池 / 线路 / 我的 · 文件选择页 · 雷达 HUD          │
└──────────────┬──────────────────────────┬─────────────────────┘
               │                          │
        ┌──────▼──────┐            ┌──────▼──────────┐
        │ MagnetPreview│           │ RouteSelector2  │ 九线并行探测
        │ 文件列表(3路)│           │ 硬过滤+实测排序 │
        └──────┬──────┘            └──────┬──────────┘
               │ 勾选文件                │ 选中线路
        ┌──────▼──────────────────────────▼──────────┐
        │            DownloadService                 │
        │  engineOf(line) → 下载 → RetryWatch 换线   │
        └──┬────┬────┬────┬────┬────┬────┬────┬───┬──┘
      bt │ ws │p2sp│xln │ pk │ tb │ tbx│ sdr│ clz│
         │    │    │    │    │    │    │    │    │
  libtorrent │  hub│ so │       云离线 API 引擎
  (BtSession)│  协议│ SDK│     (TokenStore 账号池)
             │     │    │
        ┌────▼─────▼────▼───────────────┐
        │ TaskStore：入库/去重/搬媒体库 │
        │ PoolMaint：账号体检/续期/补号 │
        └──────────────────────────────┘
```

## 关键机制（全部实测）

1. **选路**：probeAll 并行 9 线 → 硬过滤（死种/容量/违规/账号无效）→
   速度证据三层（实测 bps > 试提交耗时 > 历史中位吞吐）排序 → 最快线路。
2. **换线**：引擎 onError → RetryPlan.next → 重开 DownloadService；
   RetryWatch 看门狗兜底（100% 强制收尾、无进展超时换线）。
3. **文件选择**：Settings.selectedFiles() 全局透传；
   各引擎按线路能力实现（bt 优先级 / 云盘文件级 API / 迅雷 deselectBtSubTask /
   webseed+p2sp 无文件级 API 时选路剔除）。
4. **监测**：PoolMaint 每轮全量体检 → 四态 → 续期/补号；
   LineTrial 下载中 auth 失败就地 refresh 续期重试。
5. **libtorrent 调优**：BtTune 反射注入 22 项 settings_pack
   （每项独立容错、异步执行、失败静默回退）。
