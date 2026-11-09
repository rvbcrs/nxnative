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

        echo "==> Creating / Updating Release $TAG_NAME on GitLab..."
        RELEASE_API="$GITLAB_URL/api/v4/projects/$GITLAB_PROJECT/releases"
        
        RELEASE_PAYLOAD=$(cat <<EOF
{
  "name": "NxNative Launcher $TAG_NAME",
  "tag_name": "$TAG_NAME",
  "ref": "main",
  "description": "### 🚀 NxNative Launcher $TAG_NAME - Major Release\\n\\nOfficial native Apple Silicon build for **macOS 26.6+ (macOS Tahoe)** with **Apple Metal 4** & **Xcode 27.2+** (and **iOS 26.0+ / iPadOS 26.0+** for iPhone/iPad builds).\\n\\n- **Package**: \`$DMG_NAME\` ($DMG_SIZE)\\n- **Direct Download**: [$DMG_NAME]($DIRECT_DOWNLOAD_URL)\\n- **System Requirements**: Apple Silicon Mac (\`M1\`–\`M4+\`) running **macOS 26.6+ (Tahoe)** and **Xcode 27.2+** with **Metal 4** (\`MetalToolchain\`).\\n\\n---\\n\\n### 🌟 Highlights & New Features in $TAG_NAME\\n\\n- **🎮 Per-Game Gamepad Remapping Toggle**:\\n  - Added a persistent Liquid Glass switch in Controller Settings to disable automatic gamepad profile remapping.\\n  - When disabled, passes direct 1:1 native controller inputs without translation, completely eliminating input conflicts for titles with built-in custom button remapping.\\n\\n- **🗡️ The Legend of Zelda: Ocarina of Time Remake - Optimized Out-of-the-Box Defaults**:\\n  - When ported or found in the games library, OoT Remake (\`0400486024DEC000\`) starts immediately with ideal performance defaults:\\n    - **60 FPS Mode**: Enabled (authentic speed via \`frame_step\` vsync governor).\\n    - **Game Mode (macOS Fullscreen)**: Enabled for focused GPU scheduling.\\n    - **Handheld Portable 720p**: Configured by default for optimal performance and native battery efficiency.\\n    - **Upscaling Ultra Boost (AMD FidelityFX CAS 35%)**: Active for sharp, crisp visuals without temporal ghosting.\\n    - **Fixed Native Resolution**: Disabled to allow dynamic rendering flexibility.\\n    - **Microphone Support**: Enabled for native Ocarina song detection.\\n\\n- **🔔 Smart Startup Update Notifications**:\\n  - Application launch is now clean and silent by default.\\n  - The startup update modal is **strictly shown only when the installed version is different from the official GitLab repository** or when remote updates exist, removing intrusive popups.\\n\\n- **ℹ️ Streamlined About Modal & Open-Source Acknowledgements**:\\n  - Cleaned developer section with direct GitLab access.\\n  - Formal community acknowledgements added for **kidwithasword** (\`cheemu21/kid-with-sword-remake\`) and **swordboi** (\`Fasen24-AI/swordboiMacNative\`).\\n\\n---\\n\\n### 💎 Cumulative v2.0.0 Enhancements Included\\n\\n- **Zelda OoT 60 FPS Cutscenes**: Bypasses heavy NDVE neural upscaler, eliminating 20 FPS drops in menu intros and story cutscenes.\\n- **MetalFX Spatial Upscaling & Overlays**: Integrated 1080p, 1440p, 4K, and Ultrawide display scaling profiles.\\n- **Texture Corruption Elimination**: Preserves CPU texture buffers (\`DM_TEX_RELEASE=1\`), eliminating pink and black texture corruption.\\n- **Apple Liquid Glass UI**: PS5-style cinematic full-screen promo art, unified game info deck, glass sliders (\`NXLiquidGlassSlider\`), and full gamepad navigation.\\n- **Core Engine & Metal 4 Sync**: Upstream \`seedds/nxnative\` parity, 120+ task/mesh pipeline prewarming, and atomic memory ordering.\\n- **Zero-Hang Launcher**: 6-second watchdog ensuring UI never locks up during launch or subprocess calls.\\n\\n---\\n\\n### 📖 User Instructions\\n\\n#### 🆕 First-Time Setup (New Port):\\n1. Download \`$DMG_NAME\` and drag \`NxNative Launcher\` into your \`/Applications\` folder.\\n2. Open **NxNative Launcher** and go to the **Port Game** tab.\\n3. Select the folder containing your game files (NSP for Switch 1, or \`.nup\` / unpacked directory for Switch 2).\\n4. Start the conversion. The launcher automatically applies all patches, compiles the \`dmhost\` engine, and sets up optimized defaults.\\n\\n#### 🔄 Upgrading from Previous Versions (v1.9.9 / v2.0.0):\\n1. Launch NxNative Launcher. If an update is detected from the GitLab repository, the update modal will notify you.\\n2. Click **Install Update & Relaunch** to compile and install the new version automatically.\\n3. Alternatively, download \`$DMG_NAME\` directly and replace \`NxNative_Launcher.app\` in \`/Applications\`.\\n4. Your library, game settings, saves, and input configurations are 100% preserved.\\n\\n---\\n\\n### ⚖️ Game Preservation Notice (\\\"for those who come after\\\")\\n\\nThis project is strictly for software preservation, interoperability (DMCA 1201(f)), and educational research. No copyrighted game copies, ROMs, keys, or proprietary firmwares are distributed.",
  "assets": {
    "links": [
      {
        "name": "$DMG_NAME ($DMG_SIZE)",
        "url": "$DIRECT_DOWNLOAD_URL",
        "filepath": "/binaries/$DMG_NAME",
        "link_type": "package"
      }
    ]
  }
}
EOF
)

        POST_RESP=$(curl -s -w "\n%{http_code}" -X POST \
            --header "PRIVATE-TOKEN: $TOKEN" \
            --header "Content-Type: application/json" \
            --data "$RELEASE_PAYLOAD" \
            "$RELEASE_API")
        POST_CODE=$(echo "$POST_RESP" | tail -n1)
        if [ "$POST_CODE" = "409" ]; then
            echo "==> Release $TAG_NAME already exists, updating description via PUT..."
            curl -s -X PUT \
                --header "PRIVATE-TOKEN: $TOKEN" \
                --header "Content-Type: application/json" \
                --data "$RELEASE_PAYLOAD" \
                "$RELEASE_API/$TAG_NAME" > /dev/null || true
        fi

        # Ensure asset link is registered in release
        echo "==> Registering DMG link in Release assets..."
        LINK_PAYLOAD=$(cat <<EOF
{
  "name": "$DMG_NAME ($DMG_SIZE)",
  "url": "$DIRECT_DOWNLOAD_URL",
  "filepath": "/binaries/$DMG_NAME",
  "link_type": "package"
}
EOF
)
        curl -s -X POST \
            --header "PRIVATE-TOKEN: $TOKEN" \
            --header "Content-Type: application/json" \
            --data "$LINK_PAYLOAD" \
            "$RELEASE_API/$TAG_NAME/assets/links" > /dev/null || true

        echo "✅ Release $TAG_NAME published/updated on GitLab!"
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
