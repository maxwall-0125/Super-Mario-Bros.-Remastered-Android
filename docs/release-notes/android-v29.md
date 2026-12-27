# SMB1R Android Port — v29 (Retroid Pocket Duo Lite / KONKR Pocket Block)

**Tag:** `v29` (`4b58c89`)  
**Asset:** `smb1r-android-v29.apk` (signed release, arm64-v8a)  
**Size:** 131,256,436 bytes  
**SHA-256:** `9750ec2da353de5b231846da0430b1e242de108938a448e56f9b3dad4ce583f6`

非官方 Android 移植版，基于 [JHDev2006/Super-Mario-Bros.-Remastered-Public](https://github.com/JHDev2006/Super-Mario-Bros.-Remastered-Public)（基础提交 `7fe1ff7`），面向 **Retroid Pocket Duo Lite**（Android 15，arm64-v8a），并已在 **KONKR Pocket Block（KPB）**（Android 12，MediaTek MT8786V/CU，arm64-v8a，960×720）上实测可正常运行。本版本是累计更新至 v29 的发布包。

## 更新内容

- **v28 ROM 校验页优化**：重写中文提示，缩短为 4 行清晰文案并增加行距；按钮由“选择文件...”简化为“选择文件”。
- **v28 免责声明中文标题修复**：免责声明第二页的 `Super Mario Bros Remastered` 现在保持同一行，不再被拆成 `Super Mario Bros` / `Remastered` 两行；中文文案行距同步修复。
- **v29 语言资源加载修复**：界面语言字符串始终读取 APK 内置语言文件，不再被旧资源包 `NEW PACK` 中残留的 `zh_cn.json` 覆盖。旧资源包不会再让免责声明等中文修复失效，资源包本身的视觉/音效内容不受影响。
- **保留 v27 及此前全部改动**：
  - Android 自适应桌面图标：橙色问号砖块缩至画布约 64%，四角四个黑点完整显示。
  - 语言列表中**简体中文排在最前面**，国旗按语言代码映射；双语 README 默认中文。
  - 面向 Retroid Pocket Duo Lite 的 Android 移植：上屏单屏显示、实体手柄支持、ROM 自动导入与哈希校验。
  - 简体中文本地化（`zh_cn`）。游戏 HUD 的 "MARIO / WORLD / TIME" 保持原版英文。
  - 默认键位 **A = 返回，B = 确认**；控制器设置提供可触屏点击的“重置按键绑定”行。
  - 自定义关卡编辑器掌机触屏模式：常驻按钮、单指绘制、双指平移/捏合缩放及“更多工具”抽屉。
  - 资源包字体贴图完整打包、无效字体安全回退、创建完成后自动刷新资源包列表。

## 自定义关卡编辑器：为触屏专门重构

Android/移动端启用专门的触屏关卡编辑器界面，桌面端的鼠标与键盘操作保持不变：

- **画布手势**：画笔/橡皮模式下单指点按或拖动绘制；绘制时双指拖动平移画布、双指捏合缩放；切换到“抓手”后可用单指拖动画布。
- **顶部快捷按钮**：菜单、保存、试玩/停止、撤销、重做、缩放 +/−。
- **右侧工具栏**：画笔、橡皮、抓手和“更多”工具抽屉；底部可切换当前图块与图层。
- **“更多工具”抽屉**：区域填充、区域擦除、框选、复制、剪切、粘贴、存蓝图、检查、取块、移动起点和连线。
- **触屏辅助**：屏幕底部显示当前工具的操作提示；界面会根据当前状态显示“停止试玩 / 关闭菜单 / 取消连线”等触屏按钮。

## 安装与运行

1. 下载 `smb1r-android-v29.apk` 并安装到掌机；如系统提示，请允许文件管理器“安装未知应用”。覆盖安装 v27 不会清除存档。
2. 必须自备原版《超级马力欧兄弟》（SMB1）NES ROM；仓库不包含 ROM 或原版任天堂素材。
3. 首次启动时在 ROM 校验界面点击“选择文件”选取 ROM，或把 `.nes` 放入 `Download`、`/sdcard/roms`、`/sdcard/SMB1R` 等目录后重启应用自动导入。
4. **ROM 只需首次导入一次**：应用会把 ROM 副本保存到应用私有目录（`baserom.nes`）；之后每次启动和覆盖安装新版本都不需要原 `.nes` 文件，下载目录中的原文件可以删除。只有清除应用数据、卸载重装或手动重新校验 ROM 时，才需要再次提供原版 `.nes`。
5. 后续更换 ROM：进入 **设置 → 数据 → 重新校验 ROM**，现有存档会保留。
6. 在 **设置 → 视频** 中选择 16:9 分辨率并开启全屏选项，可全屏显示并隐藏系统状态栏。
7. 默认手柄键位：**A = 返回，B = 确认**。

## 已知问题与限制

- **资源包 → 打开文件夹**：资源包位于应用私有目录，其他应用无权访问，Android 上暂时无法直接打开文件管理器。
- **自定义关卡**：可通过 Level Share Square（LSS）在线浏览和下载关卡；通过复制本地 `.lvl` 文件导入暂不可行。
- 在掌机上创建新资源包时界面会阻塞约 15～20 秒。
- 已在 Retroid Pocket Duo Lite（Android 15）和 KONKR Pocket Block（KPB，Android 12，MediaTek MT8786V/CU，960×720）上实测正常；其他 Android 设备未经测试。
- 清除应用数据或卸载前请自行备份存档；存档、设置和自定义关卡位于应用私有数据目录。

## 源码与许可

- 对应源码：本仓库标签 `v29`（分支 `android-port-publish`）。
- 上游项目：[JHDev2006/Super-Mario-Bros.-Remastered-Public](https://github.com/JHDev2006/Super-Mario-Bros.-Remastered-Public)，基础提交 `7fe1ff7`。
- 许可证：**GNU GPLv3**，详见仓库 `LICENSE` 与 `credits.txt`。
- 本项目为与任天堂无关联的非官方同人项目，不包含 NES ROM 或原版任天堂素材。

---

## English summary

Unofficial Android port of Super Mario Bros. Remastered for the **Retroid Pocket Duo Lite** (Android 15, arm64-v8a), also tested and working normally on the **KONKR Pocket Block (KPB)** (Android 12, MediaTek MT8786V/CU, arm64-v8a, 960×720), cumulative through **v29**.

Highlights:

- **v28 ROM verifier polish**: clearer four-line Chinese instructions with improved line spacing; the button is now simply “选择文件”.
- **v28 disclaimer title fix**: `Super Mario Bros Remastered` on Chinese disclaimer page 2 stays on one line instead of splitting into two.
- **v29 locale loading fix**: UI strings are always loaded from the locale files bundled in the APK, so stale `zh_cn.json` copies in old resource packs can no longer override the Chinese UI fixes. Visual/audio contents of resource packs are unaffected.
- Keeps all v27 and earlier changes: adaptive launcher icon with the question block at ~64% scale, Simplified Chinese first in the language list, A = Back / B = Confirm, resource-pack font fixes, and the touch-rebuilt custom level editor (one-finger drawing, two-finger pan/pinch zoom, persistent shortcuts, and the “More Tools” drawer).

Tested working on Retroid Pocket Duo Lite (Android 15) and KONKR Pocket Block (KPB, Android 12, MediaTek MT8786V/CU, 960×720); other Android devices are untested.

You must provide your own original Super Mario Bros. (SMB1) NES ROM, and it only needs to be imported once. The app saves a private copy as `baserom.nes`, so later launches and overwriting installs do not need the original `.nes` file — you only need it again after clearing app data, reinstalling, or manually re-verifying the ROM. No ROM or original Nintendo assets are included. Licensed under GNU GPLv3. Not affiliated with or endorsed by Nintendo.