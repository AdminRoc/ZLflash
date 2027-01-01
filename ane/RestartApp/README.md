# RestartApp — 原生重启扩展

ZLflash 的“重新进入”、加载恢复重启和助手“刷新”使用这个 Android 原生扩展。

- `extension.xml`：AIR 扩展清单，扩展 ID 为 `com.aseer.RestartApp`；
- `src/as3/com/aseer/restart/RestartApp.as`：ActionScript 调用入口；
- `src/android/com/aseer/restart/*.java`：通过 Android `Intent.makeRestartActivityTask` 重启当前 Activity。

仓库在 `app/libs/ZLflashRestart.ane` 提供适用于 Android-ARM/ARM64/x86/x64 的预编译扩展，并提供编译用的 `ZLflashRestart.swc`。重新打包 ANE 需要 Android SDK、JDK 和 AIR SDK 的 `adt`，一般贡献者直接使用预编译文件即可。

该扩展只负责重启本应用，不访问账号数据，也不上传任何信息。
