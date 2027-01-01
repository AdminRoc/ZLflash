# client-loader — 官方网页客户端的 AIR 兼容加载器

这个目录包含在 Android AIR 上启动官方网页客户端所用的加载器源码。

主要文件和改动方向：

- `Client.as`：配置/版本/资源/服务器信息/DLL/登录组件的顺序加载、错误与重试、会话进入和启动流程；
- `net/XMLLoader.as`、`net/AssetsLoader.as`、`net/DLLLoader.as`、`net/CDN.as`：
  AVM2 加载、字节流下载、AIR 兼容处理及加载进度；
- `ui/`：加载/输入/提示界面；
- `com/taomee/plugins/versionManager/`：版本资源定位；
- `_80fcc..._flash_display_Sprite.as`：Flex/AIR 编译需要的 Sprite 辅助类。

这些文件是为了让官方网页客户端在 Android AIR 上运行而修改/重写的兼容代码，可能包含对官方客户端结构和行为的适配。原权利人的版权仍然有效，**不适用仓库根目录的 MIT License**；详见根目录 `NOTICE.md`。

本目录不包含官方 SWF、DLL、资源或配置文件。构建 `Client.swf` 后，官方登录组件、个人信息界面和配置仍需按 `vendor/README.md` 自行准备。

## 编译

```powershell
powershell -ExecutionPolicy Bypass -File ..\tools\compile-core.ps1 -AirSdk <AIR_SDK>
```

输出为 `build/Client.swf`。正式源码要始终保留加载重试、阶段错误和恢复逻辑；测试用的加载冻结/失败注入钩子不得进入本目录。
