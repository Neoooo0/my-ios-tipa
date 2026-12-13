# v5 精简版改造清单（由 apply_slim_patch.py 生成）

基线：`Erosion-CN-iOS16-RootFix`（65/65 校验通过，已修 UISwitch 根因）。

**用户实测**：文件浏览页点进去空白；主页右上角设置点不进去。

| 编号 | 文件 | 改动 |
| :--- | :--- | :--- |
| BASE | `-` | 从 RootFix 树复制 132 个文件（排除 4 个待删文件） |
| S1 | `Erosion/ErosionApp.swift` | TabView 移除「文件浏览」第三页，仅保留主页(0)/功能修改(1) |
| S2 | `Erosion/ContentView.swift` | 移除 showSettings 状态及其后空白行 |
| S2 | `Erosion/ContentView.swift` | 移除右上角设置按钮与 sheet 入口 |
| S3 | `Erosion/App/SettingsView.swift` | 删除不可打开的设置页 |
| S4 | `Erosion/FileManager/FMRootView.swift` | 删除空白的文件浏览 Tab 页（含 GoToPathTarget / GoToPathSheet） |
| S5 | `Erosion/UI/Settings/AppInfoCell.swift, LinkCreditCell.swift` | 删除设置页专属、删除后零引用的两个 UI 文件 |
| S4 | `Erosion/FileManager/FSConstants.swift` | 原样迁出 FSPaths / FSURL 两个全局类型（10+ 文件依赖，必须保留） |
| S6 | `Erosion/ErosionApp.swift` | 启动日志注明精简版布局 |

## 严格保留

- 主页：运行环境卡、运行日志、注销设备、一键恢复原机出厂参数、漏洞封堵/暂存舱提示；
- 功能修改页：全部 12 类点名功能及其子页面（含被 push 的 `FileBrowserView` 详情页）；
- `FSPaths` / `FSURL`：被 10+ 文件依赖，原样迁至 `FSConstants.swift`；
- v1–v4 的符号兼容、运行调谐、崩溃栈捕获、面包屑、iOS16 安全开关全部保留；
- `Erosion-TS.entitlements`、`.github/workflows/build.yml`、`pbxproj`、
  `worse_query.m`、`CSStoreEngine.swift`、`UnsandboxedContainerAccess.swift`、
  `AdCacheBlockerView.swift` 未改。
