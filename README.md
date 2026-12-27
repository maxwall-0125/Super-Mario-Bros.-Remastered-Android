# Super Mario Bros. Remastered — 非官方 Android 移植版 / Unofficial Android Port

[简体中文](#简体中文) | [English](#english)

> 本项目是基于 [JHDev2006/Super-Mario-Bros.-Remastered-Public](https://github.com/JHDev2006/Super-Mario-Bros.-Remastered-Public)（基础提交 `7fe1ff7`）的**非官方 Android 移植版**，主要面向 **Retroid Pocket Duo Lite**。
> 本项目遵循 GNU GPLv3 许可，与任天堂无关联，也不代表官方发布。
>
> This repository is an **unofficial Android port** of [JHDev2006/Super-Mario-Bros.-Remastered-Public](https://github.com/JHDev2006/Super-Mario-Bros.-Remastered-Public) (based on commit `7fe1ff7`), primarily targeting the **Retroid Pocket Duo Lite**. Licensed under GNU GPLv3. Not affiliated with or endorsed by Nintendo.

<img width="1920" height="1080" alt="SMB1R 横屏介绍封面（浅色版）/ SMB1R landscape cover (light)" src="docs/images/smb1r-cover-light.png" />

<img width="3840" height="2160" alt="SMB1R_BANNER_printable" src="https://github.com/user-attachments/assets/ed0e97a8-614a-44e2-b69f-2654fca6196c" />

### 美术 / Art by [@krystalphantasm.bsky.social](https://bsky.app/profile/krystalphantasm.bsky.social/post/3lvgmgvjeks2f)

### 上游原版下载 / Upstream downloads: https://github.com/JHDev2006/Super-Mario-Bros.-Remastered-Public/releases

### Android 移植版下载 / Android port downloads: 本仓库 Releases 页面 / [Releases](../../releases)（最新 v29：`smb1r-android-v29.apk`）

**必须自备原版《超级马力欧兄弟》（SMB1）NES ROM 才能游玩，仓库不包含 ROM 或原版任天堂素材。**

**Requires an original Super Mario Bros. (SMB1) NES ROM to play. No NES ROM or original Nintendo assets are included in this repository.**

本移植版不能替代原版《超级马力欧兄弟》游戏。原版及《Super Mario Bros.: The Lost Levels》可通过 Nintendo Switch Online 游玩。

This project is not a replacement for the original Super Mario Bros. games. Super Mario Bros. & Super Mario Bros.: The Lost Levels are available on Nintendo Switch through Nintendo Switch Online.

---

## 简体中文

### 功能特性

- 从零重制《Super Mario Bros.》《Super Mario Bros.: The Lost Levels》《Super Mario Bros. Special》和《All Night Nippon: Super Mario Bros.》
- 改进的物理与关卡设计
- 资源包（Resource Packs）：自定义游戏外观与音效
- 自定义角色
- 完整关卡编辑器与自定义关卡系统
- 与 Level Share Square（LSS）合作，支持在线浏览和下载关卡
- 完全开源
- 桌面版支持便携模式：在可执行文件目录创建 `portable.txt`

### Android 移植版（Retroid Pocket Duo Lite / KONKR Pocket Block）

非官方 Android 移植版，主要面向 **Retroid Pocket Duo Lite**（Android 15，arm64-v8a）制作；也已在 **KONKR Pocket Block（KPB）**（Android 12，MediaTek MT8786V/CU，arm64-v8a，960×720）上实测可正常运行。其他 Android 设备未经测试。

#### 运行要求

- Retroid Pocket Duo Lite（Android 15，arm64-v8a）或 KONKR Pocket Block（KPB，Android 12，arm64-v8a，960×720）；其他同架构 Android 设备未经测试。
- **原版《超级马力欧兄弟》（SMB1）NES ROM**，需自备，仓库不提供。应用会在导入时校验 ROM 哈希，只接受有效的原版 SMB1 NES ROM；只需首次导入一次，之后无需再次提供原文件。
- 使用 Level Share Square（LSS）在线浏览/下载关卡时需要联网。

#### 安装与首次运行

1. 从本仓库 **Releases** 页面下载已签名的 APK（v29 文件名：`smb1r-android-v29.apk`）。
2. 安装到掌机；如系统提示，请允许当前文件管理器“安装未知应用”。
3. 启动应用，在 ROM 校验界面选择其一：
   - 点击 **选择文件**，手动选择你的 `.nes` ROM；或
   - 把 `.nes` 文件放到 `Download`、`/sdcard/roms`、`/sdcard/SMB1R` 或应用的外部专属目录 `/storage/emulated/0/Android/data/io.github.maxwall.smb1r/files/`，重启应用即可自动导入。
4. **ROM 只需首次导入一次**：应用会把 ROM 副本保存到应用私有目录（`baserom.nes`）；之后每次启动和覆盖安装新版本都不需要原 `.nes` 文件，下载目录里的原文件可以删除。只有清除应用数据、卸载重装或手动重新校验 ROM 时，才需要再次提供原版 `.nes`。
5. 之后如需更换 ROM：打开 **设置 → 数据 → 重新校验 ROM**。已有存档会保留。

#### 操作与显示

- 支持实体手柄，默认键位为 **A = 返回，B = 确认**。
- 在 Retroid Pocket Duo Lite 上，游戏运行在双屏掌机的**上屏单屏**；在 KONKR Pocket Block 单屏设备上也可正常显示。
- 在 **设置 → 视频** 中选择 16:9 分辨率并开启全屏选项，可获得全屏显示并隐藏系统状态栏。
- 自定义关卡编辑器已为掌机触屏专门重构，详见下方“自定义关卡编辑器（掌机触屏模式）”。

#### 自定义关卡编辑器（掌机触屏模式）

Android/移动端启用专门的触屏关卡编辑器界面，桌面端的鼠标与键盘操作保持不变：

- **画布手势**：画笔/橡皮模式下单指点按或拖动绘制；绘制时双指拖动平移画布、双指捏合缩放；切换到“抓手”后可用单指拖动画布。
- **顶部快捷按钮**：菜单、保存、试玩/停止、撤销、重做、缩放 +/−。
- **右侧工具栏**：画笔、橡皮、抓手和“更多”工具抽屉；底部可切换当前图块与图层。
- **“更多工具”抽屉**：区域填充、区域擦除、框选、复制、剪切、粘贴、存蓝图、检查、取块、移动起点和连线。
- **触屏辅助**：屏幕底部显示当前工具的操作提示；根据当前状态显示“停止试玩 / 关闭菜单 / 取消连线”等触屏按钮。

#### 移植版改动（截至 v29）

- 面向 Retroid Pocket Duo Lite 的 Android 移植：上屏单屏显示、实体手柄支持、ROM 自动导入与哈希校验。
- 简体中文本地化（`zh_cn`），补充像素中文字体回退并修复菜单、免责声明、游戏内设置等处的字间距问题。游戏 HUD 中的 “MARIO / WORLD / TIME” 保持原版英文。
- 手柄默认键位调整为 A = 返回、B = 确认；控制器设置中提供可触屏点击的“重置按键绑定”行。
- 自定义关卡编辑器增加掌机触屏 UI：常驻按钮、单指绘制、双指平移/捏合缩放及“更多工具”抽屉（详见上方“自定义关卡编辑器（掌机触屏模式）”）。
- v24 修复：创建新资源包时完整复制字体贴图（通过 `.txt` 二进制载体打进 APK）；无效字体自动回退，避免 HUD/UI 文字挤压；创建完成后自动刷新资源包列表。
- v25 调整：语言列表中**简体中文排在最前面**；国旗改为按语言代码映射，避免重排语言后国旗错位，同时不影响制作人员名单界面的国旗。
- v27 调整：桌面图标改为独立 Android 自适应图标，问号砖块缩至画布中央约 64%，四角四个黑点完整显示，修复 v25 桌面图标被放大裁切的问题。
- v28 调整：重写 ROM 校验页说明文案，按钮简化为“选择文件”并增加行距；免责声明第二页 `Super Mario Bros Remastered` 标题保持单行，不再被拆成两行。
- v29 修复：界面语言文案始终读取 APK 内置语言文件，不再被旧资源包中残留的 `zh_cn.json` 覆盖，确保免责声明等中文界面修复在主应用中生效。

#### 已知问题与限制

- **资源包 → 打开文件夹** 在 Android 上暂时无法打开系统文件管理器。资源包位于应用私有目录 `/data/user/0/io.github.maxwall.smb1r/files/resource_packs`，其他应用无权访问，系统只会弹出通用“选择应用”窗口。后续计划迁移到应用外部专属目录并直接调用系统 DocumentsUI。
- **自定义关卡**：联网时可通过 Level Share Square 在线浏览和下载关卡；通过复制本地 `.lvl` 文件导入关卡在 Android 上暂不可行（原因同上，且目前没有文件选择器导入按钮）。
- 在掌机上创建新资源包时界面会阻塞约 15～20 秒。
- 已在 Retroid Pocket Duo Lite（Android 15）和 KONKR Pocket Block（KPB，Android 12，MediaTek MT8786V/CU，960×720）上实测正常；其他 Android 设备未经测试。
- 清除应用数据或卸载前请自行备份存档；存档、设置和自定义关卡位于应用私有数据目录。

#### 从源码构建 Android APK

需要：Godot 4.6.1 及 Android 导出模板、JDK 17、Android SDK（含 build-tools）、Python 3，以及用于测试的 arm64-v8a Android 设备。


```powershell
$env:JAVA_HOME = "C:\path\to\jdk17"
$env:ANDROID_HOME = "C:\path\to\android-sdk"
$env:ANDROID_SDK_ROOT = $env:ANDROID_HOME
$env:ANDROID_BUILD_TOOLS = "$env:ANDROID_HOME\build-tools\35.0.1"  # 可选，默认自动选最新版本

$env:GODOT_ANDROID_KEYSTORE_RELEASE_PATH = "C:\path\to\smb1r-release.keystore"
$env:GODOT_ANDROID_KEYSTORE_RELEASE_USER = "smb1r"
$env:GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD = "your-password"

# tools/finalize_apk.py 使用同一 keystore 和密码
$env:SMB1R_KEYSTORE = $env:GODOT_ANDROID_KEYSTORE_RELEASE_PATH
$env:SMB1R_KEY_ALIAS = $env:GODOT_ANDROID_KEYSTORE_RELEASE_USER
$env:SMB1R_KEYSTORE_PASSWORD = $env:GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD

# 导出
& "C:\path\to\Godot_v4.6.1-stable_win64_console.exe" --headless --path . --export-release Android out\smb1r-android.apk

# 去重 sparsepck 条目、assets 不压缩存储、zipalign 并使用 v2/v3 签名
py -3 tools\finalize_apk.py out\smb1r-android.apk out\smb1r-android
# 输出：out\smb1r-android-signed.apk
```


### 原版桌面版下载

#### Windows / Linux

1. 打开上游项目的 Releases 页面
2. 找到最新版本
3. 下载对应系统的 `.zip`
4. 解压并运行
5. 开始游玩

#### macOS（非官方）

1. 前往 [macOS 仓库](https://github.com/yuriko-shimizu/Super-Mario-Bros.-Remastered-Public-Mac/releases)
2. 注意：这是非官方移植版
3. 找到最新版本
4. 下载 `.zip` 文件
5. 解压、拖入“应用程序”文件夹并运行
6. 开始游玩

### 从源码导入编辑

1. 下载源码
2. 下载 Godot 4.6.1
3. 导入项目
4. 开始编辑

### 贡献与问题反馈

欢迎提交修复或改进的 Pull Request。Bug 反馈请一个帖子只报告一个问题，并尽量写清楚复现方式和现象。原项目不接受功能建议类 Issue，仅接受 Bug 报告。

### 系统要求

请参考 Godot 引擎的最低与推荐硬件要求：

- [最低要求](https://docs.godotengine.org/en/latest/about/system_requirements.html#desktop-or-laptop-pc-minimum)
- [推荐要求](https://docs.godotengine.org/en/latest/about/system_requirements.html#id3)

### 已知问题（原版引擎问题）

- 与角落及镜头边界交互时物理表现异常
- 开启 “Smooth Rendering” 时投影会抖动
- 某些实体偶尔会抖动

### 致谢与许可

原项目由 JoeMama / JHDev2006 及贡献者制作，完整名单见 [credits.txt](credits.txt)。

本项目采用 **GNU GPLv3** 许可，详见 [LICENSE](LICENSE)。修改后的 Android 移植版源码同样在本仓库中以 GPLv3 提供；Android 移植改动由 maxwall-0125 完成。

本项目是非官方同人项目。Super Mario Bros. 及相关名称是任天堂的商标。本仓库及发布版本不包含 NES ROM 或任天堂原版素材，请自行准备合法获得的 ROM。

---

## English

### Features

- Super Mario Bros., Super Mario Bros.: The Lost Levels, Super Mario Bros. Special and All Night Nippon: Super Mario Bros. fully recreated from the ground up
- Improved physics and level design
- Resource Packs for customizing visuals and audio
- Custom characters
- Full level editor and custom level system
- Level Share Square (LSS) partnered online level browsing and downloading
- Fully open source
- Portable mode on desktop by creating `portable.txt` next to the executable

### Android Port (Retroid Pocket Duo Lite / KONKR Pocket Block)

This is an unofficial Android port built primarily for the **Retroid Pocket Duo Lite** (Android 15, arm64-v8a). It has also been tested and works normally on the **KONKR Pocket Block (KPB)** (Android 12, MediaTek MT8786V/CU, arm64-v8a, 960×720). Other Android devices are untested.

#### Requirements

- Retroid Pocket Duo Lite (Android 15, arm64-v8a) or KONKR Pocket Block (KPB, Android 12, arm64-v8a, 960×720); other arm64-v8a Android devices are untested.
- An **original Super Mario Bros. (SMB1) NES ROM**, which is **not included**. The app verifies the ROM hash during import and only accepts a valid vanilla SMB1 NES ROM; it only needs to be imported once, and the original file is not required afterward.
- Internet access for Level Share Square (LSS) online level browsing and download.

#### Installation and first run

1. Download the signed APK from the **Releases** page of this repository (for v29: `smb1r-android-v29.apk`).
2. Install it on the device. You may need to allow "Install unknown apps" for your file manager.
3. Launch the app. On the ROM verification screen, either:
   - tap **BROWSE FILES... / 选择文件** and choose your `.nes` ROM, or
   - place the `.nes` file in `Download`, `/sdcard/roms`, `/sdcard/SMB1R`, or the app's external files folder `/storage/emulated/0/Android/data/io.github.maxwall.smb1r/files/`, then restart the app for auto-import.
4. **The ROM is only needed once**: the app saves a private copy as `baserom.nes` in its app-private data directory. Later launches and installing newer versions over the existing app do not need the original `.nes` file, so you can delete it from your Downloads folder. You only need the original `.nes` again after clearing app data, reinstalling, or manually re-verifying the ROM.
5. To replace the ROM later, open **Settings → Data → Reverify ROM / 重新校验 ROM**. Existing saves are preserved.

#### Controls and display

- Physical gamepad is supported. Default mapping: **A = Back, B = Confirm**.
- On the Retroid Pocket Duo Lite, the game runs on the single **top screen** of the dual-screen handheld; it also displays normally on the single-screen KONKR Pocket Block.
- Under **Settings → Video**, choose a 16:9 aspect ratio and enable the fullscreen option for full-screen play with the system status bar hidden.
- The custom level editor has been rebuilt for handheld touch input; see “Custom level editor (handheld touch mode)” below.

#### Custom level editor (handheld touch mode)

Android/mobile uses a dedicated touch UI for the level editor; desktop mouse and keyboard controls remain unchanged:

- **Canvas gestures**: tap or drag to paint with Draw/Erase; while drawing, drag with two fingers to pan and pinch to zoom; with Pan selected, drag the canvas with one finger.
- **Top shortcuts**: Menu, Save, Play/Stop, Undo, Redo, and Zoom +/−.
- **Right toolbar**: Draw, Erase, Pan, and a “More” tools drawer; choose the active tile and layer at the bottom.
- **More tools drawer**: Fill Area, Erase Area, Select, Copy, Cut, Paste, Save BP, Inspect, Pick, Move Start, and Link.
- **Touch feedback**: an on-screen hint shows the current tool’s controls; context buttons provide Stop, Close Menu, and Cancel Link where needed.

#### Changes in this port (through v29)

- Android port for Retroid Pocket Duo Lite: single top-screen display, physical gamepad support, and automatic ROM import with hash verification.
- Simplified Chinese localization (`zh_cn`) with pixel-font fallback and spacing fixes for menus, disclaimer, and in-game settings. Gameplay HUD labels ("MARIO", "WORLD", "TIME") remain in English.
- Controller mapping changed to A = Back, B = Confirm, with a touch-tappable "Reset Key Bindings" row in controller settings.
- Handheld touch mode for the custom level editor: persistent on-screen buttons, one-finger drawing, two-finger pan/pinch zoom, and a “More tools” drawer (see “Custom level editor (handheld touch mode)” above).
- v24 fixes: creating a new resource pack now copies all font atlases (packed into the APK via `.txt` binary carriers); invalid fonts safely fall back to avoid squeezed HUD/UI text; the resource pack list refreshes automatically after creation.
- v25 change: **Simplified Chinese is now the first option** in the language list; flags are looked up by locale code so reordering languages does not break flag icons or the Credits screen.
- v27 change: launcher icon now uses dedicated Android adaptive icon assets with the question block scaled to about 64% of the canvas, keeping all four black corner dots visible instead of being cropped by the launcher mask.
- v28 changes: reworked the ROM verification screen copy, shortened the button to “选择文件” and added line spacing; the `Super Mario Bros Remastered` title on disclaimer page 2 now stays on one line instead of splitting.
- v29 fix: UI strings are always read from the locale files bundled in the APK, so stale `zh_cn.json` copies inside old resource packs can no longer override the Chinese UI fixes in the main app.

#### Known issues and limitations

- **Resource Packs → Open Folder** currently cannot open a system file manager on Android. Resource packs live in app-private storage (`/data/user/0/io.github.maxwall.smb1r/files/resource_packs`), which other apps cannot access, so the OS only shows a generic app chooser. Planned fix: move resource packs to the app's external files directory and open system DocumentsUI directly.
- **Custom levels**: Level Share Square online browsing/downloading works when network access is available. Importing a local `.lvl` file by copying it into `custom_levels` is not practical on Android yet for the same private-storage reason, and there is no file-picker import button.
- Creating a new resource pack blocks the UI for roughly 15-20 seconds on device.
- Tested and working on Retroid Pocket Duo Lite (Android 15) and KONKR Pocket Block (KPB, Android 12, MediaTek MT8786V/CU, 960×720); other Android devices are untested.
- Back up your saves before clearing app data or uninstalling. Saves, settings, and custom levels are stored in the app's private data directory.

#### Building the Android APK from source

Requirements: Godot 4.6.1 with Android export templates, JDK 17, Android SDK (including build-tools), Python 3, and an arm64-v8a Android device for testing.

`export_presets.cfg` in this repository is sanitized: **no keystore path or password is stored in Git**. Supply signing credentials through environment variables when building (never commit them):

```powershell
$env:JAVA_HOME = "C:\path\to\jdk17"
$env:ANDROID_HOME = "C:\path\to\android-sdk"
$env:ANDROID_SDK_ROOT = $env:ANDROID_HOME
$env:ANDROID_BUILD_TOOLS = "$env:ANDROID_HOME\build-tools\35.0.1"  # optional; latest is auto-detected

$env:GODOT_ANDROID_KEYSTORE_RELEASE_PATH = "C:\path\to\smb1r-release.keystore"
$env:GODOT_ANDROID_KEYSTORE_RELEASE_USER = "smb1r"
$env:GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD = "your-password"

# Used by tools/finalize_apk.py (same keystore and password)
$env:SMB1R_KEYSTORE = $env:GODOT_ANDROID_KEYSTORE_RELEASE_PATH
$env:SMB1R_KEY_ALIAS = $env:GODOT_ANDROID_KEYSTORE_RELEASE_USER
$env:SMB1R_KEYSTORE_PASSWORD = $env:GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD

# Export
& "C:\path\to\Godot_v4.6.1-stable_win64_console.exe" --headless --path . --export-release Android out\smb1r-android.apk

# De-duplicate sparsepck entries, store assets uncompressed, zipalign, and sign (v2/v3)
py -3 tools\finalize_apk.py out\smb1r-android.apk out\smb1r-android
# Signed APK: out\smb1r-android-signed.apk
```

Notes:

- Keep your release keystore and passwords backed up outside the repository. Future updates must be signed with the same keystore, otherwise users cannot install them over the previous version or keep their data.
- `tools/finalize_apk.py` uses `ANDROID_HOME` / `ANDROID_SDK_ROOT` (or `ANDROID_BUILD_TOOLS`) to locate `zipalign` and `apksigner`, and reads signing credentials from `SMB1R_KEYSTORE`, `SMB1R_KEY_ALIAS`, and `SMB1R_KEYSTORE_PASSWORD`.

### Desktop Downloads (upstream)

#### Windows / Linux

1. Go to the upstream project's Releases page
2. Look for the latest version
3. Download the `.zip` for your OS
4. Extract and run
5. Enjoy!

#### macOS (Unofficial)

1. Go to the [macOS repo](https://github.com/yuriko-shimizu/Super-Mario-Bros.-Remastered-Public-Mac/releases)
2. NOTE: THIS IS AN UNOFFICIAL FORK OF THE GAME
3. Look for the latest version
4. Download the `.zip` file
5. Extract, drag into the "Applications" folder and run
6. Enjoy!

### Importing for Editing

1. Download the source
2. Download Godot 4.6.1
3. Import the project
4. Enjoy!

### Contributing and Issues

Contributions and pull requests are welcome. When reporting an issue, keep it to one report per post and include as much reproduction detail as possible. The upstream project accepts bug reports only, not feature requests.

### System Requirements

Please refer to the Godot engine requirements for minimum and recommended hardware specifications:

- [Minimum Requirements](https://docs.godotengine.org/en/latest/about/system_requirements.html#desktop-or-laptop-pc-minimum)
- [Recommended Requirements](https://docs.godotengine.org/en/latest/about/system_requirements.html#id3)

### Known Issues (upstream engine issues)

- Physics are weird when interacting with corners and the camera barrier
- Drop shadows jitter when playing with "Smooth Rendering"
- Several entities jitter at times

### Credits and License

Original project by JoeMama / JHDev2006 and contributors; see [credits.txt](credits.txt) for the full credits.

This project is licensed under the **GNU General Public License v3.0**; see [LICENSE](LICENSE). Modified Android port source is available in this repository under the same license. Android port changes by maxwall-0125.

This is an unofficial fan project. Super Mario Bros. and related names are trademarks of Nintendo. No NES ROM or original Nintendo assets are bundled with this repository or its releases; you must provide your own legally obtained ROM.
