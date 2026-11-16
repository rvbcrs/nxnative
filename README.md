<div align="center">
  <a href="README.md"><b>Overview &amp; Guide</b></a> &nbsp;&nbsp;|&nbsp;&nbsp;
  <a href="SUPPORTED_GAMES.md"><b>Supported Games (155+)</b></a> &nbsp;&nbsp;|&nbsp;&nbsp;
  <a href="CONTRIBUTING.md"><b>Contributing</b></a> &nbsp;&nbsp;|&nbsp;&nbsp;
  <a href="https://gitlab.com/rennan-group2/nxnative_Launcher/-/releases/permalink/latest"><b>Latest Release (.dmg)</b></a> &nbsp;&nbsp;|&nbsp;&nbsp;
  <a href="https://github.com/seedds/nxnative"><b>Upstream Engine (seedds/nxnative)</b></a>
</div>

<br>

<div align="center">
  <p align="center">
    <img src="docs/images/logo.png" width="140" alt="NxNative Launcher Official Logo" />
  </p>
  <h1 align="center">NxNative Launcher (NativePort)</h1>
  <p align="center">
    <strong>Apple Liquid Glass macOS &amp; iOS/iPadOS Launcher for <code>nxnative</code></strong><br>
    Native ARM64 Nintendo Switch 1 &amp; 2 recompiled games on <strong>Apple Silicon (<code>macOS 26.6+ Tahoe</code> &amp; <code>iOS 26.0+ / iPadOS 26.0+</code>)</strong> powered by <strong>Apple Metal 4</strong>
  </p>
</div>

> [!IMPORTANT]
> **Disclaimer**: NxNative Launcher is an **anti-piracy** project. It does **not** distribute, host, or link to any Nintendo game, firmware, or encryption keys (`prod.keys`), and it never will. It only works with games and keys that you legally dumped yourself from your own console. Piracy is not supported. This project is not affiliated with or endorsed by Nintendo.

---

## Table of Contents

- [Overview](#overview)
- [iOS and iPadOS Companion App](#ios-and-ipados-companion-app)
- [What's New in v2.1.0](#whats-new-in-v210)
- [Supported Games & Hardware Tiers](#supported-games-and-hardware-tiers)
- [Quick Start & Upgrade Guide](#quick-start-and-upgrade-guide)
- [Zelda: Ocarina of Time (Switch 2) Optimizations](#zelda-ocarina-of-time-switch-2-optimizations)
- [Zero-Hang Launcher Architecture](#zero-hang-launcher-architecture)
- [Project Structure](#project-structure)
- [Acknowledgements & Legal Notice](#acknowledgements-and-legal-notice)

---

## Overview

**NxNative Launcher** wraps [`seedds/nxnative`](https://github.com/seedds/nxnative) in a controller-friendly macOS & iOS/iPadOS experience built with **SwiftUI + Apple Liquid Glass**. Instead of traditional JIT emulation, games are ahead-of-time recompiled into native ARM64 Mach-O binaries with SPIR-V shaders translated to **Apple Metal 4**.

<p align="center">
  <img src="docs/images/gifs/general_ui.gif" width="88%" alt="NxNative Launcher macOS Platform UI Demo">
</p>

---

## iOS and iPadOS Companion App

Alongside macOS, **NxNative includes a native companion app (`frontend-ios` / `DmShell`) for iPhone and iPad (`iOS 26.0+ / iPadOS 26.0+` with Metal 4)** — built with the same controller-ready **Apple Liquid Glass Console Hub** aesthetic (`NXIosConsoleLibraryView`).

<p align="center">
  <img src="docs/images/gifs/iOS%26iPadOS.gif" width="88%" alt="NxNative iOS and iPadOS Companion App Demo">
</p>

### How the iOS & iPadOS App Works

1. **Standalone Game IPA or Multi-Game Console Hub (`DmShell`)**:
   - Port titles from the macOS Launcher in either mode: build a self-contained **standalone per-game `.ipa`** or deploy the unified **Console Hub (`DmShell`)**, where ported Switch titles appear as embedded frameworks in a single console-style library complete with promotional artwork, game states, and Quick Play.
2. **High-Speed USB AFC RomFS Transfer & Identity Verification**:
   - To avoid slow multi-gigabyte `.ipa` installations, large game **RomFS data is streamed directly over USB via Apple File Conduit (`afcclient` / `libimobiledevice`)** into the app's `Documents` sandbox, guarded by cryptographic identity verification (`RomfsIdentityVerifier`) and on-device caching so verified data is never re-copied needlessly.
3. **Automated IPA Health Check & Deployment (`devicectl` / AltServer)**:
   - Prior to deploying via Apple `devicectl` or generating packages for sideloading (AltServer / SideStore), the macOS Launcher runs **IPA Health Diagnostics & Auto-Repair**, validating the executable binary, `Info.plist`, and split `.metallib` shader libraries.
4. **Adaptive Touch Controls, Layout Editor & Gamepad Support**:
   - Features dedicated **2D**, **3D**, and **Tap** on-screen touch layouts (including swipe-to-look 3D right-stick camera control), a built-in interactive **Touch Layout Editor** (`TouchLayoutEditorView`) for resizing and repositioning every button, plus full **Bluetooth / USB Controller support** (auto-hiding touch overlays when a physical controller connects, with per-game button remapping).
5. **Liquid Glass Themes, Per-Game Settings & iCloud Cross-Save**:
   - Customize highlight themes and language inside the Personalization drawer (`PersonalizationSheetView`), adjust per-game frame rate, render scale, docked/handheld mode, and rumble toggles (`ShellSettingsView`), and share saves (`save/`) across Mac, iPhone, and iPad with automatic backup exclusion for heavy game data.

---

## What's New in v2.1.0

- **Guided Onboarding Wizard**: Checks Xcode Command Line Tools, Homebrew, `.NET`, Python (`zbic`), Switch encryption keys (`prod.keys`), and local artwork on first launch.
- **Direct DMG Auto-Updater**: Downloads and installs GitLab `.dmg` releases directly inside the launcher (even when running from a standalone `.app` outside a git checkout), with animated Liquid Glass progress and automatic relaunch.
- **Rate-Limit-Safe GitLab Sync**: Adds a 30-minute cooldown between background `git fetch` checks, eliminates duplicate mirror retries against the same GitLab remote, respects HTTP `429 Retry-After` headers, and caps unauthenticated API tag lookups.
- **iOS AFC USB Transfer & IPA Health/Repair**: Transfers RomFS over USB via Apple File Conduit with cryptographic identity verification, device verification caching, IPA bundle integrity repair, and updated iOS shell visual themes.
- **Zelda: Ocarina of Time (`0400486024DEC000`) Enhancements**: Adds a dedicated render-scale patcher (`720p`, `1080p`, `1440p`, `4K`, `Ultrawide`), a prebuilt `dmhost` binary, and isolated per-title patching.
- **Upstream Engine Sync (`seedds/nxnative`)**: Merges NativeAOT, Vulkan/MSAA, counter report, sampler CRC-16, atomic memory ordering, and 155+ game profile updates.
- **Localized Menu Bar**: Synchronizes native macOS menu bar items with the active launcher language.

---

## Supported Games and Hardware Tiers

NxNative currently tracks **155 tested game profiles** (`149 NVN`, `3 OpenGL`, `4 Vulkan`) across Nintendo Switch 1 and Nintendo Switch 2.

| Memory Tier | Mac Hardware | iPhone / iPad Hardware | Playable Catalog |
| :--- | :--- | :--- | :--- |
| **4 GB Tier** | Any Apple Silicon (M1+) | iPhone 15 Pro+ / iPad M1+ (8 GB) | 37 titles |
| **8 GB Tier** | M1 / M2 / M3 / M4 (8–16 GB) | A17 Pro+ / M2+ (8 GB) | 114 titles |
| **16 GB+ Tier** | 16 GB+ Unified Memory | Mac only for Switch 2 (`NVN2`) | All 155 titles |

### Verified Nintendo Switch 2 Titles (`0400...`)

| Title | Title ID | Engine & Backend | Profile |
| :--- | :--- | :--- | :--- |
| Donkey Kong Bananza | `040074A01BF12000` | Nintendo EPD (`sead / agl / gsys`) · NVN2 | [Notes](dm/games/040074A01BF12000/README.md) |
| Fire Emblem Fortune's Weave | `04007EF01F8AE000` | Intelligent Systems · NVN2 | [Notes](dm/games/04007EF01F8AE000/README.md) |
| Hyrule Warriors: Age of Imprisonment | `04003F40232DE000` | Koei Tecmo KTGL · NVN2 | [Notes](dm/games/04003F40232DE000/README.md) |
| Kirby Air Riders | `040077201BE50000` | `phx` / `Aurora` · NVN2 | [Notes](dm/games/040077201BE50000/README.md) |
| Mario Kart World | `0400C3F00006E000` | Nintendo EPD (`sead / agl / gsys`, Pia) · NVN2 | [Notes](dm/games/0400C3F00006E000/README.md) |
| Mario Tennis Fever | `0400D4201C6EA000` | Camelot / NintendoWare · NVN2 | [Notes](dm/games/0400D4201C6EA000/README.md) |
| Pokémon Pokopia | `0400A3A01EE4C000` | Koei Tecmo KTGL · NVN2 | [Notes](dm/games/0400A3A01EE4C000/README.md) |
| Splatoon Raiders | `0400380020056000` | Nintendo EPD (`sead / agl / gsys`) · NVN2 | [Notes](dm/games/0400380020056000/README.md) |
| Star Fox | `0400E88025B1A000` | `vrender` / `vfs`, Wwise · NVN2 | [Notes](dm/games/0400E88025B1A000/README.md) |
| The Legend of Zelda: Ocarina of Time | `0400486024DEC000` | Nintendo EPD (`sead / agl / gsys`, Havok, CRIWARE) · NVN2 | [Notes](dm/games/0400486024DEC000/README.md) |
| Yoshi and the Mysterious Book | `0400245021D2C000` | Unreal Engine 5.4.4 · NVN2 | [Notes](dm/games/0400245021D2C000/README.md) |

See the complete 155-title compatibility matrix and chronological feature history in [**SUPPORTED_GAMES.md**](SUPPORTED_GAMES.md).

---

## Quick Start and Upgrade Guide

### Requirements
- **macOS 26.6+ (Tahoe)** on Apple Silicon (`M1`–`M5`) with **Xcode 27.2+** (Metal 4 SDK)
- **iOS 26.0+ / iPadOS 26.0+** (for mobile deployment)
- Legally dumped game files (`.nsp` / `.xci` or extracted `ExeFS` + `RomFS`) and user-supplied Switch encryption keys (`prod.keys`)

### How to Play
1. Download **`NxNative_Launcher.dmg`** from the [**Latest GitLab Release**](https://gitlab.com/rennan-group2/nxnative_Launcher/-/releases/permalink/latest).
2. Open the DMG and drag **`NxNative_Launcher.app`** into `/Applications` (or your preferred workspace folder).
3. Launch **`NxNative_Launcher.app`** and complete the **Guided Onboarding Wizard** to verify Homebrew, `.NET`, Python, Xcode CLI tools, and keys.
4. Open the **Port** tab, select your legally dumped game directory or ROM, and click **Port Game**.
5. Launch directly from the **Library** deck with keyboard, mouse, or any Switch / PlayStation / Xbox controller.

### Upgrading an Existing Setup
- **From inside the Launcher (v2.0.1+)**: Open **System → Updates** (or accept the update banner) and click **Download & Install DMG Update** to swap the app bundle and relaunch automatically.
- **Manual DMG Upgrade**: Download `NxNative_Launcher.dmg`, replace `NxNative_Launcher.app`, and launch normally. Previously ported `.app` game bundles, save files, and per-game settings stay intact.

### Building from Source
```bash
git clone https://gitlab.com/rennan-group2/nxnative_Launcher.git nxnative
cd nxnative
./scripts/build_gui.sh
```
This compiles the release SwiftUI launcher (`cd gui && swift build -c release`) and assembles a signed `NxNative_Launcher.app`.

---

## Zelda Ocarina of Time Switch 2 Optimizations

Dedicated per-title runtime support for **`0400486024DEC000`** keeps upstream runtime files isolated while delivering:
- **Render-Scale Profiles**: `720p`, `1080p`, `1440p`, `4K`, and `Ultrawide` presets via `scripts/apply_oot_patches.py`.
- **60 FPS Cutscene & Frame Pacing Fixes**: Bypasses NDVE neural scaling bottlenecks and aligns `frame_step` vsync cleanly.
- **AMD FidelityFX CAS**: Interactive Liquid Glass sharpening slider in per-game settings.
- **Metal 4 Foliage & Texture Fixes**: `1024` threadgroups limit prevents GPU page faults, `DM_TEX_RELEASE=1` fixes corrupted textures, and HMMA compile optimization cuts shader build time from ~932s to ~3.5s.
- **Prebuilt `dmhost` Binary**: Eliminates slow first-time shader/host recompilation delays.

---

## Zero-Hang Launcher Architecture

1. **6-Second Launch Watchdog**: Automatically clears busy launching state, logs diagnostics, and plays an error chime if an OS launch fails to respond.
2. **2-Second Bounded Subprocesses**: Auxiliary `xattr`, `codesign`, and `xcrun` calls enforce hard timeouts and never stall UI state.
3. **Selective Codesigning**: Never runs `codesign --deep` across 10–30 GB game bundles; signs only executable wrappers (`~0.05s`).
4. **Full Environment Inheritance**: Merges `DM_*` runtime overrides onto `ProcessInfo.processInfo.environment` so `HOME`, `USER`, and `PATH` are preserved.

---

## Project Structure

- `gui/` — Swift Package for **NxNative Launcher** (SwiftUI Liquid Glass views, ViewModels, AFC/iOS deploy, DMG updater, gamepad navigation)
- `dm/` — Ahead-of-time recompiler host (`dmhost`), game profiles (`dm/games/`), Metal 4 / Vulkan shader pipeline, and Python tooling (`dm/tools/`)
- `frontend-ios/` — iOS & iPadOS shell app with touch controller themes and on-device save management
- `scripts/` — Build, DMG packaging, GitLab release publishing (`gitlab_release.sh`), and per-title patch helpers

---

## Acknowledgements and Legal Notice

- Core ahead-of-time recompiler and runtime engine by [`seedds/nxnative`](https://github.com/seedds/nxnative).
- Community testing and repository contributions from `kidwithasword` and `swordboi`.
- See [CONTRIBUTING.md](CONTRIBUTING.md) for guidelines on submitting clean-room profiles and patches.

> [!NOTE]
> **Legal Notice**: NxNative Launcher includes no copyrighted Nintendo code, firmware, decryption keys, or game assets. Users must supply their own legally dumped game files and keys.
