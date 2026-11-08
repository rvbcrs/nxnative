import SwiftUI
import AppKit

public struct SwitchConsoleLibraryView: View {
    @ObservedObject public var viewModel: AppViewModel
    public let games: [PortedGame]
    public let containerHeight: CGFloat
    @State internal var scrollWheelMonitor: Any? = nil
    @State private var hoveredTargetGamePath: String? = nil

    public init(viewModel: AppViewModel, games: [PortedGame], containerHeight: CGFloat = 720) {
        self.viewModel = viewModel
        self.games = games
        self.containerHeight = containerHeight
    }

    private var macGames: [PortedGame] {
        games.filter { $0.platform == .macApp && !$0.isSwitch2 }
    }

    private var switch2Games: [PortedGame] {
        games.filter { $0.platform == .macApp && $0.isSwitch2 }
    }

    private var switch1And2Games: [PortedGame] {
        games.filter { $0.platform == .macApp || $0.platform == .nonSwitch }
    }

    private var iosGames: [PortedGame] {
        games.filter { $0.platform == .ios }
    }

    private var nonSwitchGames: [PortedGame] {
        games.filter { $0.platform == .nonSwitch }
    }

    internal var sortedUnportedGames: [SelectableGame] {
        var list = viewModel.unportedGames
        if viewModel.activeGroupFilter == .switch2 {
            list = list.filter { $0.isSwitch2 || $0.isNup }
        }
        let query = viewModel.librarySearchText.trimmingCharacters(in: .whitespacesAndNewlines)
        if !query.isEmpty {
            list = list.filter {
                $0.name.localizedCaseInsensitiveContains(query) ||
                ($0.titleId?.localizedCaseInsensitiveContains(query) == true)
            }
        }
        return list
    }

    private var currentTargetGameItem: (PortedGame?, SelectableGame?) {
        let items = viewModel.unifiedItems(for: games)
        if items.indices.contains(viewModel.focusedUnifiedIndex) {
            switch items[viewModel.focusedUnifiedIndex] {
            case .ported(let g): return (g, nil)
            case .unported(let u): return (nil, u)
            }
        } else if let first = items.first {
            switch first {
            case .ported(let g): return (g, nil)
            case .unported(let u): return (nil, u)
            }
        }
        if let g = viewModel.currentFocusedGame { return (g, nil) }
        if let u = viewModel.focusedUnportedGame ?? sortedUnportedGames.first { return (nil, u) }
        return (nil, nil)
    }

    public var body: some View {
        let (targetGame, targetUnported) = currentTargetGameItem

        ZStack(alignment: .bottomLeading) {
            // MARK: - Layer 0: Full Screen Artwork with Black Fade Borders
            ConsoleHeroBackgroundView(
                game: targetGame,
                unportedGame: targetUnported,
                viewModel: viewModel
            )
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .ignoresSafeArea()

            // MARK: - Layer 1: Top Navigation (Back Button on Left, Search Bar on Right)
            VStack {
                HStack(spacing: 12) {
                    if viewModel.isViewingGameDetail {
                        Button(action: {
                            withAnimation(.spring(response: 0.32, dampingFraction: 0.82)) {
                                viewModel.isViewingGameDetail = false
                                viewModel.isFocusOnHeroBar = false
                            }
                            SoundEffectService.shared.play(.click)
                        }) {
                            HStack(spacing: 6) {
                                Image(systemName: "chevron.left")
                                    .font(.system(size: 11, weight: .bold))
                                Text("All Games")
                                    .font(.system(size: 12, weight: .bold, design: .rounded))
                            }
                            .foregroundColor(.white)
                            .padding(.horizontal, 13)
                            .padding(.vertical, 6.5)
                            .nxGlassBar(
                                in: Capsule(),
                                fallbackFill: NXTheme.glassSurfaceElevated.opacity(0.85),
                                fallbackStroke: Color.white.opacity(0.20)
                            )
                        }
                        .buttonStyle(NXPressableButtonStyle())
                        .nxNoFocusRing()
                        .transition(.move(edge: .leading).combined(with: .opacity))
                    }

                    Spacer()

                    if viewModel.isBuilding {
                        HStack(spacing: 6) {
                            ProgressView()
                                .controlSize(.small)
                            Text(viewModel.tr("status.building"))
                                .font(.system(size: 11, weight: .bold, design: .rounded))
                                .foregroundColor(.white)
                        }
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .nxGlassBar(
                            in: Capsule(),
                            tint: NXTheme.primary.opacity(0.50),
                            fallbackFill: NXTheme.primary.opacity(0.35),
                            fallbackStroke: NXTheme.secondary.opacity(0.6)
                        )
                        .nxGlassTransition(.materialize)
                    }

                    NXLiquidGlassSearchField(
                        viewModel.tr("library.search_placeholder"),
                        text: $viewModel.librarySearchText
                    )
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .frame(maxWidth: 220)
                    .nxGlassBar(
                        in: Capsule(),
                        fallbackFill: NXTheme.glassSurfaceElevated.opacity(0.85),
                        fallbackStroke: NXTheme.borderSubtle
                    )
                }
                .padding(.horizontal, 34)
                .padding(.top, 10)

                Spacer()
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .zIndex(20)

            // MARK: - Layer 2: Main Interactive Content (Browse Cards or Detail Deck)
            if viewModel.isViewingGameDetail {
                // Game Detail View (Revealed on click)
                ConsoleGameDetailView(
                    game: targetGame,
                    unportedGame: targetUnported,
                    viewModel: viewModel
                )
                .padding(.horizontal, 36)
                .padding(.bottom, 22)
                .transition(.asymmetric(
                    insertion: .opacity.combined(with: .move(edge: .bottom)),
                    removal: .opacity.combined(with: .move(edge: .bottom))
                ))
                .zIndex(10)
            } else {
                // Games Gallery Carousel: Positioned a little on top of bottom bar
                VStack(spacing: 0) {
                    Spacer()

                    UnifiedConsoleGridView(viewModel: viewModel, games: games)
                        .padding(.bottom, 14)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .transition(.asymmetric(
                    insertion: .opacity.combined(with: .move(edge: .bottom)),
                    removal: .opacity.combined(with: .move(edge: .bottom))
                ))
                .zIndex(10)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomLeading)
        .animation(.spring(response: 0.35, dampingFraction: 0.82), value: viewModel.isViewingGameDetail)
        .onAppear {
            installScrollWheelForwarder()
        }
        .onDisappear {
            removeScrollWheelForwarder()
        }
    }
}
