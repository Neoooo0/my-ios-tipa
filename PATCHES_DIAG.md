# v3 崩溃栈捕获与面包屑改造清单（由 apply_diag_patch.py 生成）

基线：`Erosion-CN-iOS16-Fix`（57/57 校验通过）。

目标：把 v2 只能报 `reason: SIGSEGV` 的盲区，升级为带**崩溃位置 + 原生调用栈地址 + 符号化结果**的诊断能力。

| 编号 | 文件 | 改动 |
| :--- | :--- | :--- |
| BASE | `-` | 从 Fix 树原样复制 132 个文件 |
| D1 | `Erosion/UI/Compat/iOS16CrashReporter.swift` | 新增 sigaltstack + sigaction 崩溃捕获：帧地址 hex + 面包屑 + 启动符号化（信号上下文只用 open/write/_exit） |
| D2 | `Erosion/UI/Compat/iOS16SymbolCompat.swift` | 启动顺序改为先装捕获器，日志上限 4000→12000，追加符号化报告 |
| D2 | `Erosion/UI/Compat/iOS16SymbolCompat.swift` | 删除 v2 信号上下文里的 ObjC 调用，ObjC 异常改走安全通道 |
| D3 | `Erosion/ContentView.swift` | 页面入口面包屑 page:home |
| D3 | `Erosion/Tweaks/TweaksView.swift` | 页面入口面包屑 page:tweaks |
| D3 | `Erosion/Tweaks/CacheCleaner/CacheCleanerView.swift` | 页面入口面包屑 page:cache-cleaner |
| D3 | `Erosion/Tweaks/CacheCleaner/AdCacheBlockerView.swift` | 页面入口面包屑 page:ad-blocker |
| D3 | `Erosion/Tweaks/AppBackup/AppDataBackupView.swift` | 页面入口面包屑 page:app-backup |
| D3 | `Erosion/FileManager/FMRootView.swift` | 页面入口面包屑 page:file-browser |
| D4 | `Erosion/Tweaks/CacheCleaner/CacheCleanerView.swift` | 操作入口面包屑 op:cache-scan |
| D4 | `Erosion/Tweaks/CacheCleaner/CacheCleanerView.swift` | 操作入口面包屑 op:cache-clean-batch |
| D4 | `Erosion/Tweaks/CrossContainer/AppGroupHubView.swift` | 操作入口面包屑 op:rule-export |

## 严格保留

- 12 类点名功能业务逻辑未改，仅在每个入口加一行 `CrashBreadcrumb.mark(...)`；
- `Erosion-TS.entitlements`、`.github/workflows/build.yml`、`pbxproj`、
  `worse_query.m`、`CSStoreEngine.swift`、`UnsandboxedContainerAccess.swift` 未改；
- iOS 26/27 上只多出几个轻量标记调用，界面无变化。
