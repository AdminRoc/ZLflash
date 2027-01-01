# vendor — 官方运行时资源说明

本目录只放说明，不随仓库分发官方资源。`vendor/stage/` 和 `vendor/official/` 已在 `.gitignore` 中忽略，请不要把官方二进制或配置提交到公开仓库。

## 构建 APK 时需要自备的文件

请从你有权使用的官方客户端副本或官方发布渠道获取，并确认符合当地法律和官方条款：

- `Login.swf`：官方登录组件；
- `UserInfoUI.swf`：官方个人信息界面；
- `config/dll.xml`、`config/seer.xml`、`config/Server.xml`：官方客户端配置；
- 运行时由官方服务器加载的 DLL 和游戏资源不需要放进仓库，也不建议放进源码仓库。

## 由本仓库编译的文件

- `Aseer.swf`：由 `app/src/aseer/App.as` 编译；
- `AseerFontRegistrar.swf`：由 `app/src/aseerfont/FontRegistrar.as` 编译；
- `Client.swf`：由 `client-loader/Client.as` 编译；
- `StubAnalytics.swf`、`StubMCLoader.swf`、`BlankPet.swf`、`BlankSkill.swf`：仓库已提供可直接使用的小型预编译桩，位于 `app/assets/stubs/`；也可用 `tools/compile-stubs.ps1` 重新编译。

`ZLflashRestart.ane` 和编译用的 `ZLflashRestart.swc` 是项目自带的重启扩展；预编译文件已放在 `app/libs/`，源码在 `ane/RestartApp/`。

`app/application.xml` 和 `app/icons/` 是应用清单和图标，可直接用于打包。

## 打包时的资源对应关系

打包 stage（例如 `vendor/stage/`）应包含：

```text
application.xml          ← 复制自 app/application.xml
Aseer.swf                ← 编译产物
AseerFontRegistrar.swf   ← 编译产物
Client.swf               ← 编译产物
Login.swf                ← 自行准备的官方文件
UserInfoUI.swf           ← 自行准备的官方文件
BlankPet.swf             ← app/assets/stubs/ 或 build/stubs/
BlankSkill.swf           ← app/assets/stubs/ 或 build/stubs/
StubAnalytics.swf        ← app/assets/stubs/ 或 build/stubs/
StubMCLoader.swf         ← app/assets/stubs/ 或 build/stubs/
config/                  ← 自行准备的官方配置
icons/                   ← 复制自 app/icons/
```

完整命令见 [docs/BUILD.md](../docs/BUILD.md)。
