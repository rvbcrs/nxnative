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
VERSION=$(/usr/libexec/PlistBuddy -c "Print :CFBundleShortVersionString" "$APP_PATH/Contents/Info.plist" 2>/dev/null || echo "2.0.1")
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
    REMOTE_URL=$(git -C "$REPO_ROOT" remote get-url gitlab 2>/dev/null || true)
    TOKEN=$(echo "$REMOTE_URL" | sed -nE 's/.*(glpat-[^@]+)@.*/\1/p')
fi

if [ -n "$TOKEN" ]; then
    # Clean up older releases so ONLY the latest version is kept on GitLab
    echo "==> Cleaning up older releases on GitLab (keeping only $TAG_NAME)..."
    OLD_RELEASES=$(curl -s --header "PRIVATE-TOKEN: $TOKEN" "$GITLAB_URL/api/v4/projects/$GITLAB_PROJECT/releases" | python3 -c '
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
        curl -s -X DELETE --header "PRIVATE-TOKEN: $TOKEN" "$GITLAB_URL/api/v4/projects/$GITLAB_PROJECT/releases/$old_tag" > /dev/null || true
    done

    # Also clean up older generic packages from GitLab Package Registry
    OLD_PKG_IDS=$(curl -s --header "PRIVATE-TOKEN: $TOKEN" "$GITLAB_URL/api/v4/projects/$GITLAB_PROJECT/packages" | python3 -c '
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
import os, urllib.request, json

token = os.environ.get("TOKEN", "")
project_id = os.environ.get("GITLAB_PROJECT", "88419597")
tag_name = os.environ.get("TAG_NAME", "")
dmg_name = os.environ.get("DMG_NAME", "")
dmg_size = os.environ.get("DMG_SIZE", "")
direct_url = os.environ.get("DIRECT_DOWNLOAD_URL", "")

desc = f"""### 🚀 NxNative Launcher {tag_name} - Official Release

Official native Apple Silicon build for **macOS 26.6+ (macOS Tahoe)** with **Apple Metal 4** & **Xcode 27.2+** (and **iOS 26.0+ / iPadOS 26.0+** for iPhone/iPad builds).

- **Package**: `{dmg_name}` ({dmg_size})
- **Direct Download**: [{dmg_name}]({direct_url})
- **Release Mirror**: [Release Asset Link](https://gitlab.com/rennan-group2/nxnative_Launcher/-/releases/{tag_name}/downloads/binaries/{dmg_name})
- **System Requirements**: Apple Silicon Mac (`M1`–`M4+`) running **macOS 26.6+ (Tahoe)** and **Xcode 27.2+** with **Metal 4** (`MetalToolchain`).

---

### 🌟 Highlights & New Features in {tag_name}

- **🎮 Per-Game Gamepad Remapping Toggle**:
  - Added a persistent Liquid Glass switch in Controller Settings to disable automatic gamepad profile remapping.
  - When disabled, passes direct 1:1 native controller inputs without translation, completely eliminating input conflicts for titles with built-in custom button remapping.

- **🗡️ The Legend of Zelda: Ocarina of Time Remake - Optimized Out-of-the-Box Defaults**:
  - When ported or found in the games library, OoT Remake (`0400486024DEC000`) starts immediately with ideal performance defaults:
    - **60 FPS Mode**: Enabled (authentic speed via `frame_step` vsync governor).
    - **Game Mode (macOS Fullscreen)**: Enabled for focused GPU scheduling.
    - **Handheld Portable 720p**: Configured by default for optimal performance and native battery efficiency.
    - **Upscaling Ultra Boost (AMD FidelityFX CAS 35%)**: Active for sharp, crisp visuals without temporal ghosting.
    - **Fixed Native Resolution**: Disabled to allow dynamic rendering flexibility.
    - **Microphone Support**: Enabled for native Ocarina song detection.

- **🔔 Smart Startup Update Notifications**:
  - Application launch is now clean and silent by default.
  - The startup update modal is **strictly shown only when the installed version is different from the official GitLab repository** or when remote updates exist, removing intrusive popups.

- **ℹ️ Streamlined About Modal & Open-Source Acknowledgements**:
  - Cleaned developer section with direct GitLab access.
  - Formal community acknowledgements added for **kidwithasword** (`cheemu21/kid-with-sword-remake`) and **swordboi** (`Fasen24-AI/swordboiMacNative`).

---

### 💎 Cumulative v2.0.0 Enhancements Included

- **Zelda OoT 60 FPS Cutscenes**: Bypasses heavy NDVE neural upscaler, eliminating 20 FPS drops in menu intros and story cutscenes.
- **MetalFX Spatial Upscaling & Overlays**: Integrated 1080p, 1440p, 4K, and Ultrawide display scaling profiles.
- **Texture Corruption Elimination**: Preserves CPU texture buffers (`DM_TEX_RELEASE=1`), eliminating pink and black texture corruption.
- **Apple Liquid Glass UI**: PS5-style cinematic full-screen promo art, unified game info deck, glass sliders (`NXLiquidGlassSlider`), and full gamepad navigation.
- **Core Engine & Metal 4 Sync**: Upstream `seedds/nxnative` parity, 120+ task/mesh pipeline prewarming, and atomic memory ordering.
- **Zero-Hang Launcher**: 6-second watchdog ensuring UI never locks up during launch or subprocess calls.

---

### 📖 User Instructions

#### 🆕 First-Time Setup (New Port):
1. Download `{dmg_name}` and drag `NxNative Launcher` into your `/Applications` folder.
2. Open **NxNative Launcher** and go to the **Port Game** tab.
3. Select the folder containing your game files (NSP for Switch 1, or `.nup` / unpacked directory for Switch 2).
4. Start the conversion. The launcher automatically applies all patches, compiles the `dmhost` engine, and sets up optimized defaults.

#### 🔄 Upgrading from Previous Versions:
1. Launch NxNative Launcher. If an update is detected from the GitLab repository, the update modal will notify you.
2. Click **Install Update & Relaunch** to compile and install the new version automatically.
3. Alternatively, download `{dmg_name}` directly and replace `NxNative_Launcher.app` in `/Applications`.
4. Your library, game settings, saves, and input configurations are 100% preserved.

---

### ⚖️ Game Preservation Notice ("for those who come after")

This project is strictly for software preservation, interoperability (DMCA 1201(f)), and educational research. No copyrighted game copies, ROMs, keys, or proprietary firmwares are distributed."""

rel_url = f"https://gitlab.com/api/v4/projects/{project_id}/releases"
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
        put_req = urllib.request.Request(f"{rel_url}/{tag_name}", data=json.dumps({"description": desc}).encode('utf-8'), method='PUT')
        put_req.add_header("PRIVATE-TOKEN", token)
        put_req.add_header("Content-Type", "application/json")
        with urllib.request.urlopen(put_req) as resp:
            print(f"✅ Updated existing Release {tag_name} on GitLab (HTTP {resp.status})")
    else:
        print(f"❌ Error creating release: HTTP {e.code}")

# Attach Asset Link
link_url = f"{rel_url}/{tag_name}/assets/links"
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
