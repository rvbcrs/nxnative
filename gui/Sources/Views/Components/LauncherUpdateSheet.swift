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
    
    private var v2Categories: [HighlightCategory] {
        [
            HighlightCategory(
                title: "v2.0.1 Highlights: Controls, Zelda OoT Defaults & Updates",
                icon: "sparkles",
                color: Color(red: 0.18, green: 0.82, blue: 0.44),
                points: [
                    "Per-Game Gamepad Remap Toggle: Dedicated switch in controller settings to enable/disable auto remapping, passing 1:1 native controller inputs to avoid conflicts with in-game remapping.",
                    "Zelda: OoT Remake Default Configuration: Automatic setup with 60 FPS on, Game Mode ON, Handheld 720p, AMD CAS Ultra Boost (35%), native fixed resolution OFF, and Microphone support enabled.",
                    "Smart Startup Updates: Clean application launch—startup update alert only triggers when the installed version is different from the GitLab repository.",
                    "Streamlined About Modal: Cleaned UI with direct GitLab integration and formal acknowledgements to kidwithasword and swordboi community repositories."
                ]
            ),
            HighlightCategory(
                title: "The Legend of Zelda: Ocarina of Time (Switch 2)",
                icon: "shield.fill",
                color: Color(red: 0.35, green: 0.65, blue: 1.0),
                points: [
                    "60 FPS Cutscenes: Automated bypass of NDVE neural upscaler, eliminating 20 FPS drops in intro & cutscenes.",
                    "Engine 60 FPS Frame Pacing: Native frame_step vsync matching for authentic 1.0x game speed at smooth 60 FPS.",
                    "AMD FidelityFX CAS: Contrast Adaptive Sharpening with interactive Liquid Glass slider in game settings.",
                    "Custom Resolution Overlays: Built-in 1080p, 1440p, 4K, and Ultrawide display profiles.",
                    "Pink & Black Textures Elimination: Preserves CPU texture buffers & tracks dirty regions (DM_TEX_RELEASE=1).",
                    "Foliage Mesh Shader Fix: 1024 threadgroups limit stops GPU page faults on M2 Max / M3 / M4 / M5 chips.",
                    "HMMA Shader Speedup: MSL compile time dropped from 932s down to 3.5s with byte-identical output."
                ]
            ),
            HighlightCategory(
                title: "Apple Liquid Glass UI (PS5-Style Console Deck)",
                icon: "sparkles",
                color: Color(red: 0.35, green: 0.65, blue: 1.0),
                points: [
                    "Cinematic Full-Screen Promo Art: Dynamic high-res backgrounds behind entire window with adaptive ambient lighting.",
                    "Unified Game Info Deck: Game status, action controls, and metadata placed directly above cards without modal shifts.",
                    "Bottom-Pinned Game Gallery: Console-grade carousel with proportional card scaling and hover lighting.",
                    "Categorized Library Navigation: Instant sub-tabs for Nintendo Switch 1 & 2, iOS & iPadOS, and Non-Ported ROMs.",
                    "Full Gamepad Navigation: D-Pad, Thumbsticks, and A/B buttons navigate seamlessly across all views and modals."
                ]
            ),
            HighlightCategory(
                title: "Core Engine & Metal 4 Sync (Upstream)",
                icon: "bolt.fill",
                color: Color.yellow,
                points: [
                    "Upstream Sync (seedds/nxnative): Merged latest Metal 4 engine updates, shader translation optimizations, and pool bounds.",
                    "Pipeline Archive Prewarming: Prewarms 120+ task/mesh pipelines in archive to eliminate runtime stutter.",
                    "Atomic Memory Ordering: Explicit acquire/release ordering (ldxr/stxr bit 15) for lockless multi-threading safety.",
                    "Sampler CRC-16 Cache Fix: Resolves texture sampler cache collisions for Super Mario Odyssey and others."
                ]
            ),
            HighlightCategory(
                title: "iOS & iPadOS Deployment & Cloud Cross-Save",
                icon: "ipad.and.iphone",
                color: Color(red: 0.85, green: 0.45, blue: 0.95),
                points: [
                    "Standalone 1-by-1 Game Deployment: Direct deployment and renewal to iPhone & iPad via devicectl / AltServer.",
                    "Verification Caching: Skips redundant 15GB+ RomFS transfers if already verified on target device.",
                    "Shader Library File Splitting (--shader-files): Supports installing large IPA packages reliably.",
                    "Smart iCloud Cross-Save: Best-effort non-blocking sync between Mac, iPhone, and iPad."
                ]
            ),
            HighlightCategory(
                title: "Zero-Hang Launcher & Fast Build Pipeline",
                icon: "lock.shield.fill",
                color: Color(red: 0.30, green: 0.85, blue: 0.75),
                points: [
                    "Launch Watchdog: 6-second watchdog guaranteeing UI responsiveness and zero lockup.",
                    "Bounded Subprocesses: Strict 2.0s timeouts on auxiliary commands (xattr, codesign, xcrun).",
                    "Preserved Environment: Complete system environment inheritance preventing SIGSEGV in dmhost.",
                    "Single-Click Auto-Updater: Animated liquid glass progress bar and automatic relaunch."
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
                Text(viewModel.updateInfo?.hasUpdate == true ? "Upgrade Available: v2.0.0 → v2.0.1" : "NxNative Launcher v2.0.1 (Latest Release)")
                    .font(.system(size: 12))
                    .foregroundColor(NXTheme.modalDescription)
            }
            
            Spacer()

            Button(action: {
                SoundEffectService.shared.play(.click)
                dismiss()
            }) {
                Image(systemName: "xmark")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundColor(NXTheme.textSecondary)
                    .frame(width: 28, height: 28)
                    .background(Color.white.opacity(0.08))
                    .clipShape(Circle())
            }
            .buttonStyle(PlainButtonStyle())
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
                        NXSegmentOption(id: .highlights, title: "v2.0.1 Highlights", icon: "sparkles"),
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
                    Text("NxNative Launcher 2.0.1")
                        .font(.system(size: 14, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                    
                    Text(viewModel.updateInfo?.hasUpdate == true ? "v2.0.0 → v2.0.1" : "v2.0.1")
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
                    Text("Local repository is fully synchronized with GitLab origin/main.")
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
            
            Text("Please do not close the app. NxNative Launcher will relaunch automatically.")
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
                    dismiss()
                }) {
                    Text("Close")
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
