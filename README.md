# Super Mario Bros Remastered

A Remake / Celebration of the original 'Super Mario Bros.' games. Features new levels, custom modes, new characters, alongside a full level editor / custom level system!

> **Unofficial Android Port (Retroid Pocket Duo Lite)**
> This repository is a fork of [JHDev2006/Super-Mario-Bros.-Remastered-Public](https://github.com/JHDev2006/Super-Mario-Bros.-Remastered-Public) (based on commit `7fe1ff7`) with an unofficial Android port for Retroid Pocket Duo Lite.
> It is licensed under the GNU GPLv3 (see [LICENSE](LICENSE)). This is a fan project, not an official release, and is not affiliated with or endorsed by Nintendo.

<img width="3840" height="2160" alt="SMB1R_BANNER_printable" src="https://github.com/user-attachments/assets/ed0e97a8-614a-44e2-b69f-2654fca6196c" />

### Art by [@krystalphantasm.bsky.social](https://bsky.app/profile/krystalphantasm.bsky.social/post/3lvgmgvjeks2f)

### Download (original upstream releases): https://github.com/JHDev2006/Super-Mario-Bros.-Remastered-Public/releases

### Android port downloads: see the Releases page of this repository

# Requires an original SMB1 NES ROM to play! None of the original assets are contained in the source code, unless it was originally made by us!

# This does NOT act as a replacement for the original Super Mario Bros. games. Super Mario Bros. & Super Mario Bros.: The Lost Levels, can be played now on Nintendo Switch, through Nintendo Switch Online

## Features
- Super Mario Bros., Super Mario Bros.: The Lost Levels, Super Mario Bros. Special and All Night Nippon: Super Mario Bros. Fully recreated from the ground up!
- Improved physics / level design
- Resource Packs! Fully customize how the game looks and sounds.
- Custom Characters - Add in your own characters to use in game.
- Fully Open Source!
- Level Share Square Partnered
- Portable mode by creating `portable.txt` in the executable directory

## Android Port (Retroid Pocket Duo Lite)

Unofficial Android port of SMB1R, built for the **Retroid Pocket Duo Lite** (Android 15, arm64-v8a). It has only been tested on that device; other Android devices are untested.

### Requirements
- Retroid Pocket Duo Lite (Android 15) or a similar arm64-v8a Android device (untested).
- An **original Super Mario Bros. (SMB1) NES ROM**, which is **not included**. The app checks the ROM hash during import and only accepts a valid vanilla SMB1 NES dump.
- Internet access for Level Share Square (LSS) online level browsing/downloading.

### Installation and first run
1. Download the signed APK from the **Releases** page of this repository (for v24: `smb1r-android-v24.apk`).
2. Install it on the device. You may need to allow "Install unknown apps" for your file manager.
3. Launch the app. On the ROM verification screen, either:
   - tap **BROWSE FILES... / 选择文件...** and pick your `.nes` ROM, or
   - put the `.nes` file in `Download`, `/sdcard/roms`, `/sdcard/SMB1R`, or the app's external files folder and restart the app to let it auto-import the ROM.
4. To replace the ROM later, open **Settings → Data → Reverify ROM / 重新校验 ROM**. Existing saves are kept.

### Controls and display
- Physical gamepad is supported; the default mapping is **A = Back, B = Confirm**.
- The game runs on the single top screen of the Dual Screen handheld.
- Under **Settings → Video**, use a 16:9 aspect ratio and enable the fullscreen option for full-screen play (the system status bar can otherwise remain visible).
- The custom level editor has a touch-friendly handheld mode: on-screen buttons, gestures, and a "more tools" drawer.

### Changes in this port (through v24)
- Android port for Retroid Pocket Duo Lite: single top-screen display, physical gamepad support, and automatic ROM import with hash verification.
- Simplified Chinese localization (`zh_cn`) with pixel-font fallback and spacing fixes for menus, disclaimer, and in-game settings. Gameplay HUD labels ("MARIO", "WORLD", "TIME") remain in English.
- Controller mapping changed to A = Back, B = Confirm, plus a touch-tappable "Reset Key Bindings" row in controller settings.
- Handheld touch UI for the custom level editor.
- v24 fixes: creating a new resource pack now includes all font atlases, invalid font data safely falls back instead of squeezing HUD/UI text, and the resource pack list refreshes automatically after creation.

### Known issues and limitations
- **Resource Packs → Open Folder** currently does not open a file manager on Android. Resource packs are stored in the app's private storage (`/data/user/0/io.github.maxwall.smb1r/files/resource_packs`), which other apps cannot access; the OS only shows a generic app chooser. Planned fix: move resource packs to the app's external files directory and open the system DocumentsUI.
- **Custom levels**: browsing and downloading levels from Level Share Square works when the network is available. Importing a local `.lvl` file by copying it into `custom_levels` is not currently practical on Android for the same private-storage reason as resource packs (and there is no file-picker import button).
- Creating a new resource pack blocks the UI for roughly 15-20 seconds on device.
- Android builds are unsigned/unverified on devices other than the tested Retroid Pocket Duo Lite.
- Saves, settings, and custom levels stay in the app's private data directory; clearing app data or uninstalling removes them.

### Building the Android APK

Requirements: Godot 4.6.1 with Android export templates, JDK 17, Android SDK (build-tools + platform tools), Python 3, and an arm64-v8a Android device for testing.

`export_presets.cfg` in this repository is sanitized: **no keystore path or password is stored in Git**. Supply signing credentials through environment variables when exporting/building locally (never commit them):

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
- Keep your release keystore and its passwords backed up outside the repository. Future updates must be signed with the same keystore, otherwise users cannot install them over the previous version or keep their data.
- `tools/finalize_apk.py` uses `ANDROID_HOME`/`ANDROID_SDK_ROOT` (or `ANDROID_BUILD_TOOLS`) to locate `zipalign` and `apksigner`, and reads signing credentials from `SMB1R_KEYSTORE`, `SMB1R_KEY_ALIAS`, and `SMB1R_KEYSTORE_PASSWORD`.

## Downloading

### Windows/Linux
1. Go to the 'Releases' page
2. Look for the latest version
3. Download the .zip for your OS
4. Extract and run
5. Enjoy!

### macOS (Unofficial)
1. Go to the [macOS repo](https://github.com/yuriko-shimizu/Super-Mario-Bros.-Remastered-Public-Mac/releases)
2. (NOTE: THIS IS AN UNOFFICIAL FORK OF THE GAME)
3. Look for the latest version
4. Download the .zip file
5. Extract, drag into the 'Applictions' folder and run
6. Enjoy!

## Importing for editing
1. Download the source
2. Download Godot 4.6.1
3. Import the project
4. Enjoy!

## Contributing
You are more than welcome to contribute any fixes / improvements you'd like, simply open a pull request, and I'll review it ASAP!

## System Requirements

Please refer to the Godot engine requirements for minimum and recommended hardware specifications.

[Minimum Requirements](https://docs.godotengine.org/en/latest/about/system_requirements.html#desktop-or-laptop-pc-minimum)

[Recommended Requirements](https://docs.godotengine.org/en/latest/about/system_requirements.html#id3)


## Issues
When opening an issue, please keep it to one report, per post, and try and be as helpful as possible, when telling us what has occured, so that its as easy to fix as possible.
Please do not open issues, for feature requests, suggestions, or opinions. BUG REPORTS ONLY

## Known Issues
There are a couple known issues, mainly due to being built off of Godot, and these issues existing in the engine itself.
- Physics are weird, when interacting with corners + the camera barrier
- Drop shadows jitter when playing with "Smooth Rendering"
- Several entities jitter at times.

## Credits and License

Original project by JoeMama / JHDev2006 and contributors; see [credits.txt](credits.txt) for the full credits.

This project is licensed under the **GNU General Public License v3.0**; see [LICENSE](LICENSE). Modified Android port source is available in this repository under the same license. Android port changes by maxwall-0125.

This is an unofficial fan project. Super Mario Bros. and related names are trademarks of Nintendo. No NES ROM or original Nintendo assets are bundled with this repository or its releases; you must provide your own legally obtained ROM.