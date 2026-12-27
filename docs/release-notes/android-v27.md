# SMB1R Android Port — v27 (Retroid Pocket Duo Lite)

**Tag:** `v27` (`e414976`)  
**Asset:** `smb1r-android-v27.apk` (signed release, arm64-v8a)  
**Size:** 131,256,436 bytes  
**SHA-256:** `92b6d32c8f59819f90eaa09d97b8d80a2b72614aaa54ea9b19cb3afef1ad201b`

非官方 Android 移植版，基于 [JHDev2006/Super-Mario-Bros.-Remastered-Public](https://github.com/JHDev2006/Super-Mario-Bros.-Remastered-Public)（基础提交 `7fe1ff7`），面向 **Retroid Pocket Duo Lite**（Android 15，arm64-v8a）。本版本是累计更新至 v27 的发布包。

## 更新内容

- **v27 桌面图标修复**：为 Android 启动器单独生成自适应图标前景、背景及 192×192 兼容图标；橙色问号砖块缩放至画布中央约 64% 并保持像素风清晰，四角四个黑点完整显示，解决 v25 桌面只显示放大问号、四角黑点被系统蒙版裁掉的问题。
- **v25 简体中文置顶**：语言列表中**简体中文排在最前面**；国旗改为按语言代码映射，避免语言重排后国旗错位，同时不影响制作人员名单界面的国旗。
- **双语 README**：README 默认中文并附英文说明，更新最新下载文件名与版本记录。
- **保留 v24 及此前全部改动**：
  - 面向 Retroid Pocket Duo Lite 的 Android 移植：上屏单屏显示、实体手柄支持、ROM 自动导入与哈希校验。
  - 简体中文本地化（`zh_cn`），修复菜单、免责声明、游戏内设置等处的字间距；游戏 HUD 的 "MARIO / WORLD / TIME" 保持英文。
  - 手柄默认键位为 **A = 返回，B = 确认**；控制器设置提供可触屏点击的“重置按键绑定”行。
  - 自定义关卡编辑器掌机触屏模式：屏幕常驻按钮、手势操作和“更多工具”抽屉。
  - 资源包字体贴图完整打包、无效字体安全回退、创建完成后自动刷新资源包列表。

## 安装与运行

1. 下载 `smb1r-android-v27.apk` 并安装到掌机；如系统提示，请允许文件管理器“安装未知应用”。
2. 必须自备原版《超级马力欧兄弟》（SMB1）NES ROM；仓库不包含 ROM 或原版任天堂素材。
3. 首次启动时在 ROM 校验界面选择 ROM 文件，或把 `.nes` 放入 `Download`、`/sdcard/roms`、`/sdcard/SMB1R` 或应用外部专属目录后重启应用自动导入。
4. 后续更换 ROM：进入 **设置 → 数据 → 重新校验 ROM**，现有存档会保留。
5. 在 **设置 → 视频** 中选择 16:9 分辨率并开启全屏选项，可全屏显示并隐藏系统状态栏。
6. 默认手柄键位：**A = 返回，B = 确认**。

## 已知问题与限制

- **资源包 → 打开文件夹**：资源包位于应用私有目录，其他应用无权访问，Android 上暂时无法直接打开文件管理器。
- **自定义关卡**：可通过 Level Share Square（LSS）在线浏览和下载关卡；通过复制本地 `.lvl` 文件导入暂不可行。
- 在掌机上创建新资源包时界面会阻塞约 15～20 秒。
- 仅在 Retroid Pocket Duo Lite（Android 15）上测试过，其他 Android 设备未经测试。
- 清除应用数据或卸载前请自行备份存档；存档、设置和自定义关卡位于应用私有数据目录。

## 源码与许可

- 对应源码：本仓库标签 `v27`（分支 `android-port-publish`）。
- 上游项目：[JHDev2006/Super-Mario-Bros.-Remastered-Public](https://github.com/JHDev2006/Super-Mario-Bros.-Remastered-Public)，基础提交 `7fe1ff7`。
- 许可证：**GNU GPLv3**，详见仓库 `LICENSE` 与 `credits.txt`。
- 本项目为与任天堂无关联的非官方同人项目，不包含 NES ROM 或原版任天堂素材。

---

## English summary

Unofficial Android port of Super Mario Bros. Remastered for **Retroid Pocket Duo Lite** (Android 15, arm64-v8a), cumulative through **v27**.

Highlights:

- **v27 launcher icon fix**: dedicated Android adaptive icon assets; the orange question block is scaled to about 64% of the canvas so all four black corner dots remain visible under launcher masks.
- **v25 language order**: Simplified Chinese is now the first language option, with locale-code flag mapping.
- Bilingual README (Chinese default) and all cumulative fixes through v24: Chinese localization and spacing fixes, **A = Back / B = Confirm**, handheld touch level editor, resource-pack font fixes.

You must provide your own original Super Mario Bros. (SMB1) NES ROM. No ROM or original Nintendo assets are included. Licensed under GNU GPLv3. Not affiliated with or endorsed by Nintendo.