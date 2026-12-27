# SMB1R Android Port — v24 (Retroid Pocket Duo Lite)

**Tag:** `android-v24`
**Asset:** `smb1r-android-v24.apk` (signed release, arm64-v8a)
**Size:** 131,263,995 bytes
**SHA-256:** `a3a32a120fbd5f36cbb3bb02c0754ae10f457c20cb53fb0f30be664888fa98e3`

Unofficial Android port of Super Mario Bros. Remastered for the Retroid Pocket Duo Lite (Android 15). This release is a cumulative build through v24.

## Highlights

- Android port tailored for Retroid Pocket Duo Lite: single top-screen display, physical gamepad support, and automatic ROM import with hash verification.
- Simplified Chinese localization (`zh_cn`), including pixel-font fallback and spacing fixes for menus, disclaimer, in-game settings, and long text.
- Gameplay HUD labels ("MARIO", "WORLD", "TIME") kept in the original English style.
- Controller mapping changed to **A = Back, B = Confirm**; controller settings include a touch-tappable "Reset Key Bindings" row.
- Handheld touch UI for the custom level editor: on-screen buttons, gestures, and a "more tools" drawer.
- v24 fixes:
  - Creating a new resource pack now copies all font atlases (including font PNGs that Godot skips in export) using `.txt` binary carriers.
  - Invalid or incomplete resource-pack fonts safely fall back to the default font instead of squeezing HUD/UI text.
  - The resource pack list refreshes automatically after creating a new pack.

## Installation

1. Download `smb1r-android-v24.apk`.
2. Install on the device (allow "Install unknown apps" if prompted).
3. Launch the app and provide **your own original Super Mario Bros. (SMB1) NES ROM**:
   - tap **BROWSE FILES... / 选择文件...** and pick the `.nes` file, or
   - place the `.nes` in `Download`, `/sdcard/roms`, `/sdcard/SMB1R`, or the app's external files folder and restart the app for auto-import.
4. To replace the ROM later, use **Settings → Data → Reverify ROM / 重新校验 ROM**. Existing saves are preserved.

### Controls and display

- Default gamepad mapping: **A = Back, B = Confirm**.
- Uses the top screen of the Dual Screen handheld.
- Under **Settings → Video**, select a 16:9 aspect ratio and enable the fullscreen option for full-screen play.

## Known issues and limitations

- **Resource Packs → Open Folder** does not open a file manager on Android yet. Resource packs are stored in app-private storage, so the system only shows a generic app chooser. Planned fix: move resource packs to the app's external files directory and open the system DocumentsUI.
- **Custom levels**: Level Share Square online browsing/downloading works when network access is available. Importing a local `.lvl` file via folder copy is not practical on Android yet for the same private-storage reason (and there is no file-picker import button).
- Creating a new resource pack blocks the UI for roughly 15-20 seconds.
- Only tested on a Retroid Pocket Duo Lite (Android 15); other Android devices are untested.
- Clearing app data or uninstalling removes saves, settings, and custom levels.

## Source and license

- Corresponding source code: this repository at tag `android-v24` (branch `android-port-publish`).
- Based on [JHDev2006/Super-Mario-Bros.-Remastered-Public](https://github.com/JHDev2006/Super-Mario-Bros.-Remastered-Public) at commit `7fe1ff7`.
- Licensed under the **GNU GPLv3**; see `LICENSE` and `credits.txt` in the source tree.
- No NES ROM or original Nintendo assets are included. Super Mario Bros. is a trademark of Nintendo; this is an unofficial fan project and is not affiliated with or endorsed by Nintendo.