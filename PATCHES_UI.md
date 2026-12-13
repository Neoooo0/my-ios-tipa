# 最终优化改造清单（由 apply_ui_patch.py 生成）

基线：`iOS16_TrollStore适配/Erosion-CN-iOS16-TS`（已通过 67/67 校验）。

| 编号 | 文件 | 改动 |
| :--- | :--- | :--- |
| BASE | `-` | 从 TrollStore 适配树原样复制 127 个文件 |
| U1 | `Erosion/UI/Compat/iOS16Appearance.swift` | 新增 iOS16 外观层：TabBar / NavBar appearance、状态色、卡片圆角常量 |
| U2 | `Erosion/ErosionApp.swift` | App 启动时调用 iOS16Appearance.configure()（仅新增一行） |
| U3 | `Erosion/UI/Compat/iOS16EnvironmentCard.swift` | 新增运行环境状态卡：系统版本 / 能力来源 / 容器数 / App Group / 限制提示 |
| U4 | `Erosion/ContentView.swift` | 主页顶部插入环境状态卡（原有 Section 一字未动） |
| U5 | `Erosion/Tweaks/TweaksView.swift` | 恢复 iOS16+TrollStore 下「MobileGestalt 修改」入口（原 iOS27 门控保留） |
| U6 | `.github/workflows/build.yml` | 替换为确定性 workflow：macos-26 / Xcode26 SDK、固定 TS entitlements、minos=16.0、原 Release 流程保留 |
| U7 | `.gitignore` | 合入交接给定的忽略项：derivedData/ .stage/ out/ *.tipa 等 |

## 功能保留（本轮零改动）

- 运行日志 `Erosion/App/LogView.swift` / `ErosionApp.swift` 的 pipe 读取链
- 缓存清理 `CacheCleanerView.swift`、开屏广告锁死 `AdCacheBlockerView.swift`（3373 行）
- MobileGestalt 修改 `GestaltView/Store/Helpers/MGCacheLayout/MGImageReader`
- 电池 `PowerTelemetryView.swift`、崩溃诊断 `CrashDiagnosticsView.swift` / `SQLiteSnapshotHelper.swift`
- 分流规则导出 `CrossContainer/AppGroupHubView.swift`
- 文件浏览 `FMRootView/FileBrowserView`、Plist `PlistViewer/Manager/ModifyItemPage`、
  chmod / ZIP / Wi-Fi 无线传输 `WiFiShareServer/WiFiShareSheet`
- `Erosion/Erosion-TS.entitlements`、`Erosion.xcodeproj/project.pbxproj`、
  `UnsandboxedContainerAccess.swift`、`WorseQuerySwift.swift`、`FSHandlers.swift`
