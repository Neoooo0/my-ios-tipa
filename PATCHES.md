# 改造补丁清单（由 apply_ios16_patch.py 生成）

基线：原仓库 `Kianuni/Erosion-CN` v1.0.8，**功能语义零改动**。

| 编号 | 文件 | 改动 |
| :--- | :--- | :--- |
| BASE | `-` | 从 /data/workspace/Erosion-CN 原样复制 123 个文件（排除 .git/build/*.ipa，不保留元数据） |
| P1 | `Erosion.xcodeproj/project.pbxproj` | IPHONEOS_DEPLOYMENT_TARGET 26.0 -> 16.0 x2 |
| P2 | `Erosion/App/ButtonStyles.swift` | #available(iOS 19.0) -> (iOS 26.0) x2 |
| P2 | `Erosion/Helpers/App/Extensions.swift` | #available(iOS 19.0) -> (iOS 26.0) x2 |
| P2 | `Erosion/Tweaks/ConfigView.swift` | #available(iOS 19.0) -> (iOS 26.0) x1 |
| P2 | `Erosion/UI/Interactions/ToolbarLabel.swift` | #available(iOS 19.0) -> (iOS 26.0) x1 |
| P2 | `Erosion/UI/Lists/HeaderLabel.swift` | #available(iOS 19.0) -> (iOS 26.0) x1 |
| P2 | `Erosion/UI/Lists/SectionPlatter.swift` | #available(iOS 19.0) -> (iOS 26.0) x2 |
| P2 | `Erosion/UI/Lists/TerminalPlatter.swift` | #available(iOS 19.0) -> (iOS 26.0) x1 |
| P2 | `Erosion/UI/Settings/AppInfoCell.swift` | #available(iOS 19.0) -> (iOS 26.0) x1 |
| P2 | `Erosion/UI/Settings/LinkCreditCell.swift` | #available(iOS 19.0) -> (iOS 26.0) x2 |
| P3 | `Erosion/Tweaks/Keypads/KeypadView.swift` | .glassEffect(.clear, in: .circle) x1 |
| P3 | `Erosion/Tweaks/Keypads/KeypadView.swift` | .glassEffect(.clear.interactive(), in: .circle) x1 |
| P3 | `Erosion/Tweaks/Keypads/KeypadView.swift` | .glassEffect(.clear.tint(isConfirm ? Color.accentCol x1 |
| P4 | `Erosion/FileManager/Browser/FileBrowserView.swift` | ContentUnavailableView 2 处包入 #available(iOS 17.0)，else 用兼容视图（iOS 26 分支原样） |
| P5 | `Erosion/FileManager/Browser/FileBrowserView.swift` | onChange 改为 iOS 14 单参数重载：双参数 x2，零参数 x4 |
| P5 | `Erosion/FileManager/Tools/FolderAnalysisSheet.swift` | onChange 改为 iOS 14 单参数重载：双参数 x1 |
| P5 | `Erosion/FileManager/Viewers/Plist/ModifyItemPage.swift` | onChange 改为 iOS 14 单参数重载：双参数 x1 |
| P5 | `Erosion/Tweaks/AppBackup/APFSStagingSheet.swift` | onChange 改为 iOS 14 单参数重载：零参数 x2 |
| P5 | `Erosion/Tweaks/AppBackup/AppDataBackupView.swift` | onChange 改为 iOS 14 单参数重载：零参数 x1 |
| P5 | `Erosion/Tweaks/CacheCleaner/AdCacheBlockerView.swift` | onChange 改为 iOS 14 单参数重载：双参数 x1 |
| P5 | `Erosion/Tweaks/CacheCleaner/CacheCleanerView.swift` | onChange 改为 iOS 14 单参数重载：零参数 x1 |
| P5 | `Erosion/Tweaks/Keypads/KeypadView.swift` | onChange 改为 iOS 14 单参数重载：双参数 x1 |
| P5 | `Erosion/Tweaks/MobileGestalt/GestaltView.swift` | onChange 改为 iOS 14 单参数重载：带括号双参 x1 |
| P5 | `Erosion/Tweaks/PosterBoard/PosterBoardView.swift` | onChange 改为 iOS 14 单参数重载：双参数 x1 |
| P6 | `Erosion/UI/Compat/iOS16Compat.swift` | 新增兼容层：glassCircleClear / glassCircleTinted / LegacySearchEmptyState / LegacyFolderEmptyState |
| P7 | `Erosion/Assets.xcassets/AppIcon.appiconset` | 传统 AppIcon.appiconset 替代 Xcode 16+ Icon Composer 的 AppIcon.icon（iOS 16 不识别后者） |

## 不变项

- `Erosion/Tweaks/CacheCleaner/AdCacheBlockerView.swift` 的识别/锁死/恢复逻辑全部保留；
  唯一改动是 `.onChange(of: addMode) { _, _ in` → `{ _ in`（iOS 16 兼容语法，旧值未使用）。
- `worse_query.m` / `CSStoreEngine.swift` / `InfoViewer.swift` / 白名单 / 权限护栏未改。
- `ipabuild.sh`、`.github/workflows/build.yml`、`Erosion.entitlements` 未改。
