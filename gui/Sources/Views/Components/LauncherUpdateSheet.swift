import SwiftUI
import AppKit

public struct LauncherUpdateSheet: View {
    @ObservedObject public var viewModel: AppViewModel
    @Environment(\.dismiss) private var dismiss
    
    public init(viewModel: AppViewModel) {
        self.viewModel = viewModel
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
        .frame(width: 540)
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
                Image(systemName: "arrow.triangle.2.circlepath")
                    .font(.system(size: 17, weight: .bold))
                    .foregroundColor(.white)
            }
            
            VStack(alignment: .leading, spacing: 2) {
                Text(viewModel.tr("update_modal.title"))
                    .font(.system(size: 16, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                Text(viewModel.updateInfo?.hasUpdate == true ? viewModel.tr("updates.new_version_available") : "NxNative System")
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
            }
        } else if let info = viewModel.updateInfo {
            if info.hasUpdate {
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Label(viewModel.tr("updates.new_version_available"), systemImage: "sparkles")
                            .font(.system(size: 13, weight: .bold, design: .rounded))
                            .foregroundColor(NXTheme.secondary)
                        Spacer()
                        Text("[\(info.localCommit)] → [\(info.remoteCommit)]")
                            .font(.system(size: 11, weight: .bold, design: .monospaced))
                            .foregroundColor(.white)
                    }
                    
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Fixes & New Functionalities")
                            .font(.system(size: 12, weight: .bold, design: .rounded))
                            .foregroundColor(NXTheme.textPrimary)
                        
                        ScrollView {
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
                        }
                        .frame(maxHeight: 140)
                        .padding(10)
                        .nxGlassCard(cornerRadius: 10)
                    }
                    
                    // Upstream updates (if any)
                    if info.upstreamBehindCount > 0 {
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
            } else {
                HStack(spacing: 12) {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 26))
                        .foregroundColor(Color(red: 0.13, green: 0.77, blue: 0.37))
                    
                    VStack(alignment: .leading, spacing: 3) {
                        Text(viewModel.tr("update_modal.up_to_date"))
                            .font(.system(size: 14, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                        Text(viewModel.tr("update_modal.up_to_date_desc", info.localCommit))
                            .font(.system(size: 11.5))
                            .foregroundColor(NXTheme.modalDescription)
                    }
                    Spacer()
                }
                .padding(14)
                .nxGlassCard(cornerRadius: 12)
            }
        } else {
            HStack(spacing: 10) {
                Image(systemName: "wifi.exclamationmark")
                    .font(.system(size: 20))
                    .foregroundColor(.orange)
                Text(viewModel.tr("update_modal.reach_error", viewModel.nxnativePath))
                    .font(.system(size: 11.5))
                    .foregroundColor(NXTheme.modalDescription)
                Spacer()
            }
            .padding(14)
            .nxGlassCard(cornerRadius: 12, tint: Color.orange.opacity(0.24))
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
