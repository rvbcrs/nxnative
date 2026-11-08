import SwiftUI
import AppKit

// MARK: - Dedicated Stateful Action Buttons with Hover & Selection Illumination
internal struct HeroPrimaryPlayButton: View {
    let isLaunching: Bool
    let isFocused: Bool
    let action: () -> Void
    @ObservedObject private var i18n = LocalizationService.shared
    @Environment(\.nxLiquidGlass) private var glassEnv
    @State private var isHovered: Bool = false

    private var isActive: Bool { isFocused || isHovered }

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                if isLaunching {
                    ProgressView()
                        .controlSize(.small)
                    Text(i18n.t("common.launching"))
                        .font(.system(size: 13, weight: .bold, design: .rounded))
                } else {
                    Image(systemName: "play.fill")
                        .font(.system(size: 12))
                    Text(i18n.t("common.play"))
                        .font(.system(size: 14, weight: .bold, design: .rounded))
                }
            }
            .foregroundColor(.white)
            .padding(.horizontal, 22)
            .padding(.vertical, 10)
            .contentShape(Capsule())
            .nxGlassInteractive(
                in: Capsule(),
                tint: isActive ? NXTheme.primary.opacity(glassEnv.appearance == .liquid ? 0.76 : 0.88) : nil,
                isSelected: isActive,
                isInteractive: !isLaunching,
                fallbackFill: isActive ? NXTheme.primary : NXTheme.glassSurfaceElevated.opacity(0.85),
                fallbackSelectedFill: isActive ? NXTheme.primary : NXTheme.glassSurfaceElevated.opacity(0.85)
            )
            .overlay(
                Capsule()
                    .strokeBorder(
                        isActive
                            ? AnyShapeStyle(LinearGradient(colors: [Color.white, NXTheme.primary], startPoint: .topLeading, endPoint: .bottomTrailing))
                            : AnyShapeStyle(Color.white.opacity(0.18)),
                        lineWidth: isActive ? 2.5 : 1.0
                    )
            )
            .scaleEffect(isActive ? 1.05 : 1.0)
            .animation(.spring(response: 0.25, dampingFraction: 0.72), value: isActive)
        }
        .buttonStyle(NXPressableButtonStyle())
        .disabled(isLaunching)
        .nxNoFocusRing()
        .nxGlassTransition(.identity)
        .onHover { isHovered = $0 }
    }
}

internal struct HeroIosDeviceButton: View {
    let game: PortedGame
    let isFocused: Bool
    let action: () -> Void
    @ObservedObject private var i18n = LocalizationService.shared
    @ObservedObject private var deviceService = DeviceDeploymentService.shared
    @ObservedObject private var deploymentTracker = IosDeploymentTracker.shared
    @Environment(\.nxLiquidGlass) private var glassEnv
    @State private var isHovered: Bool = false

    private var isActive: Bool { isFocused || isHovered }

    var body: some View {
        let isDeployed = deploymentTracker.isGameDeployed(game)
        let record = deploymentTracker.deploymentRecord(for: game)
        let isExpired = record?.isExpired ?? false
        let activeColor = isExpired ? Color.red : NXTheme.primary

        Button(action: action) {
            HStack(spacing: 8) {
                if deviceService.activeDeployment.isRunning {
                    ProgressView()
                        .controlSize(.small)
                    Text("\(deviceService.activeDeployment.phase.rawValue) (\(Int(deviceService.activeDeployment.progressFraction * 100))%)")
                        .font(.system(size: 13, weight: .bold, design: .rounded))
                } else {
                    Image(systemName: isDeployed ? "arrow.triangle.2.circlepath" : "arrow.up.forward.app")
                        .font(.system(size: 13))
                    Text(
                        isDeployed
                            ? (isExpired ? i18n.t("console.renew_ios_expired") : i18n.t("console.renew_ios"))
                            : i18n.t("console.send_ios")
                    )
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                }
            }
            .foregroundColor(.white)
            .padding(.horizontal, 20)
            .padding(.vertical, 10)
            .contentShape(Capsule())
            .nxGlassInteractive(
                in: Capsule(),
                tint: isActive ? activeColor.opacity(glassEnv.appearance == .liquid ? 0.76 : 0.88) : nil,
                isSelected: isActive,
                fallbackFill: isActive ? activeColor : NXTheme.glassSurfaceElevated.opacity(0.85),
                fallbackSelectedFill: isActive ? activeColor : NXTheme.glassSurfaceElevated.opacity(0.85)
            )
            .overlay(
                Capsule()
                    .strokeBorder(
                        isActive ? Color.white : Color.white.opacity(0.18),
                        lineWidth: isActive ? 2.5 : 1.0
                    )
            )
            .scaleEffect(isActive ? 1.05 : 1.0)
            .animation(.spring(response: 0.25, dampingFraction: 0.72), value: isActive)
        }
        .buttonStyle(NXPressableButtonStyle())
        .nxNoFocusRing()
        .nxGlassTransition(.identity)
        .onHover { isHovered = $0 }
    }
}

internal struct HeroPortNowButton: View {
    let isBuilding: Bool
    let progressFraction: Double
    let isFocused: Bool
    let action: () -> Void
    @ObservedObject private var i18n = LocalizationService.shared
    @Environment(\.nxLiquidGlass) private var glassEnv
    @State private var isHovered: Bool = false

    private var isActive: Bool { isFocused || isHovered }

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                if isBuilding {
                    ProgressView()
                        .controlSize(.small)
                    Text("Building (\(Int(progressFraction * 100))%)")
                        .font(.system(size: 13, weight: .bold, design: .rounded))
                } else {
                    Image(systemName: "play.circle.fill")
                        .font(.system(size: 13))
                    Text(i18n.t("library.port_now"))
                        .font(.system(size: 14, weight: .bold, design: .rounded))
                }
            }
            .foregroundColor(.white)
            .padding(.horizontal, 22)
            .padding(.vertical, 10)
            .contentShape(Capsule())
            .nxGlassInteractive(
                in: Capsule(),
                tint: isActive ? NXTheme.primary.opacity(0.88) : nil,
                isSelected: isActive,
                isInteractive: !isBuilding,
                fallbackFill: isActive ? NXTheme.primary : NXTheme.glassSurfaceElevated.opacity(0.85),
                fallbackSelectedFill: isActive ? NXTheme.primary : NXTheme.glassSurfaceElevated.opacity(0.85)
            )
            .overlay(
                Capsule()
                    .strokeBorder(
                        isActive ? Color.white : Color.white.opacity(0.18),
                        lineWidth: isActive ? 2.5 : 1.0
                    )
            )
            .scaleEffect(isActive ? 1.05 : 1.0)
            .animation(.spring(response: 0.25, dampingFraction: 0.72), value: isActive)
        }
        .buttonStyle(NXPressableButtonStyle())
        .disabled(isBuilding)
        .nxNoFocusRing()
        .nxGlassTransition(.identity)
        .onHover { isHovered = $0 }
    }
}

internal struct HeroHoverSecondaryButton: View {
    let icon: String
    let title: String
    let isFocused: Bool
    let action: () -> Void
    @State private var isHovered: Bool = false

    private var isActive: Bool { isFocused || isHovered }

    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: icon)
                Text(title)
                    .font(.system(size: 12, weight: .semibold, design: .rounded))
            }
            .foregroundColor(isActive ? .white : NXTheme.textPrimary)
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .contentShape(Capsule())
            .nxGlassInteractive(
                in: Capsule(),
                tint: isActive ? NXTheme.primary.opacity(0.76) : nil,
                isSelected: isActive,
                fallbackFill: isActive ? NXTheme.primary.opacity(0.85) : NXTheme.glassSurfaceElevated.opacity(0.85)
            )
            .overlay(
                Capsule()
                    .strokeBorder(
                        isActive ? Color.white : Color.white.opacity(0.18),
                        lineWidth: isActive ? 2 : 1
                    )
            )
            .scaleEffect(isActive ? 1.05 : 1.0)
            .animation(.spring(response: 0.25, dampingFraction: 0.72), value: isActive)
        }
        .buttonStyle(NXPressableButtonStyle())
        .nxNoFocusRing()
        .nxGlassTransition(.identity)
        .onHover { isHovered = $0 }
    }
}

internal struct HeroHoverIconButton: View {
    let icon: String
    let isFocused: Bool
    let helpText: String
    let action: () -> Void
    @State private var isHovered: Bool = false

    private var isActive: Bool { isFocused || isHovered }

    var body: some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.system(size: 13, weight: .bold))
                .foregroundColor(isActive ? .white : NXTheme.textPrimary)
                .frame(width: 36, height: 36)
                .contentShape(Circle())
                .nxGlassInteractive(
                    in: Circle(),
                    tint: isActive ? NXTheme.primary.opacity(0.76) : nil,
                    isSelected: isActive,
                    fallbackFill: isActive ? NXTheme.primary.opacity(0.85) : NXTheme.glassSurfaceElevated.opacity(0.85)
                )
                .overlay(
                    Circle()
                        .strokeBorder(
                            isActive ? Color.white : Color.white.opacity(0.18),
                            lineWidth: isActive ? 2 : 1
                        )
                )
                .scaleEffect(isActive ? 1.05 : 1.0)
                .animation(.spring(response: 0.25, dampingFraction: 0.72), value: isActive)
        }
        .buttonStyle(NXPressableButtonStyle())
        .help(helpText)
        .nxNoFocusRing()
        .nxGlassTransition(.identity)
        .onHover { isHovered = $0 }
    }
}

// MARK: - Extension on ConsoleHeroView
extension ConsoleHeroView {
    @ViewBuilder
    internal func portedActionBar(for g: PortedGame) -> some View {
        let isPlayFocused = viewModel.isFocusOnHeroBar && viewModel.heroActionFocusIndex == 0
        if g.isPlayableLocally {
            // Play Button: only colored when selected or hovered
            HeroPrimaryPlayButton(
                isLaunching: isLaunching,
                isFocused: isPlayFocused,
                action: { viewModel.launchGame(g) }
            )
            
            // Contextual Action Beside Play: "Port" (to iOS) or "Send to iOS & iPadOS"
            if let iosPort = viewModel.iosPort(for: g) {
                let isDeployed = deploymentTracker.isGameDeployed(iosPort)
                let record = deploymentTracker.deploymentRecord(for: iosPort)
                let isExpired = record?.isExpired ?? false

                heroSecondaryButton(
                    icon: isDeployed ? (isExpired ? "exclamationmark.triangle.fill" : "iphone.badge.play") : "arrow.up.forward.app",
                    title: isDeployed ? (isExpired ? viewModel.tr("console.renew_ios_expired") : viewModel.tr("console.renew_ios")) : viewModel.tr("console.send_ios"),
                    index: 1
                ) {
                    SoundEffectService.shared.play(.click)
                    viewModel.gameForSettingsSheet = iosPort
                }
            } else {
                heroSecondaryButton(
                    icon: "iphone.gen3",
                    title: viewModel.tr("common.port"),
                    index: 1
                ) {
                    SoundEffectService.shared.play(.click)
                    viewModel.openPortModal(for: g, targetPlatform: .ios)
                }
            }

            // Options Button (Gamepad Menu Icon)
            heroIconButton(
                icon: "line.3.horizontal",
                index: 2,
                helpText: viewModel.tr("console.options")
            ) {
                SoundEffectService.shared.play(.click)
                viewModel.gameForSettingsSheet = g
            }
            
            // Play Time Indicator
            HStack(spacing: 7) {
                Image(systemName: "clock.fill")
                    .font(.system(size: 15, weight: .heavy, design: .rounded))
                    .foregroundColor(NXTheme.isNeonBlack ? .white : NXTheme.primary)
                
                Text(viewModel.formattedPlayTime(for: g))
                    .font(.system(size: 20, weight: .heavy, design: .rounded))
                    .foregroundColor(NXTheme.textPrimary)
            }
            .padding(.leading, 8)
            .shadow(color: Color.black.opacity(0.85), radius: 6, x: 0, y: 2)
        } else {
            // Send to Device / Renew Button for iOS IPAs
            HeroIosDeviceButton(
                game: g,
                isFocused: isPlayFocused,
                action: {
                    SoundEffectService.shared.play(.click)
                    viewModel.gameForSettingsSheet = g
                }
            )

            // Contextual Action Beside iOS Button: "Play" (if ported to Mac) or "Port" (to Mac)
            if let macPort = viewModel.macPort(for: g) {
                heroSecondaryButton(
                    icon: "play.fill",
                    title: viewModel.tr("common.play"),
                    index: 1
                ) {
                    viewModel.launchGame(macPort)
                }
            } else {
                heroSecondaryButton(
                    icon: "laptopcomputer",
                    title: viewModel.tr("common.port"),
                    index: 1
                ) {
                    SoundEffectService.shared.play(.click)
                    viewModel.openPortModal(for: g, targetPlatform: .macApp)
                }
            }

            // Options Button for iOS
            heroIconButton(
                icon: "line.3.horizontal",
                index: 2,
                helpText: viewModel.tr("console.options")
            ) {
                SoundEffectService.shared.play(.click)
                viewModel.gameForSettingsSheet = g
            }
            
            // Play Time Indicator for iOS ports
            HStack(spacing: 7) {
                Image(systemName: "clock.fill")
                    .font(.system(size: 15, weight: .heavy, design: .rounded))
                    .foregroundColor(NXTheme.isNeonBlack ? .white : NXTheme.primary)
                
                Text(viewModel.formattedPlayTime(for: g))
                    .font(.system(size: 20, weight: .heavy, design: .rounded))
                    .foregroundColor(NXTheme.textPrimary)
            }
            .padding(.leading, 8)
            .shadow(color: Color.black.opacity(0.85), radius: 6, x: 0, y: 2)
        }
    }

    @ViewBuilder
    internal func unportedActionBar(for u: SelectableGame) -> some View {
        let isPortFocused = viewModel.isFocusOnHeroBar && viewModel.heroActionFocusIndex == 0
        HeroPortNowButton(
            isBuilding: isUnportedBuilding,
            progressFraction: viewModel.progressFraction,
            isFocused: isPortFocused,
            action: {
                SoundEffectService.shared.play(.click)
                viewModel.selectedGame = u
                viewModel.gameForPortModal = u
            }
        )

        if let base = u.baseFile {
            heroSecondaryButton(icon: "folder.fill", title: viewModel.tr("actions.app_files"), index: 1) {
                SoundEffectService.shared.play(.click)
                NSWorkspace.shared.activateFileViewerSelecting([base.url])
            }
        }
    }

    internal func heroSecondaryButton(icon: String, title: String, index: Int, action: @escaping () -> Void) -> some View {
        let isFocused = viewModel.isFocusOnHeroBar && viewModel.heroActionFocusIndex == index
        return HeroHoverSecondaryButton(
            icon: icon,
            title: title,
            isFocused: isFocused,
            action: action
        )
    }

    internal func heroIconButton(icon: String, index: Int, helpText: String, action: @escaping () -> Void) -> some View {
        let isFocused = viewModel.isFocusOnHeroBar && viewModel.heroActionFocusIndex == index
        return HeroHoverIconButton(
            icon: icon,
            isFocused: isFocused,
            helpText: helpText,
            action: action
        )
    }
}
