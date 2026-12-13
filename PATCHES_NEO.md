# v8 界面品牌全量清理清单（由 apply_neo_patch.py 生成）

基线：`Erosion-CN-iOS16-Rebrand`（84/84 校验通过）。

用户反馈：主页还有 Erosion → 把**所有运行时可见品牌字样**改成 neo。

| 编号 | 文件 | 改动 |
| :--- | :--- | :--- |
| C0 | `-` | 复制 136 文件；改写 55 个文本文件共 172 处品牌字样；重命名 2 个 Swift 文件 |
| C1 | `com.neo.noad/` | 运行时文本（Swift/ObjC/C/xcstrings）大写 Erosion 零残留 |
| C2 | `com.neo.noad/` | 4 个小写功能占位符逐字保留（广告锁死方式不变） |
| C3 | `com.neo.noad/NeoApp.swift, NeoManager.swift` | 两个 Swift 文件已改名；pbxproj 为同步根组，无需改引用 |

## 替换口径

| 旧 | 新 | 说明 |
| :--- | :--- | :--- |
| `Erosion-CN` | `neo` | 上游项目名文案 |
| `ErosionManager` | `NeoManager` | 代码类型名（保持 PascalCase） |
| `ErosionApp` | `NeoApp` | `@main` 类型名 |
| 其余 `Erosion` | `neo` | 导航标题、日志抬头、UI 文案、导出文件名、NSError domain、注释、本地化键与值 |

主页具体变化：`.navigationTitle("Erosion")` → `.navigationTitle("neo")`；
`[*] Erosion v1.0.8 ...` → `[*] neo v1.0.8 ...`；「切勿卸载 Erosion」→「切勿卸载 neo」。

`Localizable.xcstrings` 的键与本地化值**同步改写**，保证 `L()` 仍能命中。

## 严格保留

- 小写功能占位符 `.erosion_adlock` / `.erosion_factory_vault` / `.erosion_pre_restore_bak` /`.erosion_upload_`：
  大小写敏感替换不触及它们，广告锁死与暂存舱行为与原版逐字一致；
- `ErosionCrash.log` 已改名为 `neoCrash.log`、抬头改为 `===== neo crash =====`（读写两端同改）；
- 导出文件名 `Erosion-AppleIntelligence-CN.*`、`Erosion_VoiceMemos_`、`Erosion_PowerTelemetry_`、
  `SafariBookmarks_Erosion.*`、`Erosion-Log-*` 全部改为 neo 前缀（读写两端同改）；
- Bundle ID / App Group / entitlements / pbxproj / workflow / apps.json / ipabuild.sh 未改；
- 桌面显示名仍 `neo去广告`；科技感图标、两页布局、12 类功能、v1–v7 全部修复未改；
- 上游历史文档（README/CHANGELOG/USAGE_GUIDE 等）与 `Kianuni/Erosion-CN` 链接保留：
  它们描述的是另一个项目，改了会破坏链接与变更记录。
