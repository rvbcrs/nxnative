import Foundation
import AppKit

// MARK: - Asynchronous devicectl Execution with Real-Time Pipe Streaming
extension DeviceDeploymentService {
    internal func executeDeviceCtlInstall(
        targetAppURL: URL,
        device: ConnectedAppleDevice,
        stagedRomfsURL: URL?
    ) {
        let process = Process()
        let pipeOut = Pipe()
        let pipeErr = Pipe()
        process.executableURL = URL(fileURLWithPath: "/usr/bin/xcrun")
        process.arguments = ["devicectl", "device", "install", "app", "--device", device.id, targetAppURL.path, "--verbose"]
        process.standardOutput = pipeOut
        process.standardError = pipeErr

        self.currentRunningProcess = process

        var fullOutput = ""
        let lock = NSLock()

        let handleOutputData: (Data) -> Void = { [weak self] data in
            guard let self = self, !data.isEmpty, let text = String(data: data, encoding: .utf8) else { return }
            lock.lock()
            fullOutput += text
            lock.unlock()

            let lines = text.components(separatedBy: .newlines)
            for line in lines {
                let trimmed = line.trimmingCharacters(in: .whitespacesAndNewlines)
                guard !trimmed.isEmpty else { continue }

                DispatchQueue.main.async {
                    self.activeDeployment.logLines.append(trimmed)
                    if self.activeDeployment.logLines.count > 60 {
                        self.activeDeployment.logLines.removeFirst()
                    }
                    self.parseDeviceCtlLine(trimmed)
                }
            }
        }

        pipeOut.fileHandleForReading.readabilityHandler = { handle in
            handleOutputData(handle.availableData)
        }
        pipeErr.fileHandleForReading.readabilityHandler = { handle in
            handleOutputData(handle.availableData)
        }

        let appSize = fileSize(of: targetAppURL)
        let timeoutSeconds = max(180.0, (Double(appSize) / (15.0 * 1024.0 * 1024.0)) + 120.0)

        let watchdog = DispatchSource.makeTimerSource(queue: DispatchQueue.global())
        watchdog.schedule(deadline: .now() + timeoutSeconds)
        watchdog.setEventHandler { [weak process, weak self] in
            guard let proc = process, proc.isRunning else { return }
            proc.terminate()
            DispatchQueue.main.async {
                self?.failDeployment(
                    category: .deviceDisconnected,
                    title: "Tempo Limite Excedido (Watchdog)",
                    detail: "A instalação do app excedeu o tempo limite (\(Int(timeoutSeconds))s).\n1. Desbloqueie o iPhone com o código de acesso.\n2. Se solicitado, toque em 'Confiar neste Computador'.\n3. Verifique o cabo USB e tente novamente."
                )
            }
        }
        watchdog.resume()

        process.terminationHandler = { [weak self] proc in
            watchdog.cancel()
            pipeOut.fileHandleForReading.readabilityHandler = nil
            pipeErr.fileHandleForReading.readabilityHandler = nil

            let remOut = pipeOut.fileHandleForReading.readDataToEndOfFile()
            let remErr = pipeErr.fileHandleForReading.readDataToEndOfFile()
            handleOutputData(remOut)
            handleOutputData(remErr)

            lock.lock()
            let output = fullOutput
            lock.unlock()

            DispatchQueue.main.async {
                self?.handleDeviceCtlTermination(
                    status: proc.terminationStatus,
                    output: output,
                    device: device,
                    targetAppURL: targetAppURL,
                    stagedRomfsURL: stagedRomfsURL
                )
            }
        }

        do {
            try process.run()
        } catch {
            pipeOut.fileHandleForReading.readabilityHandler = nil
            pipeErr.fileHandleForReading.readabilityHandler = nil
            DispatchQueue.main.async {
                self.failDeployment(
                    category: .generic(error.localizedDescription),
                    title: "Failed to Launch devicectl",
                    detail: error.localizedDescription
                )
            }
        }
    }

    internal func parseDeviceCtlLine(_ line: String) {
        let lower = line.lowercased()

        if lower.contains("tunnel connection") {
            activeDeployment.progressFraction = max(activeDeployment.progressFraction, 0.52)
            activeDeployment.detailMessage = "USB / Network tunnel established with device..."
        } else if lower.contains("developer disk image") {
            activeDeployment.progressFraction = max(activeDeployment.progressFraction, 0.62)
            activeDeployment.detailMessage = "Developer services active on iOS..."
        } else if lower.contains("usage assertion") {
            activeDeployment.progressFraction = max(activeDeployment.progressFraction, 0.72)
            activeDeployment.detailMessage = "Transferring game package to device..."
        } else if lower.contains("staging") || lower.contains("uploading") {
            activeDeployment.progressFraction = max(activeDeployment.progressFraction, 0.80)
            activeDeployment.detailMessage = "Transferring files to device storage..."
        } else if lower.contains("install") || lower.contains("extracting") {
            activeDeployment.phase = .installing
            activeDeployment.progressFraction = max(activeDeployment.progressFraction, 0.88)
            activeDeployment.statusMessage = "Finalizing installation on iOS..."
            activeDeployment.detailMessage = "iOS is registering the app in the system..."
        }
    }

    internal func completeDeploymentSuccess(device: ConnectedAppleDevice, targetAppURL: URL) {
        stopElapsedTimer()
        currentRunningProcess = nil
        activeDeployment.isRunning = false
        activeDeployment.phase = .completed
        activeDeployment.progressFraction = 1.0
        activeDeployment.statusMessage = "Port installed successfully on \(device.name)!"
        activeDeployment.detailMessage = L10n.t("settings_modal.developer_mode_tip")
        activeDeployment.logLines.append("[SUCCESS] Installation completed successfully!")

        if let g = self.currentDeployingGame {
            IosDeploymentTracker.shared.recordDeployment(for: g, deviceName: device.name, deviceId: device.id)
        } else if let appURL = self.currentDeployingAppURL ?? Optional(targetAppURL) {
            IosDeploymentTracker.shared.recordDeployment(forGameUrl: appURL, deviceName: device.name, deviceId: device.id)
        }
        self.currentDeployingGame = nil

        let cb = completionCallback
        completionCallback = nil
        cb?(true, activeDeployment.statusMessage)
    }

    /// Checks whether romfs.img is already present in the target app's Documents folder on the device.
    /// Runs with bounded timeout (max 3.5s) to guarantee zero UI hang.
    internal func checkDeviceRomfsSize(bundleId: String, device: ConnectedAppleDevice) -> Int64? {
        guard device.isAvailable else { return nil }
        let process = Process()
        let pipe = Pipe()
        process.executableURL = URL(fileURLWithPath: "/usr/bin/xcrun")
        process.arguments = [
            "devicectl", "device", "info", "files",
            "--device", device.id,
            "--domain-type", "appDataContainer",
            "--domain-identifier", bundleId,
            "--subdirectory", "Documents",
            "--search", "romfs.img",
            "--json-output", "-"
        ]
        process.standardOutput = pipe
        process.standardError = Pipe()

        let watchdog = DispatchSource.makeTimerSource(queue: DispatchQueue.global())
        watchdog.schedule(deadline: .now() + 3.5)
        watchdog.setEventHandler { [weak process] in
            if let p = process, p.isRunning { p.terminate() }
        }

        do {
            try process.run()
            watchdog.resume()
            process.waitUntilExit()
            watchdog.cancel()

            guard process.terminationStatus == 0 else { return nil }
            let data = pipe.fileHandleForReading.readDataToEndOfFile()
            guard !data.isEmpty,
                  let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                  let result = json["result"] as? [String: Any],
                  let files = result["files"] as? [[String: Any]] else {
                return nil
            }

            for file in files {
                let name = (file["name"] as? String)?.lowercased() ?? ""
                if name == "romfs.img" {
                    if let meta = file["metadata"] as? [String: Any] {
                        if let size = meta["size"] as? Int64 {
                            return size
                        } else if let sizeNum = meta["size"] as? NSNumber {
                            return sizeNum.int64Value
                        }
                    }
                    return 1
                }
            }
        } catch {
            watchdog.cancel()
            return nil
        }
        return nil
    }

    internal func handleDeviceCtlTermination(
        status: Int32,
        output: String,
        device: ConnectedAppleDevice,
        targetAppURL: URL,
        stagedRomfsURL: URL?
    ) {
        stopElapsedTimer()
        currentRunningProcess = nil

        if status == 0 {
            activeDeployment.logLines.append("[SUCCESS] App bundle installed on \(device.name).")

            // Stage 2: Sideload romfs.img into app's Documents directory if present
            if let romfsURL = stagedRomfsURL, FileManager.default.fileExists(atPath: romfsURL.path) {
                let bundleId = extractBundleIdentifier(from: targetAppURL)
                    ?? findBundleId(for: currentDeployingGame?.titleId ?? "", gameName: currentDeployingGame?.name, on: device)
                    ?? findBundleId(for: targetAppURL.deletingPathExtension().lastPathComponent, on: device)
                    ?? "org.nxnative"

                activeDeployment.statusMessage = "Verifying game data (romfs.img)..."
                activeDeployment.detailMessage = "Checking if RomFS is already present on \(device.name)..."

                DispatchQueue.global(qos: .userInitiated).async { [weak self] in
                    guard let self = self else { return }
                    if let devRomfsSize = self.checkDeviceRomfsSize(bundleId: bundleId, device: device), devRomfsSize > 0 {
                        DispatchQueue.main.async {
                            self.activeDeployment.logLines.append("[OK] Game data (romfs.img) already verified on \(device.name) (\(self.formatByteSize(devRomfsSize))). Skipping re-transfer.")
                            self.completeDeploymentSuccess(device: device, targetAppURL: targetAppURL)
                        }
                        return
                    }

                    DispatchQueue.main.async {
                        self.executeRomfsCopy(romfsURL: romfsURL, bundleId: bundleId, device: device)
                    }
                }
                return
            }

            completeDeploymentSuccess(device: device, targetAppURL: targetAppURL)
            return
        }

        activeDeployment.isRunning = false

        // Parse Failure Category
        if output.contains("0xe8008014") || output.contains("0xe8008015") || output.contains("ApplicationVerificationFailed") || output.contains("invalid signature") || output.contains("integridade não pôde ser verificada") {
            failDeployment(
                category: .signatureVerificationFailed,
                title: "iOS Signature Verification Failed",
                detail: "iOS rejected the app because it requires a valid Apple Developer certificate or must be sideloaded via AltStore, SideStore, Sideloadly, or TrollStore. On stock iOS, ensure your Apple ID is logged into Xcode.",
                raw: output
            )
        } else if output.contains("passcodeRequired") || output.contains("locked") {
            failDeployment(
                category: .deviceLocked,
                title: "Device is Locked",
                detail: "Unlock your \(device.name) with your passcode and try again.",
                raw: output
            )
        } else if output.contains("Developer Mode") || output.contains("developerModeStatus") {
            failDeployment(
                category: .developerModeDisabled,
                title: "Developer Mode Required",
                detail: "Enable Developer Mode in Settings > Privacy & Security > Developer Mode on your device, then restart.",
                raw: output
            )
        } else if output.contains("no space") || output.contains("storage") || output.contains("disc full") {
            failDeployment(
                category: .insufficientStorage,
                title: "Insufficient Storage",
                detail: "Not enough free storage space on \(device.name) to install this game.",
                raw: output
            )
        } else if output.contains("tunnel") || output.contains("disconnected") || output.contains("offline") || output.contains("connection issue") || output.contains("not available") || output.contains("paired with another") {
            failDeployment(
                category: .deviceDisconnected,
                title: "Device Connection Issue",
                detail: "1. Unlock \(device.name) and tap 'Trust This Computer'.\n2. Verify Developer Mode is ON in Settings > Privacy & Security > Developer Mode.\n3. Reconnect the USB cable or open Xcode > Window > Devices & Simulators to renew pairing.",
                raw: output
            )
        } else {
            let summary = output.trimmingCharacters(in: .whitespacesAndNewlines)
            failDeployment(
                category: .generic(summary),
                title: "Installation Failed on \(device.name)",
                detail: summary.isEmpty ? "Unknown devicectl error." : summary,
                raw: output
            )
        }
    }

    internal func executeRomfsCopy(romfsURL: URL, bundleId: String, device: ConnectedAppleDevice) {
        startElapsedTimer()
        activeDeployment.isRunning = true
        activeDeployment.phase = .copyingRomFS
        activeDeployment.progressFraction = 0.90
        activeDeployment.statusMessage = L10n.t("settings_modal.copying_romfs_status")
        activeDeployment.detailMessage = L10n.t("settings_modal.copying_romfs_detail")
        activeDeployment.logLines.append("==> Transferring romfs.img (\(formatByteSize(fileSize(of: romfsURL)))) to Documents on \(device.name) for \(bundleId)...")

        let process = Process()
        let pipeOut = Pipe()
        let pipeErr = Pipe()
        process.executableURL = URL(fileURLWithPath: "/usr/bin/xcrun")
        process.arguments = [
            "devicectl", "device", "copy", "to",
            "--device", device.id,
            "--domain-type", "appDataContainer",
            "--domain-identifier", bundleId,
            "--source", romfsURL.path,
            "--destination", "Documents/romfs.img",
            "--verbose"
        ]
        process.standardOutput = pipeOut
        process.standardError = pipeErr
        self.currentRunningProcess = process

        var fullOutput = ""
        let lock = NSLock()

        let handleOutputData: (Data) -> Void = { [weak self] data in
            guard let self = self, !data.isEmpty, let text = String(data: data, encoding: .utf8) else { return }
            lock.lock()
            fullOutput += text
            lock.unlock()

            let lines = text.components(separatedBy: .newlines)
            for line in lines {
                let trimmed = line.trimmingCharacters(in: .whitespacesAndNewlines)
                guard !trimmed.isEmpty else { continue }
                DispatchQueue.main.async {
                    self.activeDeployment.logLines.append(trimmed)
                    if self.activeDeployment.logLines.count > 60 {
                        self.activeDeployment.logLines.removeFirst()
                    }
                }
            }
        }

        pipeOut.fileHandleForReading.readabilityHandler = { handle in handleOutputData(handle.availableData) }
        pipeErr.fileHandleForReading.readabilityHandler = { handle in handleOutputData(handle.availableData) }

        let romfsSize = fileSize(of: romfsURL)
        let romfsTimeoutSeconds = max(180.0, (Double(romfsSize) / (15.0 * 1024.0 * 1024.0)) + 120.0)

        let watchdog = DispatchSource.makeTimerSource(queue: DispatchQueue.global())
        watchdog.schedule(deadline: .now() + romfsTimeoutSeconds)
        watchdog.setEventHandler { [weak process, weak self] in
            guard let proc = process, proc.isRunning else { return }
            proc.terminate()
            DispatchQueue.main.async {
                self?.failDeployment(
                    category: .deviceDisconnected,
                    title: "Tempo Limite Excedido (Watchdog)",
                    detail: "A transferência do RomFS excedeu o tempo limite (\(Int(romfsTimeoutSeconds))s).\n1. Desbloqueie o iPhone com o código de acesso.\n2. Verifique o cabo USB e a conexão com o dispositivo."
                )
            }
        }
        watchdog.resume()

        process.terminationHandler = { [weak self] proc in
            watchdog.cancel()
            pipeOut.fileHandleForReading.readabilityHandler = nil
            pipeErr.fileHandleForReading.readabilityHandler = nil
            let remOut = pipeOut.fileHandleForReading.readDataToEndOfFile()
            let remErr = pipeErr.fileHandleForReading.readDataToEndOfFile()
            handleOutputData(remOut)
            handleOutputData(remErr)

            lock.lock()
            let output = fullOutput
            lock.unlock()

            DispatchQueue.main.async {
                guard let self = self else { return }
                self.stopElapsedTimer()
                self.currentRunningProcess = nil
                self.activeDeployment.isRunning = false

                if proc.terminationStatus == 0 {
                    self.activeDeployment.logLines.append("[SUCCESS] Game data (romfs.img) copied successfully to Documents on \(device.name)!")
                    self.completeDeploymentSuccess(device: device, targetAppURL: self.currentDeployingAppURL ?? romfsURL)
                } else {
                    // Fallback verification: check if romfs.img actually landed on the device
                    DispatchQueue.global(qos: .userInitiated).async { [weak self] in
                        guard let self = self else { return }
                        if let devRomfsSize = self.checkDeviceRomfsSize(bundleId: bundleId, device: device), devRomfsSize > 0 {
                            DispatchQueue.main.async {
                                self.activeDeployment.logLines.append("[OK] Game data (romfs.img) verified on \(device.name) (\(self.formatByteSize(devRomfsSize))). Proceeding as success.")
                                self.completeDeploymentSuccess(device: device, targetAppURL: self.currentDeployingAppURL ?? romfsURL)
                            }
                            return
                        }

                        DispatchQueue.main.async {
                            self.failDeployment(
                                category: .generic(output),
                                title: "Failed to Copy Game Data (romfs.img)",
                                detail: "Could not transfer romfs.img to \(device.name): \(output)",
                                raw: output
                            )
                        }
                    }
                }
            }
        }

        do {
            try process.run()
        } catch {
            pipeOut.fileHandleForReading.readabilityHandler = nil
            pipeErr.fileHandleForReading.readabilityHandler = nil
            DispatchQueue.main.async {
                self.failDeployment(
                    category: .generic(error.localizedDescription),
                    title: "Failed to Launch devicectl copy",
                    detail: error.localizedDescription
                )
            }
        }
    }

    internal func extractBundleIdentifier(from appURL: URL) -> String? {
        let plistURL = appURL.appendingPathComponent("Info.plist")
        guard let data = try? Data(contentsOf: plistURL),
              let plist = try? PropertyListSerialization.propertyList(from: data, options: [], format: nil) as? [String: Any],
              let bid = plist["CFBundleIdentifier"] as? String else {
            return nil
        }
        return bid
    }

    internal func fileSize(of url: URL) -> Int64 {
        let values = try? url.resourceValues(forKeys: [.fileSizeKey])
        return Int64(values?.fileSize ?? 0)
    }

    internal func failDeployment(category: DeploymentErrorCategory, title: String, detail: String, raw: String? = nil) {
        stopElapsedTimer()
        currentRunningProcess = nil
        activeDeployment.isRunning = false
        activeDeployment.phase = .failed
        activeDeployment.errorCategory = category
        activeDeployment.statusMessage = title
        activeDeployment.detailMessage = detail
        activeDeployment.rawError = raw
        activeDeployment.logLines.append("[ERROR] \(title): \(detail)")

        let cb = completionCallback
        completionCallback = nil
        cb?(false, title)
    }

    // MARK: - Timer Management
    internal func startElapsedTimer() {
        stopElapsedTimer()
        elapsedTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            DispatchQueue.main.async {
                guard let self = self, self.activeDeployment.isRunning else { return }
                self.activeDeployment.elapsedSeconds += 1
            }
        }
    }

    internal func stopElapsedTimer() {
        elapsedTimer?.invalidate()
        elapsedTimer = nil
    }

    // MARK: - Utilities
    internal func formatByteSize(_ bytes: Int64) -> String {
        let formatter = ByteCountFormatter()
        formatter.allowedUnits = [.useGB, .useMB]
        formatter.countStyle = .file
        return formatter.string(fromByteCount: bytes)
    }
}
