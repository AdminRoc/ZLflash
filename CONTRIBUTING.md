# 参与贡献

感谢愿意帮助 ZLflash。这个项目依赖官方网页客户端的长期变化，单靠少数维护者很难覆盖所有设备和活动，欢迎从小问题、复现报告和文档修正开始。

## 报告问题前

1. 先搜索已有 Issues，避免重复。
2. 使用仓库的 Bug Report 模板，写明：
   - 设备型号、Android 版本、ZLflash 版本；
   - 网络类型/运营商，是否使用代理；
   - 复现步骤和出现频率；
   - 战斗问题请写精灵、技能、地图/活动和是否开启倍速/技能透明；
   - 相关日志行，例如 `battle anim fallback`、`client phase stalled`、`dll-retry`。
3. **不要上传或填写米米号、密码、Cookie、Session、Token、邮箱、签名口令或密钥。**
   截图请裁掉账号栏和登录页；日志请删除账号标识和所有敏感字段。
4. 只提供你确认可以公开的截图和日志。

## 代码贡献

- 源码目录以 `app/`、`client-loader/`、`stubs/`、`ane/` 为主，构建说明见 [docs/BUILD.md](docs/BUILD.md)、[vendor/README.md](vendor/README.md)。
- 不要把官方 `Login.swf`、`UserInfoUI.swf`、`Client.swf`、DLL、游戏配置或账号数据提交到仓库。
- 不要把签名密钥、口令、Token 或本机路径写入代码、脚本和文档。
- 不要把调试发包、故障注入、UI dump 或测试钩子带入正式源码和交付 APK；测试构建不要提交到本仓库。
- 修改源码后运行：

```powershell
powershell -ExecutionPolicy Bypass -File .\tools\compile-core.ps1 -AirSdk <AIR_SDK>
python tools/check_repo.py
```

- 优先保持小型、可审查的改动；修复兼容问题时请尽量写清触发条件、旧行为和新行为。
- 涉及 UI/字号/触摸/动画的改动，请至少说明在模拟器或真机上的验证结果和未覆盖范围。

## 提交 PR

- 标题和描述请说明“改了什么、为什么改、如何验证”。
- 如修改用户可见行为，更新 `docs/使用说明.md`、`docs/修复与验证.md`（或新增验证记录）和 `CHANGELOG.md`。
- 不要把无关的重构和功能混在一个 PR 里。
- 提交信息不得包含账号、密钥、邮箱或本机绝对路径。
- 通过 PR 提交即表示你同意按仓库许可（原创部分 MIT；官方兼容部分按 NOTICE 说明）发布你的贡献。

## 许可与官方内容

- 原创代码和文档采用 MIT；`client-loader/`、`stubs/mcloader/` 中的官方兼容代码及其衍生部分不适用 MIT，版权归原权利人。
- 不要在 PR 中加入从官方处反编译得到的完整游戏资源、DLL、SWF 或账号数据；只提交能说明兼容问题和构建所需的最小源码/补丁。
- 完整说明见 [NOTICE.md](NOTICE.md)。
