# 磁流 MagnetFlow

磁力聚合下载器——与 [MagnetScope](https://github.com)（磁迹搜索）配套的下载端：
**Scope 负责找，Flow 负责下**。九条线路并行探测、实测最快优先，贴 magnet 即下。

## 线路（9 条）

| 线路 | 类型 | 说明 |
|---|---|---|
| bt | P2P | libtorrent 2.0 DHT/PEX 直连 |
| webseed | HTTP | 种子内 http 源直拉 |
| p2sp | P2SP | 迅雷 hub 协议纯 Java 实现（见 p2sp-android 仓库） |
| xunlei | P2SP 引擎 | libxl_thunder_sdk.so 完整引擎（见 xunlei-sdk-android 仓库） |
| pikpak | 云离线 | 免费号 6GB/号，多号轮换 |
| terabox | 云离线 | 免费 1TB |
| torbox | 云离线 | 免费层 |
| seedr | 云离线 | free plan 2GB |
| cilizhai | 云离线 | 磁力宅 100GB |

## 核心特性

- **智能选路**：提交前 9 线并行探测（实测吞吐排序）→ 硬过滤（死种/容量/违规/账号）
  → 交给最快线路；失败自动换线（RetryWatch 看门狗）
- **文件选择**：磁力秒级解析（HTTP 缓存站/云端/ DHT 三路并行），
  悟空风格文件选择页，勾选后**全线路都支持只下选中文件**
  （含 libtorrent 优先级与迅雷 deselectBtSubTask 反射）
- **监测系统**：各云线账号池四态区分（有效/过期可续/临时风控/真死），
  token 过期自动刷新、真死自动补号注册
- **libtorrent 22 项调优**：详见 `poolsrc/com/coretools/magnet/BtTune.java`
  （禁 uTP、socket 缓冲 4MB、磁盘队列 32MB 等；实测 1.5MB/s → 25MB/s）
- **UI**：自绘矢量图标、雷达扫描 HUD（选路动画）、悟空文件格式图标

## 构建

```
bash scripts/build.sh      # javac + d8 → dexout/classes.dex
python3 scripts/splice.py  # 打进原 APK 壳
```

## 目录

- `poolsrc/`：主逻辑（Java 源码，本仓库自研部分）
- `smali/`：原始工程 smali（含 bt/BtSession、line/P2spEngine 等）
- `docs/ARCHITECTURE.md`：整体架构

## License

MIT
