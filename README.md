# 赛尔号手机版 Flash 登录器

[English](README.en.md) · [下载最新版](../../releases/latest) · [使用说明](docs/使用说明.md) · [构建说明](docs/BUILD.md)

**ZLflash** 是一个非官方的 Android AIR 封装项目，用触摸操作运行赛尔号大陆服网页版客户端，并补齐移动端的字体、点击、加载恢复和战斗动画兼容。

> 这是个人自制、非营利的社区项目，不是淘米官方应用。游戏画面、文本、角色与素材版权归原权利人所有。  
> 本软件完全免费，如遇到收费说明请勿付费。

![状态](https://img.shields.io/badge/status-community%20maintained-blue)
![版本](https://img.shields.io/badge/version-1.0.12-success)
![许可](https://img.shields.io/badge/license-MIT-green)

## 注意事项

> 本软件完全免费，如果是付费说明被骗了。
>
> 想要获取后续更新进群QQ：594764539
>
> bug反馈联系群主。
>
> 作者：纸折纸鸾  ·  ZLflash 1.0.12
>
> 点击“我已知晓”后不再重复提示

## 为什么开源

移动端要兼容官方网页客户端不断变化的资源、活动、弹窗口和战斗动画，单靠少数人更新很难覆盖所有机型和关卡。把封装与兼容补丁公开，希望让遇到问题的人能直接查看原因、提交最小复现，并和其他玩家一起改进。

这个仓库目前只包含 **ZLflash** 一个项目，不包含其他客户端或工具。

## 1.0.12 重点更新

- **登录前加载卡住**：配置、资源、服务器列表等阶段 15 秒无进度自动重试；30 秒仍未出现登录组件时显示可见恢复提示，75 秒仍无进展时限频自动重启。
- **战斗出招卡住**：看门狗按当前攻击方和动画帧进度判断，覆盖缺失命中帧、帧数据越界、动画帧停住和技能特效不返回；必要时强制走官方 `movieOver` 收尾。
- **个人信息 / 称号 / 试衣间**：官方 `UserInfoUI.swf` 改为随包本地加载，配合轻量字体注册引导恢复动态文字和按钮；修正顶部 HUD 遮挡面板关闭按钮的问题。
- **保留**：加载可见提示、DLL 自动重试、自动线路切换、新版主界面引导触摸修复、虚拟键盘、地图/活动直达、倍速、技能透明和战后恢复。

完整说明见 [docs/使用说明.md](docs/使用说明.md) 和 [docs/修复与验证.md](docs/修复与验证.md)。

![个人信息面板（已脱敏）](docs/screenshots/01_个人信息面板_脱敏.png)

![试衣间](docs/screenshots/03_试衣间_功能恢复.png)

## 下载

1. 打开本仓库的 **Releases** 页面，下载最新版 APK。
2. 允许安装未知来源应用，安装并启动 **ZLflash**。
3. 1.0.12 使用与旧版相同的签名证书，可从 1.0.11 直接升级；其他签名版本需要先卸载旧包。
4. 首次启动会显示“注意事项”，确认后进入登录页。

APK 为方便普通玩家使用而提供。源码构建需要自行准备官方运行时资源，详见 [docs/BUILD.md](docs/BUILD.md)。

已知限制：

- 试衣间内昵称、搜索提示等少量动态占位文字仍显示为方块字，不影响换装按钮使用。
- 登录修复无法绕过官方服务器维护、账号停服或断网。
- 战斗看门狗主要覆盖动画播放不返回类卡死，不解决纯网络延迟或服务器不回包。
- 目前验证以 Android 11 x86_64 模拟器为主，需要更多真机报告来改进。

## 项目结构

```text
.
├─ app/                    Android AIR 封装源码、图标、字体、ANE 依赖
│  ├─ src/aseer/           App、登录页、助手、战斗看门狗、字体等 ActionScript
│  └─ src/aseerfont/       轻量字体注册引导
├─ ane/RestartApp/         原生重启扩展源码
├─ client-loader/          官方网页客户端的 Android AIR 兼容加载器源码
├─ stubs/                  技能透明/加载兼容用的最小桩源码
├─ tools/                  本地编译辅助脚本
├─ docs/                   使用说明、修复验证、构建说明和脱敏截图
├─ vendor/                 运行时官方资源的放置说明（资源不随仓库分发）
├─ LICENSES/               第三方字体许可
└─ .github/                Issue 模板、PR 模板和源码检查工作流
```

## 开发与构建

快速说明：

- 需要 Windows、**Adobe AIR SDK 51.4+**（或 HARMAN AIR SDK）、JDK 17–21 和 Android SDK build-tools。
- 自定义封装使用 ActionScript 3；原生重启扩展使用 FRE/Android Java。
- 官方 `Login.swf`、`UserInfoUI.swf`、`config/` 和游戏 DLL 不在仓库中；请准备你有权使用的本地副本，并按 [vendor/README.md](vendor/README.md) 放置。
- 运行 `powershell -ExecutionPolicy Bypass -File .\tools\compile-core.ps1 -AirSdk <AIR_SDK>` 可以编译 `Aseer.swf`、`AseerFontRegistrar.swf` 和 `Client.swf`。
- 完整的打包、签名、校验步骤见 [docs/BUILD.md](docs/BUILD.md)。签名密钥和口令不要提交到仓库。

## 参与贡献

我们特别需要：

- 登录/加载卡住时的设备型号、Android 版本、网络类型和顶部提示阶段；
- 出招卡住时的精灵、技能、复现操作和是否出现 `battle anim fallback` 日志；
- 个人信息、称号、试衣间和活动面板的逐步复现；
- 代码、构建说明和文档改进。

请先阅读 [CONTRIBUTING.md](CONTRIBUTING.md)。提交前务必删除账号、密码、Cookie、会话、令牌和签名信息。安全问题请按 [SECURITY.md](SECURITY.md) 处理，不要在公开 Issue 里贴敏感内容。

## 版权与许可

- 本仓库原创封装代码和文档： [MIT License](LICENSE)。
- `client-loader/` 与 `stubs/mcloader/` 中的官方兼容代码不适用 MIT，版权归原权利人；仅用于互操作性研究和个人学习。
- `app/src/aseer/AseerCJK.ttf` 为 Noto Sans SC，适用 [SIL OFL 1.1](LICENSES/OFL-NotoSansSC.txt)。
- 更多版权、商标、游戏资源和预编译 APK 的说明见 [NOTICE.md](NOTICE.md)。

本项目不包含官方 SWF、DLL、游戏数据、账号信息或签名密钥；预编译 APK 仅作为发布资产提供。如你是权利人并认为某部分内容需要调整，请通过 Issues/Security Advisories 联系维护者。
