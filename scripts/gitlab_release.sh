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
VERSION=$(/usr/libexec/PlistBuddy -c "Print :CFBundleShortVersionString" "$APP_PATH/Contents/Info.plist" 2>/dev/null || echo "2.2.5")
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
    TOKEN=$(security find-internet-password -s gitlab.com -w 2>/dev/null || true)
fi

if [ -z "$TOKEN" ]; then
    echo "❌ Error: No GitLab API token found in GITLAB_TOKEN / GL_TOKEN, git remotes, or macOS Keychain."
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

- **🎮 Console-First Controller & Keyboard Navigation Fix (Full Platform Overhaul)**:
  - Fixed a bug in **My Games** where controller D-pad and keyboard arrow inputs played navigation audio while the highlighted game card remained frozen on screen; unified grid selection now tracks `focusedUnifiedIndex`, the Add Game card, Hero Bar buttons, Top Header actions (Add Game, Search, Provisioning Pill), and the bottom zoom slider seamlessly.
  - Added spatial zone routing across **all 6 tabs** (`My Games`, `Compatibility`, `Controls`, `Personalize`, `System`, and `Logs`) with glowing Liquid Glass focus rings (`nxConsoleFocusRing`), two-level card/sub-control navigation, `ZL`/`ZR` (and `-` / `+`) zoom & sub-tab triggers, and `Tab` / `Shift+Tab` / `/` / `Esc` shortcuts.
  - Replaced native `.confirmationDialog` and `.alert` panels with controller-navigable **Apple Liquid Glass** confirmation overlays (`NXConfirmationOverlayView`), and wired full gamepad & keyboard focus support across every modal sheet (Game Settings, Port Modal, Multi-Port Batch Deploy, Launcher Updater, About, Controls Guide, Installer, and Key Setup).

- **🛠️ Critical Crash Fix — Zelda: Ocarina of Time (`0400486024DEC000`) Post-Pipeline Crash Resolved**:
  - Fixed a Metal 4 argument-table out-of-bounds heap write in `oot_enhancements.inc` (`fg_blend_scratch`) where Frame Generation (`DM_FRAMEGEN=1`) bound a second blend texture (`t1` at index `1`) onto `g_present_args` (`maxTextureBindCount = 1`).
  - Under normal xzone malloc this memory corruption surfaced right when Frame Generation engaged (~1.5s after pipeline preparation) as `SIGSEGV` inside `MTLCompilerFSCache` (`fscache_find_and_retain`) or `_xzm_xzone_malloc_freelist_outlined` `SIGTRAP`.
  - Assigned Frame Generation its own dedicated `g_fg_args` (`MTL4ArgumentTable` with `maxTextureBindCount = 2`) in `oot_enhancements.inc`, raised `g_present_args` `maxTextureBindCount` to `2` in `nvn_mtl.m`, updated `scripts/apply_oot_patches.py`, and rebuilt/re-signed all bundled `0400486024DEC000` `dmhost*` binaries so existing ported `.app` bundles receive the fix automatically on next launch via `hotPatchOoTEngineIfNeeded` (no re-porting needed).

- **🎮 Zelda: Ocarina of Time (`0400486024DEC000`) Smooth 60 FPS Presets (`720p/60fps` & `1080p/60fps`)**:
  - Updated the built-in **`720p/60fps (Smooth 60)`** (Handheld) and **`1080p/60fps (Smooth 60)`** (Docked) presets in `GamePresetService` to use 30 FPS game simulation (`DM_FPS_TARGET=30`) paired with Frame Generation (`DM_FRAMEGEN=1`, `DM_FRAMEGEN_MAXK=2`), MetalFX Spatial Upscaling (`DM_UPSCALER=metalfx`, `DM_SHARPEN=1.00`), fixed resolution scaling (`DM_FIXED_RESOLUTION=1`, `DM_FIXED_SCALE=1.00`, `DM_GFX_SCALE=2`), and GPU texture cache retention (`16GB RAM Mode` / `DM_TEX_RELEASE=0`).

- **📲 Full iOS Runtime Configuration & Mac Out-of-the-Box Portability**:
  - Full iOS preset, FrameGen, upscaler, and `DM_LANG` controls with live USB `Sync Settings` (`afcclient` / `xcrun devicectl`) for `.ipa` and `NxN Launcher` containers without re-porting, plus dynamic `Bundle.main` / `SystemDetector` resolution across compatibility, diagnostics, and OoT hot-patching.

---

### 📦 Previous Release Highlights (Last 3 Releases)

- **v2.2.4 — OoT Smooth 60 Presets, iOS Live Settings Sync & Out-of-the-Box Portability**:
  - Added smooth-60 OoT presets (`720p/60fps` & `1080p/60fps`), live iOS `env.txt` syncing from macOS Launcher, and dynamic path resolution for external `.dmg` users.

- **v2.2.3 — Hades Vulkan Framework Validation Fix, Smart DMG Updater & OoT 16GB RAM Fix**:
  - Fixed `expectedFrameworkModules` validation for Hades & Vulkan titles, added automatic local Git sync and prebuilt DMG fallback (`exit code 127` fix), added `DM_LANG` picker, and preserved CPU texture backing in `oot16GBRamMode`.

- **v2.2.2 — Restored `--shell-framework`, DMG Updater & OoT Shader Split Fix**:
  - Restored `--shell-framework` in `scripts/build_ipa_from_nsp.py`, added direct DMG downloads for non-Git installations, and fixed OoT 167-row `Layout2Shader` shader split tables.

---

### 📖 User Instructions

#### 🆕 First-Time Setup (New Port):
1. Download `{dmg_name}`, open it, and drag `NxNative_Launcher.app` into `/Applications` (or your NativePort folder).
2. Open **NxNative Launcher** and complete the **Onboarding Wizard** to verify tools and Switch keys.
3. Open the **Port** tab, select your legally dumped game directory (`.nsp`/`.xci` for Switch 1 or unpacked/NUP folder for Switch 2), choose macOS `.app` or iOS `.ipa` / `NxN Launcher`, and start porting.
4. Launch directly from your **Library** with mouse, keyboard, or game controller.

#### 🔄 Existing Setup (Previously Ported `.app` / `.ipa` — No Re-Port Needed):
1. Replace your old `NxNative_Launcher.app` with `{dmg_name}` (or update via **System → Updates**) — all previously ported games, saves, and custom configurations remain intact.
2. Open **Settings** on your existing Mac `.app` (e.g. **The Legend of Zelda: Ocarina of Time**) to select **`720p/60fps (Smooth 60)`** or **`1080p/60fps (Smooth 60)`**; updated OoT runtime optimizations apply on launch automatically.
3. To update an already-installed iPhone/iPad port (`.ipa` or `NxN Launcher`) without re-porting, switch the settings panel to **iOS**, pick your preset or tweaks, and click **Sync Settings** over USB or Wi-Fi.

---

### ⚖️ Game Preservation Notice ("for those who come after")

This project is strictly for software preservation, interoperability (DMCA 1201(f)), and educational research. No copyrighted game copies, ROMs, keys, or proprietary firmwares are distributed."""

rel_url = f"https://gitlab.com/api/v4/projects/{project_id}/releases"
encoded_tag = urllib.parse.quote(tag_name, safe="")

# Check if release exists
check_req = urllib.request.Request(f"{rel_url}/{encoded_tag}")
check_req.add_header("PRIVATE-TOKEN", token)
release_exists = False
try:
    with urllib.request.urlopen(check_req) as resp:
        if resp.status == 200:
            release_exists = True
except Exception:
    release_exists = False

if release_exists:
    put_req = urllib.request.Request(
        f"{rel_url}/{encoded_tag}",
        data=json.dumps({"name": f"NxNative Launcher {tag_name}", "description": desc}).encode('utf-8'),
        method='PUT'
    )
    put_req.add_header("PRIVATE-TOKEN", token)
    put_req.add_header("Content-Type", "application/json")
    try:
        with urllib.request.urlopen(put_req) as resp:
            print(f"✅ Updated existing Release {tag_name} on GitLab (HTTP {resp.status})")
    except urllib.error.HTTPError as put_e:
        print(f"❌ Error updating release: HTTP {put_e.code} - {put_e.read().decode('utf-8', errors='replace')}")
else:
    payload = {
        "name": f"NxNative Launcher {tag_name}",
        "tag_name": tag_name,
        "ref": "main",
        "description": desc
    }
    post_req = urllib.request.Request(rel_url, data=json.dumps(payload).encode('utf-8'), method='POST')
    post_req.add_header("PRIVATE-TOKEN", token)
    post_req.add_header("Content-Type", "application/json")
    try:
        with urllib.request.urlopen(post_req) as resp:
            print(f"✅ Created Release {tag_name} on GitLab (HTTP {resp.status})")
    except urllib.error.HTTPError as e:
        print(f"❌ Error creating release: HTTP {e.code} - {e.read().decode('utf-8', errors='replace')}")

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
    err_body = e.read().decode('utf-8', errors='replace')
    if e.code in (400, 409) or "already exists" in err_body:
        print(f"ℹ️ Asset link already registered in release {tag_name}")
    else:
        print(f"⚠️ Notice attaching link: HTTP {e.code} - {err_body}")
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
