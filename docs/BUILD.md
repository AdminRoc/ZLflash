# 开发与构建

本仓库可以编译 ZLflash 自己的封装、兼容加载器和兼容桩。官方客户端资源（登录组件、个人信息 UI、配置、DLL 等）**不随仓库分发**，需要自行准备；因此“只 clone 仓库”不能直接产出完整 APK，这是有意的版权边界。

## 1. 环境要求

- Windows 10/11（PowerShell 5.1 或 PowerShell 7+）；
- JDK 17–21（建议 JDK 21）；
- Adobe AIR SDK **51.4 或更新**（本项目使用 AIR SDK 51.4 / HARMAN AIR SDK 51.4；其他版本请自行验证 `amxmlc`/`adt` 兼容性）；
- Android SDK，包含 `platforms`、`build-tools`（用于打包和 `apksigner`/`aapt2` 校验）；
- 在手机上安装 F-Droid 之外来源的 APK 时，需要允许“安装未知来源应用”。本项目不要求 root。

本仓库已验证的自有代码编译环境：

```text
Windows PowerShell 5.1 / PowerShell 7
JDK 21.0.12
Adobe AIR SDK 51.4 (amxmlc / adt)
Android build-tools 35.0.0
```

## 2. 目录与资源

```text
app/                    封装源码、字体、应用清单、图标、ANE 依赖
app/src/aseer/          App.as 等 ActionScript
app/src/aseerfont/      FontRegistrar.as
app/libs/               ZLflashRestart.ane / .swc（预编译重启扩展）
app/assets/stubs/       四个小型兼容桩（预编译）
client-loader/          官方 Air 兼容加载器源码
stubs/                  四个兼容桩的源码
ane/RestartApp/         重启扩展源码
vendor/                 官方资源说明，不包含官方资源
docs/                   使用说明、验证记录、截图、本文件
tools/                  编译与仓库检查脚本
```

## 3. 编译自有代码

打开 PowerShell，设置好 `JAVA_HOME`，执行：

```powershell
powershell -ExecutionPolicy Bypass -File .\tools\compile-core.ps1 -AirSdk "C:\path\to\airsdk514"
```

脚本会生成：

```text
build/Aseer.swf
build/AseerFontRegistrar.swf
build/Client.swf
```

编译日志保存在 `build/compile-*.log`。

可选：从源码重建兼容桩，输出到 `build/stubs/`：

```powershell
powershell -ExecutionPolicy Bypass -File .\tools\compile-stubs.ps1 -AirSdk "C:\path\to\airsdk514"
```

仓库 `app/assets/stubs/` 已包含已知可用的预编译桩；除非修改了 `stubs/` 源码，一般无需重建。

> `tools/compile-core.ps1` 只编译自有代码；不会下载官方 SWF/DLL，也不会使用签名密钥。  
> 如果 `amxmlc` 报找不到 `AseerCJK.ttf`，确认 `app/src/aseer/AseerCJK.ttf` 存在且没有在 Git 克隆时被过滤。

## 4. 准备官方运行时资源

按照 [vendor/README.md](../vendor/README.md)，自行准备你有权使用的：

- `Login.swf`
- `UserInfoUI.swf`
- `config/dll.xml`、`config/seer.xml`、`config/Server.xml`

这些文件不在仓库中，也不应提交到公开仓库。可以把它们放在 `vendor/official/`（已在 `.gitignore` 忽略）或任意本地目录。

## 5. 组装打包 stage

以下路径按仓库根目录执行；把 `<official>` 替换成你的官方资源目录：

```powershell
$repo = (Get-Location).Path
$stage = Join-Path $repo "vendor\stage"
$official = "C:\path\to\official-resources"
$airSdk = "C:\path\to\airsdk514"

New-Item -ItemType Directory -Force -Path $stage, "$stage\config", "$stage\icons" | Out-Null
Copy-Item "$repo\app\application.xml" $stage -Force
Copy-Item "$repo\build\Aseer.swf", "$repo\build\AseerFontRegistrar.swf", "$repo\build\Client.swf" $stage -Force
Copy-Item "$repo\app\assets\stubs\*.swf" $stage -Force
Copy-Item "$repo\app\icons\*" "$stage\icons" -Force
Copy-Item "$repo\app\application.xml" "$stage\application.xml" -Force

# 以下是官方文件，请只复制你有权使用的副本
Copy-Item "$official\Login.swf" $stage -Force
Copy-Item "$official\UserInfoUI.swf" $stage -Force
Copy-Item "$official\config\*" "$stage\config" -Force
```

最终 stage 应包含：

```text
application.xml
Aseer.swf
AseerFontRegistrar.swf
Client.swf
Login.swf
UserInfoUI.swf
BlankPet.swf
BlankSkill.swf
StubAnalytics.swf
StubMCLoader.swf
config/
icons/
```

`application.xml` 中的版本号、权限和扩展声明应与源码一致。发布新版本前，要同时修改：

- `app/src/aseer/App.as` 中的 `APP_VERSION`
- `app/application.xml` 中的 `<versionNumber>`
- `CHANGELOG.md` 和文档中的版本说明

## 6. 打包与签名

使用你自己的签名密钥。项目不提供、不收集任何密钥或口令；不要把 `*.keystore`、口令、Token 提交到仓库或 CI 日志。

示例（占位符请替换；不要在共享终端/CI 日志中留下真实口令）：

```powershell
$out = "build\ZLflash-1.0.12.apk"
& "$airSdk\bin\adt.bat" -package `
  -target apk-captive-runtime `
  -arch all `
  -storetype pkcs12 `
  -keystore "<path-to-your-keystore>" `
  -storepass "<store-password>" `
  -alias "<your-alias>" `
  -keypass "<key-password>" `
  $out `
  "$stage\application.xml" `
  -platformsdk "<path-to-Android-SDK>" `
  -extdir "$repo\app\libs" `
  -C $stage `
  Aseer.swf AseerFontRegistrar.swf UserInfoUI.swf BlankPet.swf BlankSkill.swf `
  Client.swf Login.swf StubAnalytics.swf StubMCLoader.swf config icons
```

- 预编译的 `app/libs/ZLflashRestart.ane` 已包含四个 Android ABI 的重启扩展，并带有配套的 `ZLflashRestart.swc` 供 `amxmlc` 链接。
- 如果重新构建 ANE，请参考 `ane/RestartApp/` 的清单与源码，使用 `adt -package -target ane`；一般贡献者使用预编译文件即可。
- 正式发布应使用稳定签名证书，避免每次发版都换证书导致用户无法覆盖安装。

## 7. 校验

打包后的基本核对：

```powershell
& "<android-sdk>\build-tools\35.0.0\apksigner.bat" verify --verbose --print-certs $out
& "<android-sdk>\build-tools\35.0.0\aapt2.exe" dump badging $out
```

至少确认：

- `versionCode` / `versionName` 与 `application.xml` 一致；
- 签名证书与上一次正式分发包一致；
- `debuggable=false`；
- 四个 ABI 的 native 库都在包内；
- APK 里有 `Aseer.swf`、`Client.swf`、`AseerFontRegistrar.swf`、`UserInfoUI.swf` 及四个 stub；
- `Python tools/check_repo.py` 通过。

## 8. 发布流程

1. 在 `App.as`、`application.xml` 更新版本号，补充 `CHANGELOG.md`。
2. 编译并在一台 Android 模拟器或真机上完成登录、加载、个人信息、称号、试衣间和一场真实战斗的回归。
3. 运行 `python tools/check_repo.py`。
4. 提交代码并创建标签（如 `v1.0.12`）。
5. 在 GitHub Releases 上传 APK、更新说明；发布说明中不要包含账号信息、签名口令或完整原始日志。
6. 校验 APK 的 SHA-256 并写入发布说明；旧版本 APK 不要覆盖。

## 9. 常见问题

| 现象 | 检查 |
|---|---|
| `amxmlc.bat` 找不到 | 确认 `-AirSdk` 指向有 `bin\amxmlc.bat` 的 AIR SDK 根目录 |
| 编译时报 Java 版本 | 设置 `JAVA_HOME` 到 JDK 17–21 |
| 编译报找不到字体 | 确认 `app/src/aseer/AseerCJK.ttf` 存在（仓库内为 Noto Sans SC，OFL 1.1） |
| 打包提示缺少 `Login.swf` 等 | 官方资源不在仓库，需要按 `vendor/README.md` 自备 |
| 安装提示签名不一致 | 使用与旧包相同的签名证书，或卸载旧包后安装 |
| 安装后闪退/黑屏 | 看顶部是否有加载提示；收集阶段文字和设备信息后再开 Issue，不要贴账号信息 |
| `python tools/check_repo.py` 失败 | 按输出删掉密钥、APK、官方二进制或测试钩子；不要把被禁文件加入白名单 |

## 10. 与官方客户端的边界

构建一个完整 APK 需要官方运行时资源，但本仓库不提供这些资源，也不提供绕过官方服务器、账号安全或付费服务的实现。项目能做的是在本地 Android 环境中改善兼容性和触摸体验；官方服务器维护、账号状态、活动关闭或网络故障仍需等待官方恢复。
