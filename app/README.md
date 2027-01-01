# app — Android AIR 封装

这里放 ZLflash 自己的 ActionScript 3 封装代码。

## 源码

- `src/aseer/App.as`：主入口、登录流程、加载恢复、引导触摸修复、HUD、助手和字体处理；
- `src/aseer/LoginView.as`：自有登录界面；
- `src/aseer/FeatureMenu.as`：悬浮“游戏助手”；
- `src/aseer/BattleAnimationGuard.as`：战斗动画兼容看门狗；
- `src/aseer/LoadRecoveryNotice.as`：加载恢复提示；
- `src/aseer/VirtualKeyboard.as`、`NoticeDialog.as`、`AppLog.as`、`MD5.as`、`AseerFonts.as`；
- `src/aseerfont/FontRegistrar.as`：把已嵌入字体注册到目标应用域的轻量引导；
- `application.xml`：AIR 应用清单；
- `icons/`：应用图标；
- `libs/ZLflashRestart.ane`、`libs/ZLflashRestart.swc`：项目自带的重启扩展预编译文件；
- `assets/stubs/`：四个小型兼容桩（技能透明/加载兼容用）。

## 字体

`src/aseer/AseerCJK.ttf` 实际为 **Noto Sans SC**，为兼容旧 AIR 嵌入方式重命名为 `AseerCJK.ttf` 并映射为 `AseerCJK` 字体名。该字体适用 SIL Open Font License 1.1，许可证在 `LICENSES/OFL-NotoSansSC.txt`。如果替换字体，请同时保留对应授权文件。

## 不包含的内容

本目录不包含官方 `Login.swf`、`UserInfoUI.swf`、游戏 DLL 或官方配置。构建时需要自行准备，放置方式见 `vendor/README.md`。

## 调试与测试

正式源码中不包含发包探针、故障注入、UI dump 或自动触发引导等测试钩子。需要排查兼容问题时，请使用单独的分析构建，并在提交前移除测试钩子和敏感日志。
