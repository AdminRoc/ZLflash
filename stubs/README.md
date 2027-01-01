# stubs — 小型兼容桩

这些是 ZLflash 在运行过程中替换部分官方技能/精灵/分析/加载资源时用到的小型 SWF 桩。

| 目录 | 入口类 | 输出文件 | 用途 |
|---|---|---|---|
| `analytics/` | `StubRoot.as` | `StubAnalytics.swf` | 屏蔽不兼容的分析上报依赖 |
| `mcloader/` | `MCLoaderStubRoot.as` | `StubMCLoader.swf` | 在 AIR 环境下提供兼容的模块加载入口 |
| `blankpet/` | `pet.as` | `BlankPet.swf` | “精灵透明”选项使用的最小精灵影片 |
| `blankskill/` | `skill.as` | `BlankSkill.swf` | “技能透明”选项使用的最小技能影片 |

仓库已在 `app/assets/stubs/` 提供可直接打包的预编译桩；修改桩源码后用下面命令重建：

```powershell
powershell -ExecutionPolicy Bypass -File .\tools\compile-stubs.ps1 -AirSdk <AIR_SDK>
```

输出在 `build/stubs/`。这些桩是项目自己的小型兼容资产，不包含官方美术或游戏逻辑。`stubs/mcloader/` 的兼容思路与官方加载器相关，其权利边界见根目录 `NOTICE.md`。
