import SwiftUI
import AppKit

public struct SquareGameCardView: View {
    public let game: PortedGame
    @ObservedObject public var viewModel: AppViewModel
    public let isFocused: Bool
    public let isDropTarget: Bool
    public let baseSize: CGFloat
    public let onSelect: () -> Void
    @ObservedObject private var deploymentTracker = IosDeploymentTracker.shared
    @ObservedObject private var deviceService = DeviceDeploymentService.shared
    @ObservedObject private var artworkStore = ArtworkStore.shared
    @ObservedObject private var coverService = GameCoverService.shared

    public init(
        game: PortedGame,
        viewModel: AppViewModel,
        isFocused: Bool,
        isDropTarget: Bool = false,
        baseSize: CGFloat = 170,
        onSelect: @escaping () -> Void
    ) {
        self.game = game
        self.viewModel = viewModel
        self.isFocused = isFocused
        self.isDropTarget = isDropTarget
        self.baseSize = baseSize
        self.onSelect = onSelect
    }

    private var iconImage: NSImage {
        _ = artworkStore.refreshTrigger
        _ = coverService.refreshRevision
        return artworkStore.loadSquareIcon(for: game)
    }

    private var isBeingDragged: Bool {
        viewModel.draggedGame?.url.standardized.path == game.url.standardized.path
    }

    private var isBeingPorted: Bool {
        if viewModel.isBuilding {
            if let bId = viewModel.buildingGameId {
                if bId == game.uniqueKey || bId == game.titleId || bId == game.bundleId { return true }
            }
            if let sel = viewModel.selectedGame {
                if viewModel.deduplicationKey(for: game) == viewModel.deduplicationKey(for: sel) { return true }
            }
        }
        return false
    }

    private var isBeingDeployed: Bool {
        if deviceService.activeDeployment.isRunning, let dGame = deviceService.currentDeployingGame {
            return viewModel.deduplicationKey(for: game) == viewModel.deduplicationKey(for: dGame)
        }
        return false
    }

    private var isBusyWithTask: Bool {
        isBeingPorted || isBeingDeployed
    }

    private var progress: Double {
        if isBeingDeployed {
            return max(0.0, min(1.0, deviceService.activeDeployment.progressFraction))
        }
        return max(0.0, min(1.0, viewModel.progressFraction))
    }

    private var stageText: String {
        if isBeingDeployed {
            return deviceService.activeDeployment.phase.rawValue
        }
        let current = max(1, viewModel.stageIndex + 1)
        let total = viewModel.totalStages > 0 ? viewModel.totalStages : 10
        return String(format: "Stage %02d/%02d", current, total)
    }

    private var singleTileArt: some View {
        ZStack(alignment: .bottomTrailing) {
            Image(nsImage: iconImage)
                .resizable()
                .scaledToFill()
                .frame(width: baseSize, height: baseSize, alignment: .top)
                .clipped()
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))

            LinearGradient(
                colors: [Color.clear, Color.black.opacity(0.35)],
                startPoint: .center,
                endPoint: .bottom
            )
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        }
    }

    public var body: some View {
        ZStack(alignment: .bottomTrailing) {
            // MARK: - 1:1 Square Nintendo Switch Tile with Progress Stack
            if isBusyWithTask {
                ZStack {
                    singleTileArt.opacity(0.50)
                    singleTileArt.opacity(1.0)
                        .mask(
                            VStack(spacing: 0) {
                                Spacer(minLength: 0)
                                Rectangle().frame(height: baseSize * CGFloat(progress))
                            }
                        )
                }
            } else {
                singleTileArt
            }

            // In-Progress Centered Percentage & Bottom Stage Pill
            if isBusyWithTask {
                inProgressOverlay
            }

            // Top Right: Cancel Port Button (Only when building & focused)
            if isBeingPorted && isFocused {
                VStack {
                    HStack {
                        Spacer()
                        cancelPortButton
                    }
                    Spacer()
                }
                .transition(.scale.combined(with: .opacity))
            }
        }
        .frame(width: baseSize, height: baseSize)
        .opacity(isBeingDragged ? 0.35 : 1.0)
        // Liquid Glass micro-capsules placed outside so backdrop refraction renders natively
        .overlay(alignment: .bottomTrailing) {
            if !isBusyWithTask {
                NXGlassContainer(spacing: 4) {
                    HStack(spacing: 4) {
                        let badgeText = game.platform == .macApp ? "MAC" : (game.platform == .nonSwitch ? "NATIVE" : "IOS")
                        let badgeColor = game.platform == .macApp ? NXTheme.primary : (game.platform == .nonSwitch ? Color(red: 0.20, green: 0.82, blue: 0.60) : NXTheme.secondary)

                        Text(badgeText)
                            .font(.system(size: 8, weight: .black, design: .rounded))
                            .foregroundColor(.white)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2.5)
                            .nxGlassBar(
                                in: Capsule(),
                                tint: badgeColor.opacity(0.68),
                                fallbackFill: badgeColor.opacity(0.85),
                                fallbackStroke: Color.white.opacity(0.22)
                            )

                        if game.platform != .ios, viewModel.iosPort(for: game) != nil {
                            Text("IOS")
                                .font(.system(size: 8, weight: .black, design: .rounded))
                                .foregroundColor(.white)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2.5)
                                .nxGlassBar(
                                    in: Capsule(),
                                    tint: NXTheme.secondary.opacity(0.68),
                                    fallbackFill: NXTheme.secondary.opacity(0.85),
                                    fallbackStroke: Color.white.opacity(0.22)
                                )
                        }

                        if SaveSyncService.shared.isCloudSyncActive(for: game) {
                            Image(systemName: "icloud.fill")
                                .font(.system(size: 8, weight: .bold))
                                .foregroundColor(.white)
                                .padding(.horizontal, 5)
                                .padding(.vertical, 2.5)
                                .nxGlassBar(
                                    in: Capsule(),
                                    tint: Color.blue.opacity(0.68),
                                    fallbackFill: Color.blue.opacity(0.85),
                                    fallbackStroke: Color.white.opacity(0.22)
                                )
                        }
                    }
                    .padding(8)
                }
            }
        }
        // iOS Sideload Renewal Countdown Badge (Top Right Corner)
        .overlay(alignment: .topTrailing) {
            if !isBusyWithTask, let record = deploymentTracker.deploymentRecord(for: game) {
                IosRenewalBadgeView(record: record)
                    .padding(8)
            }
        }
        // MARK: - Switch Glowing Focus & Drop Target Frame
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .strokeBorder(
                    isDropTarget
                        ? AnyShapeStyle(NXTheme.primary)
                        : (isFocused
                            ? AnyShapeStyle(LinearGradient(colors: [Color.white.opacity(0.95), NXTheme.primary], startPoint: .topLeading, endPoint: .bottomTrailing))
                            : (isBusyWithTask ? AnyShapeStyle(NXTheme.primary.opacity(0.85)) : AnyShapeStyle(Color.white.opacity(0.16)))),
                    lineWidth: (isDropTarget || isFocused || isBusyWithTask) ? 3.5 : 1
                )
        )
        .shadow(
            color: isDropTarget ? NXTheme.primary.opacity(0.85) : (isFocused ? NXTheme.primary.opacity(0.65) : Color.black.opacity(0.35)),
            radius: (isDropTarget || isFocused) ? 8 : 4,
            x: 0,
            y: (isDropTarget || isFocused) ? 2 : 2
        )
        .shadow(
            color: (isDropTarget || isFocused) ? NXTheme.primary.opacity(0.35) : Color.clear,
            radius: (isDropTarget || isFocused) ? 18 : 0,
            x: 0,
            y: (isDropTarget || isFocused) ? 3 : 0
        )
        .scaleEffect(isDropTarget ? 1.05 : (isFocused ? 1.08 : 1.0))
        .animation(.spring(response: 0.28, dampingFraction: 0.76), value: isFocused)
        .animation(.spring(response: 0.24, dampingFraction: 0.80), value: isDropTarget)
        .animation(.easeInOut(duration: 0.20), value: isBeingDragged)
        .contentShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .onTapGesture {
            onSelect()
        }
        .contextMenu {
            if game.isPlayableLocally {
                Button {
                    viewModel.launchGame(game)
                } label: {
                    Label(viewModel.tr("common.play"), systemImage: "play.fill")
                }
            } else {
                let isDeployed = deploymentTracker.isGameDeployed(game)
                Button {
                    viewModel.gameForSettingsSheet = game
                } label: {
                    Label(
                        isDeployed ? viewModel.tr("actions.renew_ios") : viewModel.tr("actions.send_ios"),
                        systemImage: isDeployed ? "arrow.triangle.2.circlepath" : "arrow.up.forward.app"
                    )
                }
            }

            Button {
                viewModel.gameForSettingsSheet = game
            } label: {
                Label(viewModel.tr("actions.game_settings"), systemImage: "slider.horizontal.3")
            }

            Button {
                viewModel.revealInFinder(url: game.url)
            } label: {
                Label(viewModel.tr("actions.app_files"), systemImage: "folder")
            }

            Button {
                let profile = GameDetailsProfile.inspect(for: game)
                viewModel.revealSaveFolder(profile.saveDirectory)
            } label: {
                Label(viewModel.tr("actions.save_location"), systemImage: "internaldrive")
            }

            Divider()

            Button {
                viewModel.gameToRemove = game
                viewModel.showRemoveConfirm = true
            } label: {
                Label(viewModel.tr("actions.remove_from_library"), systemImage: "eye.slash")
            }

            Button(role: .destructive) {
                viewModel.gameToTrash = game
                viewModel.showTrashConfirm = true
            } label: {
                Label(viewModel.tr("actions.move_to_trash"), systemImage: "trash")
            }
        }
    }

    // MARK: - Active Build & Deploy Overlay (% Center + Stage Bottom)
    private var inProgressOverlay: some View {
        ZStack {
            // Centered Bold Percentage
            VStack(spacing: 4) {
                Text("\(Int(progress * 100))%")
                    .font(.system(size: 26, weight: .black, design: .rounded))
                    .foregroundColor(.white)
                    .shadow(color: Color.black.opacity(0.85), radius: 6, x: 0, y: 2)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 6)
            .background(
                Capsule()
                    .fill(Color.black.opacity(0.72))
                    .overlay(
                        Capsule()
                            .strokeBorder(NXTheme.primary.opacity(0.85), lineWidth: 1.2)
                    )
            )
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
            
            // Bottom Discrete Stage Indicator
            VStack {
                Spacer()
                Text(stageText)
                    .font(.system(size: 8.5, weight: .bold, design: .monospaced))
                    .foregroundColor(.white.opacity(0.92))
                    .padding(.horizontal, 7)
                    .padding(.vertical, 2.5)
                    .background(
                        Capsule()
                            .fill(Color.black.opacity(0.75))
                            .overlay(
                                Capsule()
                                    .strokeBorder(Color.white.opacity(0.18), lineWidth: 0.8)
                            )
                    )
                    .padding(.bottom, 7)
            }
            .frame(maxWidth: .infinity, alignment: .center)
        }
    }

    // MARK: - Top Right Cancel Button
    private var cancelPortButton: some View {
        Button(action: {
            SoundEffectService.shared.play(.click)
            viewModel.cancelBuild()
        }) {
            HStack(spacing: 3.5) {
                Image(systemName: "xmark")
                    .font(.system(size: 8.5, weight: .black))
                Text(viewModel.tr("library.cancel_port"))
                    .font(.system(size: 8.5, weight: .bold, design: .rounded))
                if GameControllerService.shared.isGamepadConnected {
                    Text("(B)")
                        .font(.system(size: 7.5, weight: .black, design: .monospaced))
                        .opacity(0.9)
                }
            }
            .foregroundColor(.white)
            .padding(.horizontal, 7)
            .padding(.vertical, 3.5)
            .background(
                Capsule()
                    .fill(Color(red: 0.85, green: 0.18, blue: 0.18).opacity(0.92))
                    .overlay(
                        Capsule().strokeBorder(Color.white.opacity(0.35), lineWidth: 1)
                    )
            )
        }
        .buttonStyle(PlainButtonStyle())
        .padding(6)
    }
}
