# v7 全量重标识清单（由 apply_rebrand_patch.py 生成）

基线：`Erosion-CN-iOS16-Brand`（74/74 校验通过）。

目标：把 v6 中故意未动的**全部内部名字**统一为 `com.neo.noad`。

| 编号 | 文件 | 改动 |
| :--- | :--- | :--- |
| N0 | `-` | 复制 135 个文件，源码目录 Erosion→com.neo.noad，工程 Erosion.xcodeproj→com.neo.noad.xcodeproj，entitlements 文件名同步 |
| N1 | `com.neo.noad.xcodeproj/project.pbxproj` | Bundle ID×2、产物名/target 名/源码目录、工程注释与三条文件路径全部改为 com.neo.noad |
| N2 | `com.neo.noad/com.neo.noad.entitlements` | App Group → group.com.neo.noad.WQ |
| N2 | `com.neo.noad/com.neo.noad-TS.entitlements` | App Group → group.com.neo.noad.WQ |
| N2 | `com.neo.noad/com.neo.noad-TS.entitlements` | no-sandbox / platform-application / AppDataContainers 三件套逐项未变 |
| N3 | `com.neo.noad/Exploits/UnsandboxedContainerAccess.swift` | 1 处 com.jbdotparty.Erosion → com.neo.noad |
| N3 | `com.neo.noad/Exploits/WorseQuerySwift.swift` | 2 处 com.jbdotparty.Erosion → com.neo.noad |
| N3 | `com.neo.noad/FileManager/Sharing/WiFiShareServer.swift` | 1 处 com.jbdotparty.Erosion → com.neo.noad |
| N3 | `com.neo.noad/Tweaks/AppBackup/APFSStagingSheet.swift` | 3 处 com.jbdotparty.Erosion → com.neo.noad |
| N3 | `com.neo.noad/Tweaks/AppBackup/APFSStagingVault.swift` | 3 处 com.jbdotparty.Erosion → com.neo.noad |
| N3 | `com.neo.noad/Tweaks/AppBackup/AppDataBackupView.swift` | 1 处 com.jbdotparty.Erosion → com.neo.noad |
| N3 | `com.neo.noad/Tweaks/CacheCleaner/AdCacheBlockerView.swift` | 3 处 com.jbdotparty.Erosion → com.neo.noad |
| N3 | `com.neo.noad/Tweaks/CacheCleaner/CacheCleanerView.swift` | 2 处 com.jbdotparty.Erosion → com.neo.noad |
| N4 | `.github/workflows/build.yml` | ENT 路径指向新 entitlements；其余打包逻辑一字未改 |
| N4 | `.github/workflows/altstore-source.yml` | bundleIdentifier 断言同步 |
| N4 | `apps.json` | featuredApps 与 apps[0].bundleIdentifier → com.neo.noad（历史描述文案保留） |
| N4 | `scripts/update_altstore_source.py` | bundle_id 同步 |
| N4 | `ipabuild.sh` | 本地编译脚本 entitlements 路径同步（否则改目录后失效） |
| N5 | `com.neo.noad/ErosionApp.swift` | 启动日志注明新标识 |

## 名字对照

| 项 | 旧 | 新 |
| :--- | :--- | :--- |
| Bundle ID | `com.jbdotparty.Erosion` | `com.neo.noad` |
| App Group | `group.com.jbdotparty.Erosion.WQ` | `group.com.neo.noad.WQ` |
| target / scheme / 产物 | `Erosion` / `Erosion.app` | `com.neo.noad` / `com.neo.noad.app` |
| 主可执行文件 | `Erosion` | `com.neo.noad` |
| 源码目录 | `Erosion/` | `com.neo.noad/` |
| 工程目录 | `Erosion.xcodeproj/` | `com.neo.noad.xcodeproj/` |
| entitlements | `Erosion.entitlements` / `Erosion-TS.entitlements` | `com.neo.noad.entitlements` / `com.neo.noad-TS.entitlements` |

## 严格保留

- `CFBundleDisplayName` 仍为 `neo去广告`（v6 设定的桌面显示名；`com.neo.noad` 是标识格式而非展示名）；
- 桌面图标、两页布局、12 类点名功能、v1–v6 全部兼容/诊断/精简修复未改；
- workflow 除 `ENT` 路径与一处注释外一字未改；`ldid`/Payload/zip/Release 流程不变；
- 上游历史文档（README/CHANGELOG/PATCHES_*/Localizable.xcstrings）中的 Erosion 文案保留；
- `ErosionCrash.log`、`===== Erosion crash =====`、`[*] Erosion v...` 为数据文件名与日志抬头，非 App 标识。
