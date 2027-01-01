# Seer Mobile Flash Launcher (ZLflash)

[中文](README.md) · [Latest release](../../releases/latest) · [Build guide](docs/BUILD.md)

**ZLflash** is an unofficial Android AIR wrapper for the mainland-China Seer web game. It adds touch controls, CJK font handling, loading recovery, and battle-animation compatibility on mobile.

> This is a non-commercial community project and is not affiliated with or endorsed by Taomei or the Seer game. Game names, artwork, characters, audio, and other game assets belong to their respective rights holders. This software is free; do not pay anyone who claims to sell it.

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

## Why open source?

The official web client changes frequently, and one or two maintainers cannot cover every Android device, network, event, and pet animation. The wrapper and compatibility fixes are published so players can inspect failures, provide minimal reproductions, and improve the project together. This repository currently contains only the ZLflash project.

## Highlights in 1.0.12

- **Stalled loading before login**: pre-login configuration, asset, and server-list stages retry after 15 seconds without progress; a visible recovery prompt appears after 30 seconds; one rate-limited auto-restart is attempted after 75 seconds.
- **Stalled battle skill animations**: the watchdog identifies the active attacker from the battle queue, tracks animation frame progress, and sends the official `movieOver` completion when a missing hit marker, invalid frame data, stalled animation, or stuck effect would otherwise freeze the round.
- **Profile, titles, and fitting room**: the official user-info UI is loaded locally from the package, combined with a tiny font registration helper; HUD hit-layer obstruction of panel controls was fixed.
- Retained features include visible loading recovery, DLL retries, automatic login-server switching, guide touch forwarding, virtual keyboard, map/activity jump, speed control, transparent effects, and post-battle recovery.

See [docs/使用说明.md](docs/使用说明.md) and [docs/修复与验证.md](docs/修复与验证.md) for details (Chinese).

## Download

Use the **Releases** page of this repository. The 1.0.12 APK uses the same signing certificate as the earlier 1.0.11 release, so it can be installed as an upgrade. Builds signed by other keys require uninstalling the old package.

## Source layout

```text
app/                  Android AIR wrapper sources, icons, font, ANE dependencies
ane/RestartApp/       Native Android extension source
client-loader/        Android AIR compatibility loader for the official web client
stubs/                Minimal compatibility stubs
tools/                Local build helper
docs/                 User guide, verification notes, build guide, redacted screenshots
vendor/               Instructions for official runtime resources (not included)
```

## Build

Requirements: Windows, Adobe AIR SDK 51.4+ (or HARMAN AIR SDK), JDK 17–21, Android SDK build-tools. Official runtime resources such as `Login.swf`, `UserInfoUI.swf`, `config/`, and game DLLs are **not** included. Prepare your own legally obtained local copies; see [vendor/README.md](vendor/README.md).

Run:

```powershell
powershell -ExecutionPolicy Bypass -File .\tools\compile-core.ps1 -AirSdk <AIR_SDK>
```

This builds `Aseer.swf`, `AseerFontRegistrar.swf`, and `Client.swf`. Packaging and signing steps are documented in [docs/BUILD.md](docs/BUILD.md). Never commit keystores or signing passwords.

## Contributing and privacy

Useful reports include device/Android/network details, the exact operation, pet and skill names for battle issues, and whether logs contain `battle anim fallback` or `client phase stalled`. Remove account names, IDs, passwords, cookies, sessions, tokens, and signing data before posting. Read [CONTRIBUTING.md](CONTRIBUTING.md) and [SECURITY.md](SECURITY.md).

## License

- Original wrapper code and docs: [MIT License](LICENSE).
- Compatibility loader files under `client-loader/` and `stubs/mcloader/` contain work derived from the official web client for interoperability; they are not covered by the MIT license and remain the property of their original rights holders.
- `app/src/aseer/AseerCJK.ttf` is Noto Sans SC under [SIL OFL 1.1](LICENSES/OFL-NotoSansSC.txt).
- Official game assets, trademarks, and the prebuilt APK are addressed in [NOTICE.md](NOTICE.md).
