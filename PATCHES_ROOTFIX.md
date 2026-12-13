# v4 根因修复清单（由 apply_rootfix_patch.py 生成）

基线：`Erosion-CN-iOS16-Diag`（69/69 校验通过）。

**证据**：8 份 `Erosion-2026-12-13-*.ips`，8 条调用栈逐字一致：
`pc=0` / `KERN_INVALID_ADDRESS at 0x0` / `usedImages[0]` 全零 → NULL 函数指针调用；
`UISwitch initWithFrame:` → `UISwitchModernVisualElement _invalidateOnOffImages` →
`UIImage _imageWithStylePresets:` → `CUIShapeEffectStack sharedCIContext` (dispatch_once) →
`CIContext` → `CI::GLContext::GLContext` → 跳转 NULL。

| 编号 | 文件 | 改动 |
| :--- | :--- | :--- |
| BASE | `-` | 从 Diag 树原样复制 134 个文件 |
| R1 | `Erosion/UI/Compat/iOS16SafeToggle.swift` | 新增 iOS16SwitchTrack 纯 SwiftUI 胶囊开关 + SafeToggle（iOS17+ 原样返回原生 Toggle） |
| R2 | `Erosion/UI/Interactions/PlainToggle.swift` | PlainToggle 在 iOS16 走自绘开关；iOS17+ 分支保留原 Toggle 逐字不变 |
| R3 | `Erosion/App/SettingsView.swift` | Toggle → SafeToggle: Toggle("应用修改后自动注销", isOn: $autoRespring) |
| R3 | `Erosion/FileManager/Browser/FileBrowserView.swift` | Toggle → SafeToggle: Toggle("隐藏修改日期", isOn: $hideDates) |
| R3 | `Erosion/FileManager/Browser/FileBrowserView.swift` | Toggle → SafeToggle: Toggle(
                    LocalizationManager.isEnglish ?  |
| R3 | `Erosion/FileManager/Browser/FileBrowserView.swift` | Toggle → SafeToggle: Toggle("等宽字体", isOn: $useMonospaced) |
| R3 | `Erosion/FileManager/Viewers/Plist/ModifyItemPage.swift` | Toggle → SafeToggle: Toggle(activeBinding.wrappedValue.boolVal ? L("开启 (True)") : |
| R3 | `Erosion/Tweaks/MobileGestalt/CustomKeyView.swift` | Toggle → SafeToggle: Toggle(cstkBoolValue ? L("开启 (True)") : L("关闭 (False)"), isO |
| R3 | `Erosion/Tweaks/MobileGestalt/CustomKeyView.swift` | Toggle → SafeToggle: Toggle(item.boolValue ? L("开启 (True)") : L("关闭 (False)"), is |
| R3 | `Erosion/Tweaks/MobileGestalt/GestaltView.swift` | Toggle → SafeToggle: Toggle("自定义机型名称", isOn: $mgEnableDeviceName) |
| R3 | `Erosion/Tweaks/MobileGestalt/GestaltView.swift` | Toggle → SafeToggle: Toggle("启用自定义键值功能", isOn: $showCustomKeys) |
| R3 | `Erosion/Tweaks/MobileGestalt/MGInspectorView.swift` | Toggle → SafeToggle: Toggle("仅显示与原厂备份不同的槽位", isOn: $filterModifiedOnly) |
| R4 | `Erosion/Tweaks/MobileGestalt/CustomKeyView.swift` | 含内嵌编辑 Button 的 Toggle 展开为平级 HStack，避免按钮嵌套 |
| R5 | `Erosion/UI/Compat/iOS16SymbolCompat.swift` | 启动日志注明已启用 iOS16 安全开关渲染 |

## 严格保留

- 12 类点名功能业务逻辑未改；所有开关仍是 `Binding<Bool>`；
- iOS 17+ 上 `SafeToggle` 原样返回 `Toggle`，`PlainToggle` 的 iOS17+ 分支与 v3 逐字一致；
- `Erosion-TS.entitlements`、`.github/workflows/build.yml`、`pbxproj`、
  `worse_query.m`、`CSStoreEngine.swift`、`UnsandboxedContainerAccess.swift` 未改；
- v1–v3 的符号兼容、运行调谐、崩溃栈捕获与面包屑全部保留。
