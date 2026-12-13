# TrollStore 适配改造清单（由 apply_trollstore_patch.py 生成）

基线：`iOS16适配/Erosion-CN-iOS16`（已通过 60/60 改造校验）。

| 编号 | 文件 | 改动 |
| :--- | :--- | :--- |
| BASE | `-` | 从 iOS16 适配树原样复制 124 个文件 |
| T1 | `Erosion/Exploits/UnsandboxedContainerAccess.swift` | 新增无沙盒容器访问层：运行时能力探测、直接枚举容器根、L2 自检日志 |
| T2 | `Erosion/Exploits/WorseQuerySwift.swift` | grantAccess 增加无沙盒直通分支（原 worse_query 分支完整保留） |
| T2 | `Erosion/Exploits/WorseQuerySwift.swift` | hasActiveAccess 无沙盒下返回 true（避免无谓的 release 调用） |
| T2 | `Erosion/Exploits/WorseQuerySwift.swift` | releaseAccess 无沙盒下 no-op（没有 sandbox extension handle） |
| T3 | `Erosion/Helpers/Functions/FSHandlers.swift` | getDirPaths 容器根直通枚举（非容器根仍走原 CSStore2/pathleak 逻辑） |
| T4 | `Erosion/Erosion-TS.entitlements` | 新增 TrollStore 专用 entitlements（no-sandbox / platform-application / AppDataContainers + 原 App Group） |

## 严格保留项

- `Erosion/Tweaks/CacheCleaner/AdCacheBlockerView.swift` **本轮零改动**；
  与原仓库相比仍只有上一轮那 2 行 `onChange` 语法差异。
- `worse_query.m` / `CSStoreResolver.m` / `CSStoreEngine.swift` /
  `InfoViewer.swift` / `Erosion.entitlements` / `ipabuild.sh` 全部字节不变。
- `WorseQuerySwift.swift` 的 iOS 26/27 `worse_query` 调用分支完整保留，仅在最前面加条件直通。
- 广告识别、锁死、占位符、0555/0444、恢复读写、白名单、自定义路径全部原样。
