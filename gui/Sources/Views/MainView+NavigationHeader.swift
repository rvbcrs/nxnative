import SwiftUI

// MARK: - Navigation Header and Island Views for MainView
extension MainView {
    internal var navigationHeader: some View {
        NXGlassContainer(spacing: 14) {
            HStack(alignment: .top, spacing: 12) {
                // Left: Brand Logo & Title (without pill background)
                brandIsland
                
                Spacer(minLength: 8)
                
                // Compatibility Search Field (on tab 1, same line as NxNative Launcher)
                if viewModel.selectedTab == 1 {
                    NXLiquidGlassSearchField(
                        viewModel.tr("compatibility.search"),
                        text: $viewModel.compatibilitySearchText,
                        onClear: { SoundEffectService.shared.play(.click) }
                    )
                    .padding(.horizontal, 12)
                    .padding(.vertical, 7)
                    .frame(maxWidth: 240)
                    .nxGlassCard(cornerRadius: 16, isNested: true)
                }
                
                // My Games Search Field (on tab 0, only when browsing games, hidden when game is selected)
                if viewModel.selectedTab == 0 && !viewModel.isViewingGameDetail {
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
                
                // Right: Build & Readiness Status Indicator (on non-hero tabs or during active build)
                if viewModel.selectedTab != 0 || viewModel.isBuilding {
                    statusIsland
                }
            }
            .padding(.horizontal, 34)
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity)
            .frame(minHeight: 48)
            .background(
                Group {
                    if viewModel.selectedTab == 0 {
                        Color.clear
                    } else if !useFloatingGlassBars {
                        ZStack {
                            NXTheme.canvasObsidian.opacity(0.85)
                            Rectangle().fill(.ultraThinMaterial)
                        }
                    }
                }
            )
            .overlay(
                Group {
                    if viewModel.selectedTab != 0 && !useFloatingGlassBars {
                        Rectangle()
                            .frame(height: 1)
                            .foregroundColor(NXTheme.borderSubtle)
                    }
                },
                alignment: .bottom
            )
        }
    }
    
    private var brandIsland: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 10) {
                AppLogoView(viewModel: viewModel)
                
                HStack(spacing: 6) {
                    Text("NxNative Launcher")
                        .font(.system(size: 14, weight: .bold, design: .rounded))
                        .foregroundColor(NXTheme.textPrimary)
                        .lineLimit(1)
                    
                    if let update = viewModel.updateInfo, update.hasUpdate {
                        Button(action: {
                            if viewModel.isBuilding {
                                SoundEffectService.shared.play(.error)
                                viewModel.logs.append(LogEntry(level: .warning, message: viewModel.tr("build.update_locked_during_build")))
                                return
                            }
                            SoundEffectService.shared.play(.click)
                            viewModel.openUpdateCheckerAndAutoInstall()
                        }) {
                            HStack(spacing: 4) {
                                if viewModel.isBuilding {
                                    Image(systemName: "lock.fill")
                                        .font(.system(size: 7))
                                        .foregroundColor(.white.opacity(0.85))
                                } else {
                                    Circle()
                                        .fill(NXTheme.secondary)
                                        .frame(width: 5, height: 5)
                                }
                                Text(viewModel.tr("nav.update"))
                                    .font(.system(size: 9, weight: .bold))
                                    .foregroundColor(.white)
                            }
                            .padding(.horizontal, 7)
                            .padding(.vertical, 3)
                            .nxGlassInteractive(
                                in: Capsule(),
                                tint: NXTheme.secondary.opacity(0.65),
                                isSelected: true,
                                fallbackFill: NXTheme.secondary.opacity(0.35),
                                fallbackSelectedFill: NXTheme.secondary.opacity(0.35)
                            )
                            .nxGlassTransition(.materialize)
                        }
                        .buttonStyle(NXPressableButtonStyle())
                        .help(viewModel.isBuilding ? viewModel.tr("build.update_locked_during_build") : viewModel.tr("nav.update_tooltip"))
                    }
                }
            }

            // Back button symbol (without text) below the icon and below nxnative_launcher title
            if viewModel.selectedTab == 0 && viewModel.isViewingGameDetail {
                Button(action: {
                    withAnimation(.spring(response: 0.32, dampingFraction: 0.82)) {
                        viewModel.isViewingGameDetail = false
                        viewModel.isFocusOnHeroBar = false
                    }
                    SoundEffectService.shared.play(.click)
                }) {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(.white)
                        .frame(width: 30, height: 30)
                        .nxGlassBar(
                            in: Circle(),
                            fallbackFill: NXTheme.glassSurfaceElevated.opacity(0.85),
                            fallbackStroke: Color.white.opacity(0.22)
                        )
                }
                .buttonStyle(NXPressableButtonStyle())
                .nxNoFocusRing()
                .help(viewModel.tr("nav.back_to_library"))
                .transition(.asymmetric(
                    insertion: .opacity.combined(with: .scale(scale: 0.82)),
                    removal: .opacity.combined(with: .scale(scale: 0.82))
                ))
            }
        }
        .padding(.leading, 0)
        .padding(.trailing, 8)
        .padding(.vertical, 3)
    }
    
    internal var leftNavigationRail: some View {
        NXGlassContainer(spacing: 6) {
            VStack(spacing: 6) {
                ForEach(tabs, id: \.tag) { item in
                    let isSelected = viewModel.selectedTab == item.tag
                    Button(action: {
                        guard !viewModel.isAnyModalPresented else { return }
                        guard viewModel.selectedTab != item.tag else { return }
                        SoundEffectService.shared.play(.tabSwitch)
                        viewModel.selectedTab = item.tag
                    }) {
                        ZStack {
                            Image(systemName: item.icon)
                                .font(.system(size: 15, weight: isSelected ? .bold : .semibold))
                                .foregroundColor(isSelected ? .white : .white.opacity(0.78))
                                .frame(width: 38, height: 38)
                        }
                        .contentShape(Circle())
                    }
                    .buttonStyle(NXPressableButtonStyle())
                    .disabled(viewModel.isAnyModalPresented)
                    .help(item.title)
                    .nxNoFocusRing()
                    .matchedGeometryEffect(id: item.tag, in: navTabNamespace, isSource: true)
                }
            }
            .background {
                NXLiquidSlidingPill(
                    in: Circle(),
                    tint: NXTheme.primary.opacity(viewModel.liquidGlassEnvironment.mix(frosted: 0.86, liquid: 0.72))
                )
                .matchedGeometryEffect(
                    id: animatedTabPill,
                    in: navTabNamespace,
                    properties: .frame,
                    anchor: .center,
                    isSource: false
                )
            }
            .padding(4)
            .nxGlassBar(
                in: Capsule(),
                fallbackFill: NXTheme.glassSurfaceElevated.opacity(0.75),
                fallbackStroke: NXTheme.borderSubtle
            )
        }
    }
    
    private var statusIsland: some View {
        HStack(spacing: 8) {
            if viewModel.isBuilding {
                HStack(spacing: 6) {
                    ProgressView()
                        .controlSize(.small)
                    Text(viewModel.tr("status.building"))
                        .font(.system(size: 11, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .nxGlassBar(
                    in: Capsule(),
                    tint: NXTheme.primary.opacity(0.50),
                    fallbackFill: NXTheme.primary.opacity(0.35),
                    fallbackStroke: NXTheme.secondary.opacity(0.6)
                )
                .nxGlassTransition(.materialize)
            }
        }
        .fixedSize(horizontal: true, vertical: false)
    }
}

internal struct BrandIslandCapsuleModifier: ViewModifier {
    let isEnabled: Bool
    
    func body(content: Content) -> some View {
        if isEnabled {
            content.nxGlassBar(in: Capsule())
        } else {
            content
        }
    }
}
