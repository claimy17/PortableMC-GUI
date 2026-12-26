
# PortableMC Lightweight GUI <img width="64" height="35" alt="icon" src="https://github.com/user-attachments/assets/177c931d-477c-46bc-bb7a-6cd8dc7e80f4" />

<img width="521" height="493" alt="Screenshot 2026-12-26 231355" src="https://github.com/user-attachments/assets/30ab6740-c696-499e-8c5b-8b55f5a93715" />
<img width="521" height="493" alt="Screenshot 2026-12-26 231317" src="https://github.com/user-attachments/assets/8fbd0fe8-0adb-4699-9e90-9ae135f9f70f" />

A fast, lightweight, native graphical user interface built in pure **C / Objective-C** for **[PortableMC](https://github.com/theorzr/portablemc)** across **Windows**, **Linux**, and **macOS**, featuring zero heavy runtime dependencies, native system toolkits (Win32, GTK3, Cocoa), and built-in Modrinth integration.

---

## Features

- **Cross-Platform Native Binaries**:
  - **Windows (`Win32 C`)**: 3D isometric cube startup animation, interactive dot-matrix background, optional `PortableMC-Setup.exe` all-in-one installer, and a ~300 KB standalone portable `.exe`.
  - **Linux (`GTK3 + Cairo C`)**: Native executable bundled with `install.sh` and `uninstall.sh` scripts for desktop menu integration.
  - **macOS 11+ (`Cocoa + QuartzCore Objective-C`)**: Universal Binary (`Intel x86_64` + `Apple Silicon`) packaged as `PortableMC-GUI.app`.
- **1-Click "Boost FPS" Optimization Pack**: Automatically downloads and installs **Sodium**, **Lithium**, **FerriteCore**, **EntityCulling**, and **Fabric API** compatible with your selected Minecraft version and mod loader.
- **Built-in Modrinth Catalog (`Search Mods`)**: Search and install thousands of mods directly inside the launcher without opening a web browser.
- **1-Click Mod & World Importer (`+ Mod` / `+ World`)**: Easily import local `.jar` mods or extract `.zip` world archives (and world folders on macOS) directly into your game directory.
- **Auto-Close Mode (`0 MB RAM` in-game)**: Automatically closes the launcher the moment Minecraft starts, freeing up 100% of background memory for maximum FPS.
- **Isolated Version Instances (`Isolated`)**: Keep mods, worlds, skins, and configurations separated per Minecraft version inside `instances/<version>/` to prevent mod conflicts.
- **Automatic Offline Skin & Cape Setup**: Importing a `.png` skin or cape automatically configures `CustomSkinLoader` and downloads the right version from Modrinth if missing.
- **Auto-Updating Version List *(Requires Internet)***: Automatically loads every new Minecraft release, snapshot, alpha, and beta version directly from Mojang as soon as it comes out *(an internet connection is required to view all versions; otherwise, an offline fallback list is shown)*.
- **Dual Authentication & Mod Loaders**: Supports offline usernames and Microsoft device-code login (`https://microsoft.com`), compatible with **Vanilla**, **Fabric**, **Forge**, **NeoForge**, and **Quilt**.
- **Persistent Configuration**: Automatically saves your theme (Light/Dark), username, mod loader, game directory, and preferences across sessions.

---

## Installation & Usage

Download the latest packages from the **[Releases](../../releases)** page:

- **Windows**: Place **`PortableMC-GUI.exe`** alongside `portablemc.exe` (or run **`PortableMC-Setup.exe`** if built with the installer).
- **Linux**: Extract **`PortableMC-GUI-Linux.tar.gz`** and run `./install.sh` to install the app, desktop shortcut, and `portablemc` backend automatically (use `./uninstall.sh` to remove).
- **macOS 11+**: Extract **`PortableMC-GUI-macOS.zip`**, move `PortableMC-GUI.app` to **Applications**, and right-click > **Open** on first launch *(requires `portablemc` CLI via `pip3 install portablemc` or `brew install portablemc`)*.

---

## Building from Source

- **Windows (MinGW-w64):**
  ```bat
  windres app.rc -O coff -o app.res
  gcc -Wall launcher.c modrinth.c app.res -o PortableMC-GUI.exe -mwindows -static -static-libgcc -lcomctl32 -lshell32 -lgdi32 -lmsimg32 -ldwmapi -luxtheme -lole32 -lwininet -lwinmm -Os -s
  ```
- **Linux (GCC + GTK3):**
  ```bash
  gcc launcher_linux.c modrinth.c -o PortableMC-GUI \$(pkg-config --cflags --libs gtk+-3.0) -lm -Os -s
  ```
- **macOS 11+ (Clang + Cocoa Universal):**
  ```bash
  clang -fobjc-arc -arch arm64 -arch x86_64 -mmacosx-version-min=11.0 launcher_mac.m modrinth.c -framework Cocoa -framework QuartzCore -o PortableMC-GUI -Os
  ```

---

## Security Notice

Unsigned open-source binaries may trigger OS warnings:
- **Windows:** Click **More info > Run anyway** in SmartScreen.
- **macOS:** Right-click **`PortableMC-GUI.app`** and select **Open**.

---

## License

MIT License. `PortableMC` is developed by its respective authors.

![GitHub all releases](https://shields.io)

