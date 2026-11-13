#!/usr/bin/env bash
# ==============================================================================
# NxNative Launcher - GitLab Release & DMG Publisher
# ==============================================================================
# This script builds the production application, creates the compressed .dmg,
# and publishes/attaches it to GitLab Releases, keeping the latest release updated.
# ==============================================================================

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
WORKSPACE_DIR="$(cd "$REPO_ROOT/.." && pwd)"

GITLAB_PROJECT="88419597"
GITLAB_URL="https://gitlab.com"
DMG_NAME="NxNative_Launcher.dmg"
DMG_PATH="$WORKSPACE_DIR/$DMG_NAME"
APP_PATH="$WORKSPACE_DIR/NxNative_Launcher.app"

echo "=================================================="
echo "  NxNative Launcher - GitLab Release Packaging    "
echo "=================================================="

# 1. Build GUI application
echo "==> [1/3] Building production Swift GUI..."
"$SCRIPT_DIR/build_gui.sh"

# Extract Version from Info.plist
VERSION=$(/usr/libexec/PlistBuddy -c "Print :CFBundleShortVersionString" "$APP_PATH/Contents/Info.plist" 2>/dev/null || echo "2.1.7")
TAG_NAME="v$VERSION"

echo "==> Target Version: $TAG_NAME"

# 2. Package DMG
echo "==> [2/3] Building compressed DMG ($DMG_NAME)..."
"$SCRIPT_DIR/create_dmg.sh"

if [ ! -f "$DMG_PATH" ]; then
    echo "❌ Error: DMG creation failed. $DMG_PATH does not exist."
    exit 1
fi

DMG_SIZE=$(ls -lh "$DMG_PATH" | awk '{print $5}')
echo "==> DMG successfully created: $DMG_PATH ($DMG_SIZE)"

# 3. GitLab Release Integration
echo "==> [3/3] Preparing GitLab Release for $TAG_NAME..."

TOKEN="${GITLAB_TOKEN:-${GL_TOKEN:-}}"
if [ -z "$TOKEN" ]; then
    REMOTE_URL=$(git -C "$REPO_ROOT" remote get-url gitlab 2>/dev/null || git -C "$REPO_ROOT" remote get-url origin 2>/dev/null || true)
    TOKEN=$(echo "$REMOTE_URL" | sed -nE 's/.*(glpat-[^@]+)@.*/\1/p')
fi

if [ -z "$TOKEN" ]; then
    echo "❌ Error: No GitLab API token found in GITLAB_TOKEN / GL_TOKEN or git remotes."
    exit 1
fi

if [ -n "$TOKEN" ]; then
    # Clean up older releases so ONLY the latest version is kept on GitLab
    echo "==> Cleaning up older releases on GitLab (keeping only $TAG_NAME)..."
    OLD_RELEASES=$(curl -s --header "PRIVATE-TOKEN: $TOKEN" "$GITLAB_URL/api/v4/projects/$GITLAB_PROJECT/releases?per_page=100" | python3 -c '
import sys, json
try:
    data = json.load(sys.stdin)
    target = sys.argv[1]
    for r in data:
        tag = r.get("tag_name", "")
        if tag and tag != target:
            print(tag)
except Exception:
    pass
' "$TAG_NAME")

    for old_tag in $OLD_RELEASES; do
        echo "   -> Removing older release $old_tag from GitLab..."
        ENC_TAG=$(python3 -c 'import sys, urllib.parse; print(urllib.parse.quote(sys.argv[1], safe=""))' "$old_tag")
        curl -s -X DELETE --header "PRIVATE-TOKEN: $TOKEN" "$GITLAB_URL/api/v4/projects/$GITLAB_PROJECT/releases/$ENC_TAG" > /dev/null || true
    done

    # Also clean up older generic packages from GitLab Package Registry
    OLD_PKG_IDS=$(curl -s --header "PRIVATE-TOKEN: $TOKEN" "$GITLAB_URL/api/v4/projects/$GITLAB_PROJECT/packages?per_page=100" | python3 -c '
import sys, json
try:
    data = json.load(sys.stdin)
    target_ver = sys.argv[1]
    for p in data:
        if p.get("version") != target_ver and p.get("id"):
            print(p["id"])
except Exception:
    pass
' "$VERSION")

    for pkg_id in $OLD_PKG_IDS; do
        echo "   -> Removing older package ID $pkg_id from GitLab Package Registry..."
        curl -s -X DELETE --header "PRIVATE-TOKEN: $TOKEN" "$GITLAB_URL/api/v4/projects/$GITLAB_PROJECT/packages/$pkg_id" > /dev/null || true
    done

    echo "==> Uploading $DMG_NAME to GitLab Generic Package Registry..."
    PACKAGE_URL="$GITLAB_URL/api/v4/projects/$GITLAB_PROJECT/packages/generic/nxnative-launcher/$VERSION/$DMG_NAME"
    
    HTTP_CODE=$(curl -s -o /tmp/gl_upload.json -w "%{http_code}" \
        --header "PRIVATE-TOKEN: $TOKEN" \
        --upload-file "$DMG_PATH" \
        "$PACKAGE_URL")

    if [ "$HTTP_CODE" -eq 201 ] || [ "$HTTP_CODE" -eq 200 ]; then
        echo "✅ Package uploaded successfully to GitLab Package Registry!"
        DIRECT_DOWNLOAD_URL="$PACKAGE_URL"

        export TOKEN
        export GITLAB_PROJECT
        export TAG_NAME
        export DMG_NAME
        export DMG_SIZE
        export DIRECT_DOWNLOAD_URL="$PACKAGE_URL"

        python3 - << 'PYEOF'
import os, urllib.request, urllib.parse, json

token = os.environ.get("TOKEN", "")
project_id = os.environ.get("GITLAB_PROJECT", "88419597")
tag_name = os.environ.get("TAG_NAME", "")
dmg_name = os.environ.get("DMG_NAME", "")
dmg_size = os.environ.get("DMG_SIZE", "")
direct_url = os.environ.get("DIRECT_DOWNLOAD_URL", "")

desc = f"""### 🚀 NxNative Launcher {tag_name} — Official Release

Official native Apple Silicon release for **macOS 26.6+ (Tahoe)** with **Apple Metal 4** & **Xcode 27.2+**, including **iOS 26.0+ / iPadOS 26.0+** companion deployment support.

- **Package**: `{dmg_name}` ({dmg_size})
- **Direct Download**: [{dmg_name}]({direct_url})
- **Release Asset Mirror**: [Download via Release Assets](https://gitlab.com/rennan-group2/nxnative_Launcher/-/releases/{tag_name}/downloads/binaries/{dmg_name})
- **System Requirements**: Apple Silicon Mac (`M1`–`M5`) on **macOS 26.6+ (Tahoe)** and **Xcode 27.2+** (**Metal 4**)

---

### 🌟 Highlights & Fixes in {tag_name}

- **🛡️ The Legend of Zelda: Ocarina of Time (`0400486024DEC000`) Shader Split Hotfix**:
  - **Resolved 167-Row Shader Table Mismatch**: Fixed build error during porting (`shader_map.tsv: 167 row(s) only in the profile, 167 only in the split`) by restoring `/Layout2Shader/=layout`, `/Layout/=layout`, and `/Movie/=movie` to `shader_groups` in `dm/games/0400486024DEC000/game.tsv`. All 145 layout shaders and 22 movie compute shaders now map with 100% byte-for-byte fidelity to their profile packages (`ps_layout.bin`, `vs_layout.bin`, `cs_movie.bin`).
  - **Upstream Sync Hardening**: Added mandatory `shader_groups` verification into `scripts/apply_oot_patches.py` and `PatchService.swift`, guaranteeing that subsequent upstream merges or updater runs never revert the game profile's shader categorization.
  - **Dedicated Unit Test Verification**: Integrated `test_shader_groups_match_shader_map` into `dm/tools/tests/test_oot_render_scale.py` for continuous regression testing.
  - **Smart Diagnostic Hints in Build Pipeline**: Enhanced `build_ipa_from_nsp.py` with intelligent package grouping hints to quickly diagnose any RomFS prefix mismatches.

- **🔍 Comprehensive 160-Game Shader Catalog Audit**:
  - Performed an exhaustive audit across all 160 game profiles with checked-in shader maps in the repository, confirming 100% zero mismatches across the entire catalog.

- **🛡️ Transaction-Safe Upstream Engine Updater (Zero-Breakage Engine Updater)**:
  - **Isolated Shadow Staging Sandbox**: Engine synchronization (`seedds/nxnative`) now executes within a transaction-safe shadow staging branch (`_staging_upstream_sync_$$`). If upstream merges, patch re-applications, or test builds encounter any conflict or compilation regression, `main` and all ported game bundles remain 100% pristine and untouched.
  - **Unpatch -> Merge -> Repatch Architecture**: In-tree engine modifications are automatically reverted before merging from upstream, eliminating merge conflicts, followed by semantic re-application on the clean upstream base.
  - **Soft Degradation (P0 vs P1 Patch Isolation)**: Critical P0 engine compatibility hooks are strictly enforced, while optional P1 visual enhancements (such as 4K render-scale for specific titles) degrade gracefully to native resolution if upstream refactors internal shaders, ensuring upstream updates (including support for new titles) are never rolled back or blocked with exit code 1.
  - **Resilient Semantic Regex Patcher**: In-tree patching in `apply_oot_patches.py` now leverages flexible regular expression anchors, resilient against upstream whitespace, comment, and local variable shifts.
  - **Automatic Settings & Macro Preservation**: Protects `game.py` and `settings.tsv` macros during upstream synchronization.

- **🗡️ Diablo III: Eternal Collection (`01001B300B9BE000`) Support**:
  - **Blizzard Console Package Shader Reader (`d3cpk.py`)**: Full support for extracting Maxwell NVN shaders from Blizzard's proprietary `.cpk` archives (`CPKs/*.cpk`, `Update/CPKs/*.cpk` with `0xA1B2C3D4` magic), successfully extracting all 1,324 shaders in ~25 seconds.
  - **Verified Playable Profile**: 60 FPS gameplay, 6-channel AudioOut, memory layout (5 GB alias allocation), and complete bring-up across hero creation, Act I opening, and New Tristram. Requires Update 2.7.7.92380 (`v1441792`).

- **⚔️ Diablo II: Resurrected (`0100726014352000`) Support**:
  - **CASC Archive Reader (`casc.py`)**: Dedicated index and package splitter for extracting shaders directly from Blizzard CASC archives.

- **🎮 163 Verified Playable Titles Catalog (`SUPPORTED_GAMES.md`)**:
  - Updated compatibility matrix incorporating the latest upstream profiles from `seedds/nxnative`, expanding verified titles from 155 to 163.

- **⚡ Upstream Engine Synchronizations (124+ Commits Merged)**:
  - Metal compute kernel threadgroup sizing optimization for Apple Silicon M1/M2 (`max_total_threads_per_threadgroup` for kernels > 384 threads).
  - Modern Metal 4 lossy/lossless texture compression compatibility fix (`MTLTextureCompressionTypeLossless`).

---

### ✨ Core Platform & Launcher Capabilities

- **🖼️ Custom 16:9 Background Wallpaper (Hero Artwork)**:
  - **Direct Solution for Missing Banners & Black Backgrounds**: Users can select and apply custom 16:9 background wallpapers directly in the Game Settings modal, right alongside the game cover artwork.
  - **Universal Format Support (PNG, JPG, JPEG, WebP, SVG)**: Automatic hardware-accelerated downsampling and high-resolution rasterization to 1080p widescreen with real-time UI cross-fade.
  - **One-Click Reversion**: Easy reset button to revert back to default official artwork at any time.

- **🎮 Multi-Controller Gamepad Profiling (Up to 8 Players)**:
  - **Interactive Controller Slot Manager**: Apple Liquid Glass `+ Add Controller` button to configure up to 8 gamepads (P1 through P8) individually for any game.
  - **Console-Grade Player LED Indicators**: Visual player capsules with distinct console-inspired indicator LEDs (Blue, Red, Green, Yellow, Purple, Cyan, Orange, Pink) and seamless individual profile assignment.
  - **Dynamic Slot Removal**: Secondary controllers can be effortlessly added or removed, instantly synchronizing with game runtime and launch mapping configurations.

- **🌐 Comprehensive 14-Language Native Localization**:
  - Full translations for all new artwork and multi-controller controls across English, Portuguese (BR/PT), Spanish, French, German, Italian, Japanese, Korean, Polish, Russian, Swedish, and Chinese (Simplified/Traditional).

- **⚡ Dynamic macOS Game Mode Synchronization (`LSSupportsGameMode`)**:
  - **Automatic Fullscreen Game Mode**: Synchronizes `LSSupportsGameMode` and `LSApplicationCategoryType = public.app-category.games` in `Contents/Info.plist` for ported `.app` game bundles.
  - **Instant LaunchServices Notification**: Automatically notifies macOS LaunchServices via bounded `lsregister -f` calls upon saving configuration or launching a game, activating Apple Game Mode (exclusive CPU/GPU scheduling, reduced controller latency, and Game Mode system banner).

- **☁️ Unified Mac & iOS Cross-Platform Save Synchronization (`save.dmsync`)**:
  - **Bi-Directional iCloud Auto-Sync**: Unifies local Mac game saves with iOS companion devices running `DmShell.app` via background `save.dmsync` iCloud Drive synchronization.
  - **Anti-Stale Stub Safety**: Intelligent candidate directory resolution guards against pulling empty or stale stub cloud saves.
  - **Custom Folder Box Art Icons**: Stamps high-resolution game cover badges directly onto each Title ID save directory in Finder and iCloud Drive.

---

### ✨ Recent Platform & Launcher Capabilities

- **📁 User-Configurable Storage & Safe macOS Application Support**: Zero `/Applications` pollution, restored canonical `~/Library/Application Support/nxnative` physical directory for Time Machine backups, and one-click directory migration.
- **🎮 Enhanced Game Scanner & Multi-Layout Switch 2 Dump Support**: Detection of standard dumps, flat root extractions (`nup extract`), standalone updates, and native `.nca` archive handling without cryptographic key prerequisites for unencrypted dumps.
- **📱 iOS & iPadOS Increased Memory Limit & Signing Reliability**: Automatic provisioning of `com.apple.developer.kernel.increased-memory-limit` via isolated `ProvisioningStub`, preventing Jetsam crashes on memory-intensive titles.
- **🗡️ The Legend of Zelda: Ocarina of Time (`0400486024DEC000`) Shader-Chain Protection**: Hot-patching and archived `dmhost-<chain>` binaries prevent black screens on previously ported `.app` bundles after upstream shader chain updates.

---

### ✨ Recent Platform & Launcher Capabilities

- **🧭 Guided Onboarding Wizard & Direct DMG Self-Updater**: First-launch dependency/key setup wizard plus one-click GitLab DMG download, mount, swap, and relaunch outside git checkouts.
- **🛡️ Rate-Limit-Safe GitLab Sync**: 30-minute background fetch cooldowns, no redundant mirror retries, and HTTP `429 Retry-After` backoff.
- **🔌 iOS AFC USB Transfer & IPA Health**: Direct Apple File Conduit USB RomFS transfer with verification caching, automated IPA repair, and overhauled iOS shell themes.
- **⚡ Upstream Engine Sync (`seedds/nxnative`)**: NativeAOT, Vulkan/Metal 4 advances, CRC-16 sampler cache, atomic memory ordering, and 155+ Switch 1 & Switch 2 game profiles.

---

### 💎 Core Architecture & Launcher Highlights

- **Apple Liquid Glass UI**: Console-grade dark translucent interface with dynamic promo artwork, unified info deck, glass controls (`NXLiquidGlassSlider`), and full gamepad navigation.
- **Zero-Hang Launcher**: 6-second launch watchdog, 2.0-second bounded subprocess timeouts, selective executable signing (no slow `--deep` scans), and inherited `ProcessInfo` environment variables.
- **Per-Game Gamepad Remap Toggle**: Strict 1:1 native controller passthrough option alongside Switch / PlayStation / Xbox auto-mapping profiles.

---

### 📖 User Instructions

#### 🆕 First-Time Setup (New Port):
1. Download `{dmg_name}`, open it, and drag `NxNative_Launcher.app` into `/Applications` (or your NativePort folder).
2. Open **NxNative Launcher** and complete the **Onboarding Wizard** to verify tools and Switch keys.
3. Open the **Port** tab, select your legally dumped game directory (`.nsp`/`.xci` for Switch 1 or unpacked/NUP folder for Switch 2), and start porting.
4. Launch directly from your **Library** with mouse, keyboard, or game controller.

#### 🔄 Upgrading from Previous Versions:
1. Launch **NxNative Launcher** and check **System → Updates** (or follow the update dialog) to install the new release automatically.
2. Alternatively, download `{dmg_name}` above and replace your existing `NxNative_Launcher.app`—all previously ported `.app` game bundles, save files, and per-game settings remain intact.

---

### ⚖️ Game Preservation Notice ("for those who come after")

This project is strictly for software preservation, interoperability (DMCA 1201(f)), and educational research. No copyrighted game copies, ROMs, keys, or proprietary firmwares are distributed."""

rel_url = f"https://gitlab.com/api/v4/projects/{project_id}/releases"
encoded_tag = urllib.parse.quote(tag_name, safe="")
payload = {
    "name": f"NxNative Launcher {tag_name}",
    "tag_name": tag_name,
    "ref": "main",
    "description": desc
}
req = urllib.request.Request(rel_url, data=json.dumps(payload).encode('utf-8'), method='POST')
req.add_header("PRIVATE-TOKEN", token)
req.add_header("Content-Type", "application/json")

try:
    with urllib.request.urlopen(req) as resp:
        print(f"✅ Created Release {tag_name} on GitLab (HTTP {resp.status})")
except urllib.error.HTTPError as e:
    if e.code == 409:
        put_req = urllib.request.Request(
            f"{rel_url}/{encoded_tag}",
            data=json.dumps({"name": f"NxNative Launcher {tag_name}", "description": desc}).encode('utf-8'),
            method='PUT'
        )
        put_req.add_header("PRIVATE-TOKEN", token)
        put_req.add_header("Content-Type", "application/json")
        with urllib.request.urlopen(put_req) as resp:
            print(f"✅ Updated existing Release {tag_name} on GitLab (HTTP {resp.status})")
    else:
        print(f"❌ Error creating release: HTTP {e.code}")

# Attach Asset Link
link_url = f"{rel_url}/{encoded_tag}/assets/links"
link_payload = {
    "name": f"{dmg_name} ({dmg_size})",
    "url": direct_url,
    "filepath": f"/binaries/{dmg_name}",
    "link_type": "package"
}
lreq = urllib.request.Request(link_url, data=json.dumps(link_payload).encode('utf-8'), method='POST')
lreq.add_header("PRIVATE-TOKEN", token)
lreq.add_header("Content-Type", "application/json")
try:
    with urllib.request.urlopen(lreq) as resp:
        print(f"✅ Registered DMG link in Release assets (HTTP {resp.status})")
except urllib.error.HTTPError as e:
    if e.code == 409:
        print(f"ℹ️ Asset link already registered in release {tag_name}")
    else:
        print(f"⚠️ Notice attaching link: HTTP {e.code}")
PYEOF
    else
        echo "⚠️ Package upload returned HTTP $HTTP_CODE (Token may need 'api' or 'write_package_registry' scope)."
        echo "   Upload payload stored in /tmp/gl_upload.json"
        exit 1
    fi
fi

echo ""
echo "=================================================="
echo "  🎉 Release Package Ready: $DMG_PATH ($DMG_SIZE)"
echo "=================================================="
echo ""
echo "GitLab Releases URL:"
echo "  https://gitlab.com/rennan-group2/nxnative_Launcher/-/releases"
echo ""
echo "Latest Release Permalink (Always points to latest):"
echo "  https://gitlab.com/rennan-group2/nxnative_Launcher/-/releases/permalink/latest"
echo ""
