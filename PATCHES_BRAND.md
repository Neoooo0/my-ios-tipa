# v6 品牌与图标改造清单（由 apply_brand_patch.py 生成）

基线：`Erosion-CN-iOS16-Slim`（78/78 校验通过，两页布局）。

| 编号 | 文件 | 改动 |
| :--- | :--- | :--- |
| BASE | `-` | 从 Slim 树原样复制 134 个文件 |
| B1 | `Erosion.xcodeproj/project.pbxproj` | Debug + Release 两处显示名改为 neo去广告 |
| B1 | `Erosion/Info.plist` | Info.plist 同步写入 CFBundleDisplayName（双保险） |
| B2 | `Erosion/Assets.xcassets/AppIcon.appiconset/AppIcon-1024.png` | 1×1 占位图替换为 1024×1024 不透明科技感图标（深空蓝→靛蓝渐变 + 霓虹青禁止符号/芯片 + 电路网格 + 光晕） |
| B3 | `Erosion/ContentView.swift` | 删除主页「一键恢复原机出厂参数」按钮 |
| B3 | `Erosion/ContentView.swift` | 改写 footer，消除「恢复出厂/清空数据」误导 |
| B3 | `Erosion/ContentView.swift` | 删除 promptGlobalFactoryRestore() 整个函数（含其弹窗与重建缓存分支） |
| B4 | `Erosion/ErosionApp.swift` | 启动日志注明品牌与入口移除 |

## 严格保留

- 内部产物名 `Erosion.app`、`PRODUCT_BUNDLE_IDENTIFIER`、`Erosion.entitlements`、
  `Erosion-TS.entitlements`、App Group、`.github/workflows/build.yml` 全部未改
  （改名会破坏 TrollStore 无沙盒权限链与云打包脚本）；
- 底层 `mgExecuteFactoryRestore` / `mgExecuteCleanCacheRebuild` 实现保留：
  `GestaltView.mgRevert()`（MobileGestalt 页「恢复原厂」）仍依赖它；
- 12 类点名功能、v1–v5 的全部兼容/诊断/精简修复未改。
