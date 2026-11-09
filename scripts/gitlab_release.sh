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
VERSION=$(/usr/libexec/PlistBuddy -c "Print :CFBundleShortVersionString" "$APP_PATH/Contents/Info.plist" 2>/dev/null || echo "1.9.8")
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
  "description": "### 🚀 NxNative Launcher $TAG_NAME - Major Release\\n\\nOfficial native Apple Silicon build for **macOS 26.6+ (macOS Tahoe)** with **Apple Metal 4** & **Xcode 27.2+** (and **iOS 26.0+ / iPadOS 26.0+** for iPhone/iPad builds).\\n\\n- **Package**: \`$DMG_NAME\` ($DMG_SIZE)\\n- **Direct Download**: [$DMG_NAME]($DIRECT_DOWNLOAD_URL)\\n- **System Requirements**: Apple Silicon Mac (\`M1\`–\`M4+\`) running **macOS 26.6+ (Tahoe)** and **Xcode 27.2+** with **Metal 4** (\`MetalToolchain\`).\\n\\n---\\n\\n### 🌟 Highlights & Major Features in $TAG_NAME\\n\\n- **🗡️ The Legend of Zelda: Ocarina of Time (Switch 2 · \`0400486024DEC000\`)**:\\n  - **60 FPS Video & Intro Cutscenes**: Automated bypass of the heavy NDVE neural network upscaler (\`0x3b5f524\`) in favor of the native 1080p video player, completely eliminating the severe 20 FPS performance drop in menu intros and story cutscenes.\\n  - **Engine 60 FPS Frame Pacing**: Integrated \`frame_step\` patch into the vsync frame rate controller, ensuring smooth 60 FPS gameplay at normal 1.0x game speed without fast-forward acceleration or audio desync.\\n  - **AMD FidelityFX CAS & Native MetalFX**: Custom Contrast Adaptive Sharpening with interactive Liquid Glass slider (\`NXLiquidGlassSlider\`) directly in game settings, plus MetalFX spatial upscaling.\\n  - **Custom Resolution Overlays**: Integrated 1080p, 1440p, 4K, and Ultrawide display scaling profiles (\`romfs_overlay\`) bundled directly into the app.\\n  - **Pink & Black Textures Elimination**: Preserves CPU-visible texture memory (\`DM_TEX_RELEASE=1\`) and dirty buffer tracking, completely resolving pink/magenta or black texture corruption during room transitions.\\n  - **Mesh Shader Workgroups Fix**: Metal workgroups limited to 1024 threadgroups, preventing GPU page faults and kernel panics on M2 Max, M3, M4, and M5 chips.\\n  - **HMMA Shader Compilation Speedup**: Redesigned HMMA loop analysis dropping compile time from 932s down to 3.5s with byte-identical output.\\n  - **Authentic Zelda Box Art & IMDb Assets**: High-resolution authentic promotional artwork and covers without borders or distortion.\\n\\n- **🎨 Apple Liquid Glass UI & PS5-Style Console Deck**:\\n  - **Cinematic Full-Screen Promo Art**: Dynamic high-definition background artwork behind the entire launcher with adaptive lighting and glass refractions.\\n  - **Unified Game Deck on Cards**: Live game info overlay positioned right above cards, removing disruptive subview transitions.\\n  - **Bottom-Pinned Game Gallery**: Console-grade carousel with proportional card scaling, hover accents, and clean cover art.\\n  - **Liquid Glass Controls**: Native-feel reflective glass sliders (\`NXLiquidGlassSlider\`), segmented capsules (\`NXLiquidSegmentedPicker\`), and blurred glass dialog surfaces.\\n  - **Categorized Library Navigation**: Instant sub-tabs for Nintendo Switch 1 & 2, iOS & iPadOS, and Non-Ported ROMs.\\n  - **Full Gamepad Navigation**: Full D-Pad, Thumbstick, A/B navigation and keyboard shortcuts across every view and modal.\\n\\n- **⚡ Core Engine & Metal 4 Sync (Upstream \`seedds/nxnative\`)**:\\n  - **Upstream Sync**: Merged latest Metal 4 engine updates, shader translation optimizations, and memory pool validations.\\n  - **Task & Mesh Pipeline Prewarming**: Pipeline archives prewarm 120+ task/mesh shaders, eliminating initial stutter in Kokiri Forest and complex scenes.\\n  - **Atomic Exclusive Memory Ordering**: Explicit acquire/release ordering (\`ldxr/stxr\` bit 15) resolving race conditions on modern Apple Silicon CPUs.\\n  - **Sampler CRC-16 Cache Fix**: Fixed sampler cache collisions for Super Mario Odyssey and others.\\n\\n- **📱 iOS & iPadOS Deployment & Cloud Cross-Save**:\\n  - **Standalone 1-by-1 Game Deployment**: Direct installation and provisioning renewal to iPhone and iPad via \`devicectl\` / AltServer.\\n  - **Verification Caching**: Skips redundant RomFS file transfers if files are already verified on target device.\\n  - **Shader Library Splitting (\`--shader-files\`)**: Prevents installation failures on huge title packages.\\n  - **iCloud Cross-Save**: Best-effort 2.0s background sync between Mac, iPhone, and iPad.\\n\\n- **🛡️ Zero-Hang Launcher & Subprocess Reliability**:\\n  - **Zero-Hang Launch Watchdog**: 6-second active watchdog guaranteeing the launch button and UI never freeze.\\n  - **Bounded Subprocess Execution**: Strict 2.0s timeouts on auxiliary commands (\`xattr\`, \`codesign\`, \`xcrun\`).\\n  - **Preserved Environment**: Full parent environment inheritance preventing SIGSEGV in \`dmhost\`.\\n  - **Seamless 1-Click Updates**: Collapsed progress bar with animated liquid glass indicator and What\\'s New highlights.\\n\\n---\\n\\n### 📖 User Instructions\\n\\n#### 🆕 First-Time Setup (New Port):\\n1. Download \`$DMG_NAME\` and drag the application into your \`/Applications\` folder.\\n2. Open **NxNative Launcher** and go to the **Port Game** tab.\\n3. Select the folder containing your game files (NSP for Switch 1, or \`.nup\` / unpacked directory for Switch 2).\\n4. Start the conversion. The launcher automatically applies all patches, compiles the \`dmhost\` engine, and bundles overlays without manual terminal intervention.\\n\\n#### 🔄 Upgrading from v1.9.9 to v2.0.0:\\n1. Simply launch NxNative Launcher. The update modal will automatically notify you of version 2.0.0 with all release highlights.\\n2. Click **Install Update & Relaunch** to automatically compile and install the new version.\\n3. Alternatively, download \`$DMG_NAME\` directly and replace your existing \`NxNative_Launcher.app\` in \`/Applications\`.\\n4. Your library, settings, game ports, and save data remain 100% intact.\\n\\n---\\n\\n### ⚖️ Game Preservation Notice (\\\"for those who come after\\\")\\n\\nThis project is strictly for software preservation, interoperability (DMCA 1201(f)), and educational research. No copyrighted game copies, ROMs, keys, or proprietary firmwares are distributed.",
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
