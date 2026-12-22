# 磁流 MagnetFlow

磁力聚合下载器——与 [MagnetScope](https://github.com)（磁迹搜索）配套的下载端：
**Scope 负责找，Flow 负责下**。支持磁力预览、选文件和多线路探测。

**维护入口：[当前实现与验收](docs/CURRENT.md)** · [历史基线与排障](docs/ARCHITECTURE.md) · [任务与删除](docs/CURRENT.md#delete) · [构建与验证](docs/CURRENT.md#build)

## 线路（注册表 9 条；实际候选以本次探测为准）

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

- **智能选路**：并行探测、过滤、试提交和测速。`TaskRunner` 按当前任务本轮候选换线；旧服务兼容路径仍使用 `RetryWatch`。
- **文件选择**：缓存、云端和 DHT 竞速解析。每个新任务持有独立选择快照；详见[线路与多文件](docs/CURRENT.md#routes)。
- **监测系统**：各云线账号池四态区分（有效/过期可续/临时风控/真死），
  token 过期自动刷新、真死自动补号注册
- **libtorrent 22 项调优**：详见 `poolsrc/com/coretools/magnet/BtTune.java`
  （禁 uTP、socket 缓冲 4MB、磁盘队列 32MB 等；实测 1.5MB/s → 25MB/s）
- **UI**：自绘矢量图标、雷达扫描 HUD（选路动画）、悟空文件格式图标

## 构建

```bash
bash scripts/check-local.sh --test-only  # 所有纯 JVM 测试；需 JDK 17 与 org.json
bash scripts/check-local.sh              # 另编译当前仓库 Java 和 DEX，不安装
```

完整打包使用当前仓库源码和外部工具、APK 壳与原生依赖。`bash deploy.sh package` 不安装，安装是独立步骤。先读[构建说明](docs/CURRENT.md#build)。

## 目录

- `poolsrc/`：主逻辑（Java 源码，本仓库自研部分）
- `smali/`：原始工程 smali（含 bt/BtSession、line/P2spEngine 等）
- `docs/CURRENT.md`：当前重构、验证命令和遗留问题
- `docs/ARCHITECTURE.md`：重构前的架构与历史排障手册

## License

MIT
