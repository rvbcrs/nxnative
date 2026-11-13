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
VERSION=$(/usr/libexec/PlistBuddy -c "Print :CFBundleShortVersionString" "$APP_PATH/Contents/Info.plist" 2>/dev/null || echo "2.1.9")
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

- **🎛️ Game Presets System with Encrypted `.nxn` Sharing & Apple Liquid Glass UI**:
  - **Encrypted `.nxn` Preset Container**: Authenticated AES-256-GCM encryption with `HKDF<SHA256>` key derivation and binary header (`NXN_PRESET\x01\x00`), enabling tamper-evident, cross-user preset sharing.
  - **Built-in Recommended Profiles for Zelda: Ocarina of Time**:
    - `720p/60fps (16gb Macs)`: Handheld 720p, 60 FPS, Ultra Boost (AMD CAS 35%), 16GB RAM mode, 1.00 render scale.
    - `1080p/60fps (16gb Macs)`: Docked 1080p, 60 FPS, 0.80 render scale, Potato RomFS overlay, 16GB RAM mode.
    - `Default Recommended`: Factory enhanced profile.
  - **Built-in Recommended Profiles for All Mac Switch Games**:
    - `Default Recommended (60 FPS)`, `High Performance (720p / 60 FPS)`, `Battery Saver (30 FPS)`, and `Smooth ProMotion (Framegen 120 FPS)`.
  - **Liquid Glass Preset Bar**: Smooth dropdown picker, inline custom profile saving, export/import dialogs, and deletion for custom profiles.
  - **Export Sanitization**: Eliminates duplicate `.nxn` extension issues when exporting files via macOS `NSSavePanel`.

---

### 📦 Previous Release Highlights (Last 3 Releases)

- **v2.1.8 — Universal Framegen Across All Mac Switch Titles**:
  - Unlocked **Framegen** toggle for all `.macApp` Switch games with adaptive 30 → 60 FPS and 60 → 120 FPS frame doubling and non-technical UI.

- **v2.1.7 — Zelda: Ocarina of Time Shader Split Hotfix & 160-Game Audit**:
  - Restored `/Layout2Shader/=layout`, `/Layout/=layout`, and `/Movie/=movie` to `shader_groups` in `dm/games/0400486024DEC000/game.tsv`, resolving the 167-row shader table mismatch and verifying 0 mismatches across all 160 game profiles.
  - Added `shader_groups` verification to `apply_oot_patches.py`, `PatchService.swift`, and `test_oot_render_scale.py`, plus smart package grouping hints in `build_ipa_from_nsp.py`.

- **v2.1.6 — Transaction-Safe Upstream Updater & Diablo III / II Support**:
  - Added isolated shadow staging sandbox (`_staging_upstream_sync_$$`) with Unpatch -> Merge -> Repatch architecture, P0/P1 soft degradation, and semantic regex patching in `apply_oot_patches.py`.
  - Added **Diablo III: Eternal Collection** (`d3cpk.py` Blizzard `.cpk` shader reader) and **Diablo II: Resurrected** (`casc.py` CASC reader), expanding the verified catalog to 163 titles and merging 124+ upstream Metal 4 / M1-M2 compute commits.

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
