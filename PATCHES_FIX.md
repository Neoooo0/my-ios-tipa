# 符号兼容与崩溃防护改造清单（由 apply_fix_patch.py 生成）

基线：`Erosion-CN-iOS16-Final`（106/106 校验通过）。

| 编号 | 文件 | 改动 |
| :--- | :--- | :--- |
| BASE | `-` | 从 Final 树原样复制 130 个文件 |
| F1 | `Erosion/UI/Compat/iOS16SymbolCompat.swift` | 新增 safeSymbol 运行时符号解析、iOS16RuntimeTuning、崩溃日志捕获 |
| F2 | `（20 个 Swift 文件）` | 把 70 处高风险 SF Symbols 字面量包上 safeSymbol() |
| F3 | `Erosion/UI/Lists/HeaderLabel.swift` | 变量符号走 safeSymbol 兜底（2 处） |
| F3 | `Erosion/UI/Alerts/CompactAlert.swift` | 变量符号走 safeSymbol 兜底（1 处） |
| F3 | `Erosion/UI/Alerts/PlainAlert.swift` | 变量符号走 safeSymbol 兜底（1 处） |
| F3 | `Erosion/UI/Interactions/ButtonLabel.swift` | 变量符号走 safeSymbol 兜底（1 处） |
| F3 | `Erosion/UI/Interactions/PlainToggle.swift` | 变量符号走 safeSymbol 兜底（1 处） |
| F3 | `Erosion/App/InfoSheet.swift` | 变量符号走 safeSymbol 兜底（1 处） |
| F3 | `Erosion/Tweaks/AppBackup/APFSVaultGuideSheet.swift` | 变量符号走 safeSymbol 兜底（2 处） |
| F4 | `Erosion/ErosionApp.swift` | 启动时安装 iOS 16 运行时调谐与崩溃日志捕获 |
| F5 | `Erosion/Helpers/Functions/FSHandlers.swift` | getContainerPath 无沙盒直通枚举，跳过全盘 inode 发现 |
| F6 | `Erosion/Tweaks/CacheCleaner/CacheCleanerView.swift` | 缓存扫描循环加 autoreleasepool 降低内存峰值（前半） |
| F6 | `Erosion/Tweaks/CacheCleaner/CacheCleanerView.swift` | 缓存扫描循环加 autoreleasepool 降低内存峰值（后半，含缩进整理） |

## 严格保留

- 12 类用户点名功能的业务逻辑一字未改；
- `Erosion-TS.entitlements`、`.github/workflows/build.yml`、`pbxproj`、
  `worse_query.m`、`CSStoreEngine.swift`、`UnsandboxedContainerAccess.swift` 未改；
- 广告识别/锁死/占位符/恢复读写、分流规则、诊断、文件浏览逻辑未改；
- iOS 26/27 上 `safeSymbol` 原样返回已存在符号，界面与原版一致。
