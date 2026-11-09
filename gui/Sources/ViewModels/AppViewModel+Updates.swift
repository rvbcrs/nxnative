import Foundation
import AppKit
import SwiftUI

extension AppViewModel {
    // MARK: - GitLab Updates & Auto-Installer
    public func checkForUpdates(showModalIfAvailable: Bool = false, force: Bool = false) {
        guard isNxnativeValid, !nxnativePath.isEmpty else { return }
        isCheckingUpdate = true
        updateChecker.checkForUpdates(nxnativePath: nxnativePath, force: force) { [weak self] info in
            guard let self = self else { return }
            self.isCheckingUpdate = false
            self.updateInfo = info
            
            if let info = info, info.hasUpdate {
                if showModalIfAvailable && !self.isBuilding {
                    DispatchQueue.main.async {
                        self.showUpdateSheet = true
                    }
                }
            }
        }
    }
    
    /// Triggered from the macOS Menu Bar ("Check for Updates...") or Settings tab:
    /// Opens the Update modal, checks GitLab (rennan-group2/nxnative_Launcher), and if a new version is found, downloads & installs it automatically.
    public func openUpdateCheckerAndAutoInstall() {
        showUpdateSheet = true
        updateErrorBanner = nil
        updateSuccessBanner = nil
        updateCompletedReadyToRelaunch = false
        
        guard !isBuilding else {
            let msg = tr("build.update_locked_during_build")
            updateErrorBanner = msg
            logs.append(LogEntry(level: .warning, message: "[Update] \(msg)"))
            return
        }
        
        guard isNxnativeValid, !nxnativePath.isEmpty else {
            updateErrorBanner = "Local repository path not configured."
            return
        }
        
        isCheckingUpdate = true
        updateChecker.checkForUpdates(nxnativePath: nxnativePath, force: true) { [weak self] info in
            guard let self = self else { return }
            self.isCheckingUpdate = false
            self.updateInfo = info
        }
    }
    
    public func applyUpdate(autoRelaunch: Bool = false) {
        guard !isBuilding else {
            let msg = tr("build.update_locked_during_build")
            self.updateErrorBanner = msg
            self.logs.append(LogEntry(level: .warning, message: "[Update] \(msg)"))
            return
        }
        guard isNxnativeValid, !nxnativePath.isEmpty else { return }
        isApplyingUpdate = true
        updateProgressFraction = 0.08
        updateStatusText = "Preparing update..."
        updateErrorBanner = nil
        updateSuccessBanner = nil
        updateCompletedReadyToRelaunch = false
        updateInstallLogs.removeAll()
        
        updateChecker.applyUpdate(
            nxnativePath: nxnativePath,
            rebuildLauncher: true,
            progressHandler: { [weak self] line in
                guard let self = self else { return }
                self.updateInstallLogs.append(line)
                
                let lower = line.lowercased()
                if lower.contains("preparing") {
                    self.updateProgressFraction = max(self.updateProgressFraction, 0.15)
                    self.updateStatusText = "Preparing repository..."
                } else if lower.contains("downloading") || lower.contains("fetch") {
                    self.updateProgressFraction = max(self.updateProgressFraction, 0.35)
                    self.updateStatusText = "Downloading latest version..."
                } else if lower.contains("merging") || lower.contains("fast-forward") {
                    self.updateProgressFraction = max(self.updateProgressFraction, 0.55)
                    self.updateStatusText = "Merging update files..."
                } else if lower.contains("patches") {
                    self.updateProgressFraction = max(self.updateProgressFraction, 0.70)
                    self.updateStatusText = "Applying engine patches..."
                } else if lower.contains("compiling") || lower.contains("build_gui") || lower.contains("compilando") {
                    self.updateProgressFraction = max(self.updateProgressFraction, 0.85)
                    self.updateStatusText = "Compiling NxNative Launcher..."
                } else if lower.contains("sucesso") || lower.contains("updated & installed") {
                    self.updateProgressFraction = 1.0
                    self.updateStatusText = "Update complete!"
                }
            },
            completion: { [weak self] success, message in
                guard let self = self else { return }
                self.isApplyingUpdate = false
                if success {
                    self.updateProgressFraction = 1.0
                    self.updateStatusText = "Update complete!"
                    self.updateSuccessBanner = message
                    self.updateErrorBanner = nil
                    self.updateCompletedReadyToRelaunch = true
                    self.checkForUpdates()
                    self.refreshEnginePatches()
                    self.refreshPrerequisites()
                    self.logs.append(LogEntry(level: .success, message: message))
                    
                    if autoRelaunch {
                        self.updateInstallLogs.append("==> Automatic update finished! Relaunching NxNative Launcher in 2 seconds...")
                        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) { [weak self] in
                            self?.relaunchUpdatedLauncher()
                        }
                    }
                } else {
                    self.updateErrorBanner = message
                    self.logs.append(LogEntry(level: .error, message: message))
                }
            }
        )
    }
    
    public func relaunchUpdatedLauncher() {
        updateChecker.relaunchLauncher(nxnativePath: nxnativePath)
    }
    
    /// Syncs upstream engine updates from seedds/nxnative (GitHub) into the local repository
    public func syncUpstreamEngine() {
        guard !isBuilding else {
            let msg = tr("build.update_locked_during_build")
            self.updateErrorBanner = msg
            self.logs.append(LogEntry(level: .warning, message: "[Sync] \(msg)"))
            return
        }
        guard isNxnativeValid, !nxnativePath.isEmpty else { return }
        isSyncingUpstream = true
        updateErrorBanner = nil
        updateSuccessBanner = nil
        
        updateChecker.syncUpstream(
            nxnativePath: nxnativePath,
            rebuildLauncher: true,
            progressHandler: { [weak self] line in
                self?.updateInstallLogs.append(line)
                self?.logs.append(LogEntry(level: .info, message: line))
            },
            completion: { [weak self] success, message in
                guard let self = self else { return }
                self.isSyncingUpstream = false
                if success {
                    self.updateSuccessBanner = message
                    self.checkForUpdates()
                    self.refreshEnginePatches()
                    self.refreshPrerequisites()
                    self.logs.append(LogEntry(level: .success, message: message))
                } else {
                    self.updateErrorBanner = message
                    self.logs.append(LogEntry(level: .error, message: message))
                }
            }
        )
    }
    
    // MARK: - Delegate Implementations
    public func installerDidProduceOutput(_ line: String) {
        installerLogs.append(line)
    }
    
    public func installerDidStartItem(_ name: String) {
        installerCurrentItem = name
    }
    
    public func installerDidFinishItem(_ name: String, success: Bool) {}
    
    public func installerDidCompleteAll(allSuccess: Bool) {
        installerCurrentItem = nil
    }
    
    public func updateCheckerDidFindUpdate(_ info: UpdateInfo) {
        if isBuilding {
            self.logs.append(LogEntry(level: .info, message: "nxnative update available: \(info.commitMessages.count) new commits (update deferred until current build finishes)."))
        } else {
            self.logs.append(LogEntry(level: .info, message: "nxnative update available: \(info.commitMessages.count) new commits."))
        }
    }
    
    public func updateCheckerDidProduceLog(_ message: String) {
        self.logs.append(LogEntry(level: .info, message: message))
    }
}
