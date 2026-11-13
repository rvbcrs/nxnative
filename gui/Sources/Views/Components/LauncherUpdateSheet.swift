import SwiftUI
import AppKit

private enum UpdateSheetTab: Hashable {
    case highlights
    case commits
}

private struct HighlightCategory: Identifiable {
    var id: String { title }
    let title: String
    let icon: String
    let color: Color
    let points: [String]
}

public struct LauncherUpdateSheet: View {
    @ObservedObject public var viewModel: AppViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var selectedTab: UpdateSheetTab = .highlights
    
    public init(viewModel: AppViewModel) {
        self.viewModel = viewModel
    }
    
    private var currentVersion: String {
        Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "2.1.7"
    }
    
    private var targetVersion: String {
        if let remote = viewModel.updateInfo?.remoteCommit, !remote.isEmpty {
            let clean = remote.trimmingCharacters(in: CharacterSet(charactersIn: "vV"))
            if !clean.isEmpty && clean.count < 10 { return clean }
        }
        return currentVersion
    }
    
    private var v2Categories: [HighlightCategory] {
        [
            HighlightCategory(
                title: "v2.1.7 Highlights: Zelda: Ocarina of Time Shader Split Hotfix & 160-Game Audit",
                icon: "sparkles.tv",
                color: Color(red: 0.22, green: 0.65, blue: 0.98),
                points: [
                    "Zelda OoT Build Fix (0400486024DEC000): Fixed the shader table mismatch error (167 rows only in profile) by restoring /Layout2Shader/=layout, /Layout/=layout, and /Movie/=movie in shader_groups.",
                    "Upstream Sync Armor: Integrated shader_groups preservation into scripts/apply_oot_patches.py and PatchService to guarantee future upstream updates never alter profile shader rules.",
                    "100% Verified Shader Audit: Audited all 160 games with checked-in shader maps in the repository, confirming zero table mismatches across the entire catalog.",
                    "Intelligent Diagnostics: Added smart package-group mismatch hints in build_ipa_from_nsp.py to immediately pinpoint any future RomFS shader categorization errors."
                ]
            ),
            HighlightCategory(
                title: "v2.1.6 Highlights: Resilient Upstream Sync, Diablo III & 163 Verified Titles",
                icon: "shield.lefthalf.filled.badge.checkmark",
                color: Color(red: 0.13, green: 0.77, blue: 0.37),
                points: [
                    "Zero-Breakage Engine Updater: Upstream synchronization from seedds/nxnative runs in an isolated staging sandbox with soft patch degradation, ensuring new game updates never fail with exit code 1 or roll back.",
                    "Diablo III: Eternal Collection (01001B300B9BE000): Dedicated Blizzard console package reader (d3cpk.py) extracts all 1,324 shaders in ~25s for 60 FPS gameplay with 6-channel AudioOut (Update 2.7.7.92380 v1441792).",
                    "Diablo II: Resurrected (0100726014352000): Integrated Blizzard CASC archive extractor (casc.py) for complete Maxwell shader split.",
                    "163 Verified Playable Titles: Synchronized with the latest upstream compatibility catalog, including compute kernel threadgroup optimizations for Apple Silicon M1/M2 and Metal 4 lossless texture compression."
                ]
            ),
            HighlightCategory(
                title: "v2.1.5 Highlights: Custom Background Artwork & 8-Player Gamepad Profiling",
                icon: "photo.artframe",
                color: Color(red: 0.95, green: 0.45, blue: 0.75),
                points: [
                    "Custom 16:9 Background Wallpaper: Select custom widescreen backgrounds (PNG, JPG, JPEG, WebP, SVG) in the game settings modal right next to the cover art, resolving black background issues on games lacking official hero banners.",
                    "Multi-Controller Profiling (Up to 8 Players): Gamepad Profile & Remapping card now features an interactive '+ Add Controller' button with dedicated console-grade LED player capsules (P1–P8) and individual profile customization.",
                    "Universal Image Rasterization: Automatic high-res 1080p rasterization and downsampling ensures crisp performance and instant cross-fade in the console hero background.",
                    "Full 14-Language Localization: Complete native translations across English, Portuguese, Spanish, French, German, Italian, Japanese, Korean, Polish, Russian, Swedish, and Chinese."
                ]
            ),
            HighlightCategory(
                title: "v2.1.4 Highlights: Game Mode Sync, Cross-Platform Save Sync & Folder Badging",
                icon: "gamecontroller.fill",
                color: Color(red: 0.18, green: 0.82, blue: 0.44),
                points: [
                    "Dynamic macOS Game Mode Synchronization: Automatically synchronizes LSSupportsGameMode and game categorization in Info.plist with LaunchServices notification, allowing macOS Game Mode to reliably engage on full-screen play.",
                    "Unified Mac & iOS Cross-Save Sync: Seamless background iCloud synchronization between Mac save folders and iOS companion devices via save.dmsync with anti-stale stub safety.",
                    "Save Directory Icon Badging: High-resolution game cover badges automatically stamped onto Title ID save folders in both Finder and iCloud Drive.",
                    "Storage Path Loop Prevention: Strict path resolution guards to eliminate recursive directory copy loops when modifying Application Support and Build Staging directories."
                ]
            ),
            HighlightCategory(
                title: "v2.1.3 Highlights: User-Configurable Storage, Save Backups & Switch 2 Dumps",
                icon: "sparkles",
                color: Color(red: 0.35, green: 0.65, blue: 1.0),
                points: [
                    "User-Configurable Storage & Save Backup Readiness: Restored canonical ~/Library/Application Support/nxnative as a real directory for seamless Time Machine backups, safely migrated legacy symlinks, and added full settings controls for Game Saves and Build Staging.",
                    "Zero /Applications Pollution: Launcher never writes NxNative_Data or Staging folders inside /Applications or /System/Applications, isolating runtime and workspace files safely to ~/NativePort.",
                    "Multi-Layout Switch 2 Dump Support: GameScanner now detects standard dumps, flat root extractions (from nup extract), and standalone updates, skipping prod.keys requirements for all unencrypted dumps.",
                    "Native .nca Archive Support: Full recognition and handling of .nca files across unified file pickers and drag-and-drop operations."
                ]
            ),
            HighlightCategory(
                title: "v2.1.2 Highlights: Persistent Core Repo Path, iOS Memory Limit & OoT Safety",
                icon: "shield.fill",
                color: Color(red: 0.35, green: 0.65, blue: 1.0),
                points: [
                    "Persistent Core Repository Path: User-selected nxnative repository directories are now saved across restarts and shared across all build/deploy tools, with a reset button and read-only /Applications fallback to ~/NativePort.",
                    "iOS Increased Memory Limit Provisioning: Automatically provisions and embeds com.apple.developer.kernel.increased-memory-limit via an isolated ProvisioningStub Xcode project for both standalone IPAs and the NxN Launcher Hub.",
                    "Hardened iOS Code Signing: Strips stale AppleDouble/xattr/_CodeSignature metadata, enforces strict team/bundle/entitlement profile matching, and runs bounded signing tools with timeouts and error reporting.",
                    "Shader-Chain-Safe OoT Hot-Patching: Matches ported Zelda: Ocarina of Time bundles against their exact DMSH_CHAIN (archiving prior dmhost-<chain> binaries) to prevent black screens after upstream updates."
                ]
            ),
            HighlightCategory(
                title: "v2.1.0 Foundation: Onboarding, DMG Updater & Rate-Limit Protection",
                icon: "arrow.down.circle.fill",
                color: Color(red: 0.35, green: 0.65, blue: 1.0),
                points: [
                    "Guided Onboarding Wizard: First-launch setup flow checking Xcode Command Line Tools, Homebrew, .NET, Python, Switch encryption keys, and local artwork.",
                    "Direct DMG Self-Updater: One-click GitLab release DMG download, mount, bundle swap, and automatic relaunch even outside git checkouts.",
                    "Rate-Limit-Safe GitLab Sync: Adds 30-minute cooldowns on background fetches, eliminates redundant mirror retries, and adds 429 API backoff.",
                    "Localized Menu Bar Controls: Native macOS menu bar items synchronized with the active GUI language."
                ]
            ),
            HighlightCategory(
                title: "iOS & iPadOS: AFC USB RomFS, IPA Health & Themes",
                icon: "ipad.and.iphone",
                color: Color(red: 0.85, green: 0.45, blue: 0.95),
                points: [
                    "Apple File Conduit (AFC) USB RomFS Transfer: Direct USB transfer, cryptographic RomFS identity verification, and cached device checks.",
                    "IPA Package Health & Auto-Repair: Detects missing executables, Info.plist entries, or shader libraries before iOS deployment.",
                    "iOS Shell Visual Overhaul: Refined controller layout, interactive feedback, and selectable Liquid Glass / Console visual themes."
                ]
            ),
            HighlightCategory(
                title: "The Legend of Zelda: Ocarina of Time (Switch 2)",
                icon: "shield.fill",
                color: Color(red: 0.35, green: 0.65, blue: 1.0),
                points: [
                    "4K & Resolution Scaling Profiles: Dedicated OoT render-scale patcher (720p, 1080p, 1440p, 4K, Ultrawide) plus prebuilt dmhost binary.",
                    "Isolated Patching (0400486024DEC000): Keeps upstream runtime clean while preserving 60 FPS cutscenes, AMD CAS slider, and foliage fixes.",
                    "Pink Texture & HMMA Fixes: Preserves CPU texture buffers (DM_TEX_RELEASE=1) and cuts HMMA MSL compilation from 932s to 3.5s."
                ]
            ),
            HighlightCategory(
                title: "Upstream Core Engine & NativeAOT (seedds/nxnative)",
                icon: "bolt.fill",
                color: Color.yellow,
                points: [
                    "NativeAOT & Shader Cache Sync: Merged upstream Metal 4 / Vulkan advances, pipeline archive prewarming, and counter report fixes.",
                    "Atomic Memory & Sampler Fixes: Explicit acquire/release ordering and CRC-16 sampler cache fix for smooth compatibility across 155+ titles.",
                    "Strict Per-Game Gamepad Toggle: 1:1 native controller passthrough option without conflicting auto-remap."
                ]
            ),
            HighlightCategory(
                title: "Apple Liquid Glass UI & Zero-Hang Launcher",
                icon: "lock.shield.fill",
                color: Color(red: 0.30, green: 0.85, blue: 0.75),
                points: [
                    "PS5-Style Console Deck: Full-screen promo art, unified info deck, categorized Switch 1/2 & iOS library, and full gamepad navigation.",
                    "Launch Watchdog & Bounded Subprocesses: 6s anti-hang launch watchdog, 2.0s subprocess timeouts, and preserved host environment."
                ]
            )
        ]
    }
    
    public var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            if viewModel.isApplyingUpdate || viewModel.isSyncingUpstream {
                // MARK: - Collapsed Progress View (% & Liquid Glass Bar)
                collapsedProgressView
            } else if viewModel.updateCompletedReadyToRelaunch {
                // MARK: - Completion View
                completedView
            } else {
                // MARK: - Standard Header
                headerView
                
                Divider().opacity(0.2)
                
                // MARK: - Main Content: Fixes and New Functionalities
                mainContent
                
                if viewModel.isBuilding {
                    buildingWarningBanner
                }
                
                Divider().opacity(0.2)
                
                // MARK: - Footer Buttons
                footerButtons
            }
        }
        .padding(22)
        .nxSheetSurface()
        .frame(width: 580)
        .fixedSize(horizontal: false, vertical: true)
        .animation(.easeInOut(duration: 0.30), value: viewModel.isApplyingUpdate)
        .animation(.easeInOut(duration: 0.30), value: viewModel.updateCompletedReadyToRelaunch)
    }
    
    // MARK: - Header View
    private var headerView: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(NXTheme.primaryGradient)
                    .frame(width: 40, height: 40)
                Image(systemName: "sparkles")
                    .font(.system(size: 17, weight: .bold))
                    .foregroundColor(.white)
            }
            
            VStack(alignment: .leading, spacing: 2) {
                Text(viewModel.tr("update_modal.title"))
                    .font(.system(size: 16, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                Text(viewModel.updateInfo?.hasUpdate == true ? "Upgrade Available: v\(currentVersion) → v\(targetVersion)" : "NxNative Launcher v\(currentVersion) (Latest Release)")
                    .font(.system(size: 12))
                    .foregroundColor(NXTheme.modalDescription)
            }
            
            Spacer()

            NXModalCloseButton(size: 28) {
                viewModel.showUpdateSheet = false
                dismiss()
            }
        }
    }
    
    // MARK: - Main Content (Fixes & New Functionalities)
    @ViewBuilder
    private var mainContent: some View {
        if viewModel.isCheckingUpdate {
            HStack(spacing: 12) {
                ProgressView()
                    .controlSize(.regular)
                VStack(alignment: .leading, spacing: 3) {
                    Text(viewModel.tr("update_modal.checking"))
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(.white)
                    Text(viewModel.tr("update_modal.comparing"))
                        .font(.system(size: 11))
                        .foregroundColor(NXTheme.modalDescription)
                }
                Spacer()
            }
            .padding(16)
            .nxGlassCard(cornerRadius: 12)
        } else if let err = viewModel.updateErrorBanner {
            VStack(alignment: .leading, spacing: 10) {
                HStack(spacing: 10) {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .font(.system(size: 20))
                        .foregroundColor(.orange)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(viewModel.tr("update_modal.issue"))
                            .font(.system(size: 13, weight: .bold))
                            .foregroundColor(.white)
                        Text(err)
                            .font(.system(size: 11))
                            .foregroundColor(NXTheme.modalDescription)
                    }
                    Spacer()
                }
                .padding(12)
                .nxGlassCard(cornerRadius: 12, tint: Color.orange.opacity(0.28))
                
                // Still show highlights even on network check warning
                highlightsScrollView
            }
        } else {
            VStack(alignment: .leading, spacing: 12) {
                // Hero Version Banner
                versionBannerView
                
                // Liquid Glass Segmented Mode Picker
                NXLiquidSegmentedPicker(
                    selection: $selectedTab,
                    options: [
                        NXSegmentOption(id: .highlights, title: "v\(targetVersion) Highlights", icon: "sparkles"),
                        NXSegmentOption(id: .commits, title: "Git Commits (\(viewModel.updateInfo?.commitMessages.count ?? 0))", icon: "list.bullet")
                    ]
                )
                
                if selectedTab == .highlights {
                    highlightsScrollView
                } else {
                    commitsScrollView
                }
            }
        }
    }
    
    // MARK: - Version Banner View
    private var versionBannerView: some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 10)
                    .fill(NXTheme.primaryGradient.opacity(0.25))
                    .frame(width: 44, height: 44)
                    .overlay(
                        RoundedRectangle(cornerRadius: 10)
                            .stroke(NXTheme.primary.opacity(0.4), lineWidth: 1)
                    )
                Image(systemName: "arrow.up.circle.fill")
                    .font(.system(size: 22, weight: .bold))
                    .foregroundColor(NXTheme.primary)
            }
            
            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 6) {
                    Text("NxNative Launcher \(targetVersion)")
                        .font(.system(size: 14, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                    
                    Text(viewModel.updateInfo?.hasUpdate == true ? "v\(currentVersion) → v\(targetVersion)" : "v\(currentVersion)")
                        .font(.system(size: 11, weight: .heavy, design: .monospaced))
                        .foregroundColor(NXTheme.primary)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(NXTheme.primary.opacity(0.18))
                        .cornerRadius(4)
                }
                
                Text("Release featuring Zelda OoT Remake optimized defaults, gamepad remapping bypass toggle, streamlined About dialog, and smart startup updates.")
                    .font(.system(size: 11))
                    .foregroundColor(NXTheme.modalDescription)
                    .lineLimit(2)
            }
            Spacer()
        }
        .padding(12)
        .nxGlassCard(cornerRadius: 12, tint: NXTheme.primary.opacity(0.15))
    }
    
    // MARK: - Highlights Scroll View
    private var highlightsScrollView: some View {
        ScrollView(.vertical, showsIndicators: true) {
            VStack(alignment: .leading, spacing: 10) {
                ForEach(v2Categories) { cat in
                    VStack(alignment: .leading, spacing: 6) {
                        HStack(spacing: 6) {
                            Image(systemName: cat.icon)
                                .font(.system(size: 12, weight: .bold))
                                .foregroundColor(cat.color)
                            Text(cat.title)
                                .font(.system(size: 12, weight: .bold, design: .rounded))
                                .foregroundColor(.white)
                            Spacer()
                        }
                        
                        VStack(alignment: .leading, spacing: 4) {
                            ForEach(cat.points, id: \.self) { pt in
                                HStack(alignment: .top, spacing: 6) {
                                    Text("•")
                                        .font(.system(size: 11, weight: .bold))
                                        .foregroundColor(cat.color.opacity(0.85))
                                    Text(pt)
                                        .font(.system(size: 11, design: .rounded))
                                        .foregroundColor(Color.white.opacity(0.90))
                                        .fixedSize(horizontal: false, vertical: true)
                                }
                            }
                        }
                        .padding(.leading, 4)
                    }
                    .padding(10)
                    .nxGlassCard(cornerRadius: 10, tint: cat.color.opacity(0.08))
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.trailing, 2)
        }
        .frame(maxHeight: 250)
    }
    
    // MARK: - Commits Scroll View
    private var commitsScrollView: some View {
        VStack(alignment: .leading, spacing: 8) {
            if let info = viewModel.updateInfo, !info.commitMessages.isEmpty {
                ScrollView(.vertical, showsIndicators: true) {
                    VStack(alignment: .leading, spacing: 6) {
                        ForEach(info.commitMessages, id: \.self) { msg in
                            HStack(alignment: .top, spacing: 6) {
                                Text("•")
                                    .font(.system(size: 11, weight: .bold))
                                    .foregroundColor(NXTheme.secondary)
                                Text(msg)
                                    .font(.system(size: 11, design: .rounded))
                                    .foregroundColor(.white.opacity(0.92))
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.trailing, 2)
                }
                .frame(maxHeight: 250)
                .padding(10)
                .nxGlassCard(cornerRadius: 10)
            } else {
                HStack(spacing: 8) {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(Color(red: 0.13, green: 0.77, blue: 0.37))
                    Text(viewModel.tr("update_modal.up_to_date_desc"))
                        .font(.system(size: 11.5))
                        .foregroundColor(NXTheme.modalDescription)
                    Spacer()
                }
                .padding(14)
                .nxGlassCard(cornerRadius: 10)
                .frame(maxHeight: 250)
            }
            
            // Upstream updates (if any)
            if let info = viewModel.updateInfo, info.upstreamBehindCount > 0 {
                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Label(viewModel.tr("update_modal.upstream_section"), systemImage: "arrow.triangle.merge")
                            .font(.system(size: 11.5, weight: .bold, design: .rounded))
                            .foregroundColor(.orange)
                        Spacer()
                        Text(viewModel.tr("system.upstream_commits_available", info.upstreamBehindCount))
                            .font(.system(size: 10, weight: .semibold, design: .monospaced))
                            .foregroundColor(.white)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Color.orange.opacity(0.35))
                            .cornerRadius(4)
                    }
                    
                    ScrollView {
                        VStack(alignment: .leading, spacing: 3) {
                            ForEach(info.upstreamCommitMessages, id: \.self) { msg in
                                Text("• \(msg)")
                                    .font(.system(size: 10.5, design: .monospaced))
                                    .foregroundColor(NXTheme.modalDescription)
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .frame(maxHeight: 60)
                    .padding(8)
                    .nxGlassCard(cornerRadius: 8)
                }
                .padding(10)
                .nxGlassCard(cornerRadius: 10, tint: Color.orange.opacity(0.12))
            }
        }
    }
    
    // MARK: - Collapsed Progress View (When Update Button is Pressed)
    private var collapsedProgressView: some View {
        VStack(spacing: 18) {
            ZStack {
                Circle()
                    .fill(NXTheme.primary.opacity(0.18))
                    .frame(width: 58, height: 58)
                Image(systemName: "arrow.triangle.2.circlepath")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(NXTheme.primary)
            }
            .padding(.top, 6)
            
            VStack(spacing: 4) {
                Text(viewModel.updateStatusText.isEmpty ? (viewModel.isSyncingUpstream ? "Syncing Upstream Engine..." : "Updating NxNative Launcher...") : viewModel.updateStatusText)
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                
                Text("\(Int(viewModel.updateProgressFraction * 100))%")
                    .font(.system(size: 32, weight: .heavy, design: .rounded))
                    .foregroundColor(NXTheme.primary)
            }
            
            // Liquid Glass Progress Bar
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(Color.white.opacity(0.12))
                        .frame(height: 10)
                    
                    Capsule()
                        .fill(NXTheme.primaryGradient)
                        .frame(width: max(10, geo.size.width * CGFloat(min(1.0, max(0.05, viewModel.updateProgressFraction)))), height: 10)
                        .shadow(color: NXTheme.primary.opacity(0.55), radius: 6, x: 0, y: 1)
                        .animation(.easeInOut(duration: 0.25), value: viewModel.updateProgressFraction)
                }
            }
            .frame(height: 10)
            .padding(.horizontal, 16)
            
            Text(viewModel.tr("update_modal.do_not_close"))
                .font(.system(size: 10.5))
                .foregroundColor(NXTheme.textMuted)
                .padding(.bottom, 6)
        }
        .frame(maxWidth: .infinity)
        .padding(18)
        .nxGlassCard(cornerRadius: 16)
    }
    
    // MARK: - Completed View
    private var completedView: some View {
        VStack(spacing: 16) {
            Image(systemName: "checkmark.seal.fill")
                .font(.system(size: 36))
                .foregroundColor(Color(red: 0.13, green: 0.77, blue: 0.37))
            
            VStack(spacing: 4) {
                Text(viewModel.tr("update_modal.success"))
                    .font(.system(size: 16, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                Text(viewModel.updateSuccessBanner ?? "The new NxNative_Launcher.app bundle has been compiled and installed.")
                    .font(.system(size: 12))
                    .foregroundColor(NXTheme.modalDescription)
                    .multilineTextAlignment(.center)
            }
            
            Button(action: {
                SoundEffectService.shared.play(.click)
                viewModel.relaunchUpdatedLauncher()
            }) {
                HStack(spacing: 6) {
                    Image(systemName: "bolt.fill")
                    Text(viewModel.tr("update_modal.relaunch_now"))
                }
                .font(.system(size: 13, weight: .bold))
            }
            .buttonStyle(NXPrimaryButtonStyle())
            .controlSize(.large)
        }
        .frame(maxWidth: .infinity)
        .padding(20)
        .nxGlassCard(cornerRadius: 16, tint: Color(red: 0.13, green: 0.77, blue: 0.37).opacity(0.22))
    }
    
    // MARK: - Building Warning Banner
    private var buildingWarningBanner: some View {
        HStack(spacing: 8) {
            Image(systemName: "lock.shield.fill")
                .font(.system(size: 13))
                .foregroundColor(.yellow)
            Text(viewModel.tr("build.update_locked_during_build"))
                .font(.system(size: 11.5, weight: .medium))
                .foregroundColor(NXTheme.textPrimary)
        }
        .padding(10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.yellow.opacity(0.12))
        .cornerRadius(8)
    }
    
    // MARK: - Footer Buttons
    private var footerButtons: some View {
        NXGlassContainer(spacing: 10) {
            HStack(spacing: 10) {
                if !viewModel.isCheckingUpdate {
                    Button(action: {
                        SoundEffectService.shared.play(.click)
                        viewModel.openUpdateCheckerAndAutoInstall()
                    }) {
                        HStack(spacing: 5) {
                            Image(systemName: "arrow.clockwise")
                            Text(viewModel.tr("update_modal.recheck"))
                        }
                    }
                    .buttonStyle(NXSecondaryButtonStyle())
                }
                
                Spacer()
                
                Button(action: {
                    SoundEffectService.shared.play(.click)
                    viewModel.showUpdateSheet = false
                    dismiss()
                }) {
                    Text(viewModel.tr("common.close"))
                }
                .buttonStyle(NXSecondaryButtonStyle())
                
                if let info = viewModel.updateInfo, info.hasUpdate {
                    Button(action: {
                        SoundEffectService.shared.play(.click)
                        viewModel.applyUpdate(autoRelaunch: true)
                    }) {
                        HStack(spacing: 6) {
                            Image(systemName: viewModel.isBuilding ? "lock.fill" : "arrow.down.circle.fill")
                            Text(viewModel.isBuilding ? viewModel.tr("build.update_locked_badge") : viewModel.tr("update_modal.install_relaunch"))
                        }
                    }
                    .buttonStyle(NXPrimaryButtonStyle())
                    .disabled(viewModel.isBuilding)
                }
            }
        }
    }
}
