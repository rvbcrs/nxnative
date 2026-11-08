import SwiftUI
import AppKit

public struct GameSettingsIosDeploymentView: View {
    public let game: PortedGame
    @ObservedObject internal var deviceService = DeviceDeploymentService.shared
    @ObservedObject internal var deploymentTracker = IosDeploymentTracker.shared

    @State internal var showDeployLogs: Bool = false
    @State internal var showCustomSigning: Bool = false
    @State internal var p12Path: String = ""
    @State internal var p12Password: String = ""
    @State internal var mobileprovisionPath: String = ""
    @State internal var importMessage: String? = nil
    @State internal var isImportingCert: Bool = false

    internal var hasExternalRomfs: Bool {
        let parent = game.url.deletingLastPathComponent()
        return FileManager.default.fileExists(atPath: parent.appendingPathComponent("RomFS.img").path) ||
               FileManager.default.fileExists(atPath: parent.appendingPathComponent("romfs.img").path)
    }

    public init(game: PortedGame) {
        self.game = game
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            headerBar

            let deployment = deviceService.activeDeployment
            if deployment.isRunning {
                activeDeploymentCard(deployment: deployment)
            } else if deployment.phase == .completed {
                completedCard(deployment: deployment)
            } else if deployment.phase == .failed {
                failedCard(deployment: deployment)
            }

            if !deployment.isRunning {
                if let record = deploymentTracker.deploymentRecord(for: game) {
                    renewalStatusCard(record: record)
                } else {
                    untrackedSideloadCard
                }
                deviceAndSigningSection
                actionSection
            }
        }
        .padding(14)
        .nxGlassCard(cornerRadius: 14)
        .onAppear {
            if deviceService.connectedDevices.isEmpty || deviceService.signingTeams.isEmpty {
                deviceService.refreshDevicesAndTeams()
            }
            deviceService.syncInstalledApps(with: [game])
            if mobileprovisionPath.isEmpty, let saved = UserDefaults.standard.string(forKey: "NXNative_SavedCustomProvisioningProfilePath") {
                mobileprovisionPath = saved
            }
        }
    }

    // MARK: - Header
    private var headerBar: some View {
        HStack(spacing: 8) {
            Label(L10n.t("settings_modal.ios_deploy_title"), systemImage: "iphone.badge.play")
                .font(.system(size: 13, weight: .bold, design: .rounded))
                .foregroundColor(NXTheme.textPrimary)

            Spacer()

            HStack(spacing: 8) {
                Button(action: {
                    SoundEffectService.shared.play(.click)
                    let deployURL = deviceService.resolveDeployableURL(for: game)
                    deviceService.shareViaAirDrop(fileURL: deployURL)
                }) {
                    HStack(spacing: 4) {
                        Image(systemName: "airdrop")
                        Text(L10n.t("common.airdrop"))
                            .font(.system(size: 10.5, weight: .semibold))
                    }
                }
                .buttonStyle(NXSecondaryButtonStyle())
                .controlSize(.mini)
                .help(L10n.t("settings_modal.airdrop_help"))

                Button(action: {
                    SoundEffectService.shared.play(.click)
                    let deployURL = deviceService.resolveDeployableURL(for: game)
                    deviceService.revealInFinder(fileURL: deployURL)
                }) {
                    HStack(spacing: 4) {
                        Image(systemName: "folder")
                        Text(L10n.t("settings_modal.show_ipa"))
                            .font(.system(size: 10.5, weight: .semibold))
                    }
                }
                .buttonStyle(NXSecondaryButtonStyle())
                .controlSize(.mini)
            }
        }
    }

    // MARK: - Device & Signing Section
    private var deviceAndSigningSection: some View {
        VStack(spacing: 8) {
            HStack(spacing: 8) {
                Image(systemName: "iphone.gen3")
                    .foregroundColor(NXTheme.primary)
                    .font(.system(size: 13))
                Text(L10n.t("settings_modal.install_on_label"))
                    .font(.system(size: 11.5, weight: .semibold))
                    .foregroundColor(NXTheme.textPrimary)

                Spacer()

                if deviceService.connectedDevices.isEmpty {
                    Text(L10n.t("settings_modal.no_devices"))
                        .font(.system(size: 11))
                        .foregroundColor(NXTheme.textSecondary)
                } else {
                    Picker("", selection: $deviceService.selectedDevice) {
                        ForEach(deviceService.connectedDevices) { dev in
                            Text("\(dev.name) (\(dev.model))").tag(Optional(dev))
                        }
                    }
                    .pickerStyle(MenuPickerStyle())
                    .frame(maxWidth: 240)

                    Circle()
                        .fill(deviceService.selectedDevice?.isAvailable == true ? Color.green : Color.orange)
                        .frame(width: 7, height: 7)
                }

                Button(action: {
                    SoundEffectService.shared.play(.click)
                    deviceService.refreshDevicesAndTeams()
                }) {
                    Image(systemName: deviceService.isDetecting ? "arrow.triangle.2.circlepath" : "arrow.clockwise")
                        .font(.system(size: 11))
                }
                .buttonStyle(NXSecondaryButtonStyle())
                .controlSize(.mini)
                .disabled(deviceService.isDetecting)
            }

            HStack(spacing: 8) {
                Image(systemName: "person.badge.shield.checkmark")
                    .foregroundColor(NXTheme.primary)
                    .font(.system(size: 13))
                Text(L10n.t("settings_modal.signing_team_label"))
                    .font(.system(size: 11.5, weight: .semibold))
                    .foregroundColor(NXTheme.textPrimary)

                Spacer()

                if deviceService.signingTeams.isEmpty {
                    Text(L10n.t("settings_modal.no_teams_found"))
                        .font(.system(size: 11))
                        .foregroundColor(NXTheme.textSecondary)
                } else {
                    Picker("", selection: $deviceService.selectedSigningTeam) {
                        Text(L10n.t("settings.ios_unsigned_sideloading")).tag(Optional<DeveloperSigningTeam>.none)
                        ForEach(deviceService.signingTeams) { team in
                            Text(team.displayName).tag(Optional(team))
                        }
                    }
                    .pickerStyle(MenuPickerStyle())
                    .frame(maxWidth: 240)
                }
            }

            // Custom Signing Identity Disclosure
            DisclosureGroup(isExpanded: $showCustomSigning) {
                VStack(alignment: .leading, spacing: 8) {
                    Text(L10n.t("settings.ios_custom_cert_desc"))
                        .font(.system(size: 10.5))
                        .foregroundColor(NXTheme.textSecondary)

                    HStack(spacing: 8) {
                        Button(L10n.t("settings.ios_select_p12")) {
                            let panel = NSOpenPanel()
                            panel.canChooseFiles = true
                            panel.canChooseDirectories = false
                            panel.allowedContentTypes = []
                            panel.prompt = "Choose .p12"
                            if panel.runModal() == .OK, let url = panel.url {
                                p12Path = url.path
                            }
                        }
                        .buttonStyle(NXSecondaryButtonStyle())
                        .controlSize(.mini)

                        if !p12Path.isEmpty {
                            HStack(spacing: 4) {
                                Text(URL(fileURLWithPath: p12Path).lastPathComponent)
                                    .font(.system(size: 10.5, design: .monospaced))
                                    .foregroundColor(NXTheme.textPrimary)
                                    .lineLimit(1)

                                Button(action: {
                                    p12Path = ""
                                    p12Password = ""
                                    importMessage = nil
                                }) {
                                    Image(systemName: "xmark.circle.fill")
                                        .foregroundColor(NXTheme.textSecondary)
                                        .font(.system(size: 11))
                                }
                                .buttonStyle(PlainButtonStyle())
                            }
                        }
                    }

                    if !p12Path.isEmpty {
                        HStack(spacing: 8) {
                            SecureField(L10n.t("settings.ios_p12_password_placeholder"), text: $p12Password)
                                .textFieldStyle(RoundedBorderTextFieldStyle())
                                .font(.system(size: 11))
                                .frame(maxWidth: 180)

                            Button(isImportingCert ? L10n.t("settings.ios_importing") : L10n.t("settings.ios_import_keychain")) {
                                isImportingCert = true
                                deviceService.importP12Certificate(fileURL: URL(fileURLWithPath: p12Path), password: p12Password) { success, msg in
                                    isImportingCert = false
                                    importMessage = msg
                                }
                            }
                            .buttonStyle(NXSecondaryButtonStyle())
                            .controlSize(.mini)
                            .disabled(isImportingCert)
                        }
                    }

                    HStack(spacing: 8) {
                        Button(L10n.t("settings.ios_select_profile")) {
                            let panel = NSOpenPanel()
                            panel.canChooseFiles = true
                            panel.canChooseDirectories = false
                            panel.allowedContentTypes = []
                            panel.prompt = "Choose Profile"
                            if panel.runModal() == .OK, let url = panel.url {
                                mobileprovisionPath = url.path
                                UserDefaults.standard.set(url.path, forKey: "NXNative_SavedCustomProvisioningProfilePath")
                            }
                        }
                        .buttonStyle(NXSecondaryButtonStyle())
                        .controlSize(.mini)

                        if !mobileprovisionPath.isEmpty {
                            HStack(spacing: 4) {
                                Text(URL(fileURLWithPath: mobileprovisionPath).lastPathComponent)
                                    .font(.system(size: 10.5, design: .monospaced))
                                    .foregroundColor(NXTheme.textPrimary)
                                    .lineLimit(1)

                                Button(action: {
                                    mobileprovisionPath = ""
                                    UserDefaults.standard.removeObject(forKey: "NXNative_SavedCustomProvisioningProfilePath")
                                }) {
                                    Image(systemName: "xmark.circle.fill")
                                        .foregroundColor(NXTheme.textSecondary)
                                        .font(.system(size: 11))
                                }
                                .buttonStyle(PlainButtonStyle())
                            }
                        }
                    }

                    if let msg = importMessage {
                        Text(msg)
                            .font(.system(size: 10))
                            .foregroundColor(msg.contains("successfully") ? Color.green : Color.orange)
                    }
                }
                .padding(.top, 4)
            } label: {
                Label(L10n.t("settings.ios_custom_cert_title"), systemImage: "signature")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(NXTheme.textSecondary)
            }

            HStack(spacing: 6) {
                if let team = deviceService.selectedSigningTeam {
                    if team.hasCertificateInKeychain {
                        Image(systemName: "checkmark.shield.fill")
                            .foregroundColor(Color.green)
                            .font(.system(size: 11))
                        Text("Certificado Apple Developer ativo no Keychain")
                            .font(.system(size: 10.5))
                            .foregroundColor(NXTheme.textSecondary)
                    } else {
                        Image(systemName: "info.circle.fill")
                            .foregroundColor(.orange)
                            .font(.system(size: 11))
                        Text("Perfil Pessoal (7 dias) • Requer Modo Desenvolvedor")
                            .font(.system(size: 10.5))
                            .foregroundColor(NXTheme.textSecondary)
                        Spacer()
                        Button("Xcode") {
                            deviceService.openXcodeAccounts()
                        }
                        .buttonStyle(NXSecondaryButtonStyle())
                        .controlSize(.mini)
                    }
                } else {
                    Image(systemName: "lock.open.fill")
                        .foregroundColor(NXTheme.secondary)
                        .font(.system(size: 11))
                    Text("Sem assinatura • Pronto para AltStore / TrollStore / Sideloadly")
                        .font(.system(size: 10.5))
                        .foregroundColor(NXTheme.textSecondary)
                }
                Spacer()
            }
            .padding(.horizontal, 4)
        }
        .padding(10)
        .nxGlassCard(cornerRadius: 10, isNested: true)
    }
}
