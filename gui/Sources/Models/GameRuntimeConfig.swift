import Foundation

public struct GameRuntimeConfig: Codable, Equatable {
    public var enable60FPS: Bool
    public var enableMetalHUD: Bool
    public var isDockedMode: Bool // true = Docked (1080p), false = Handheld (720p)
    public var renderScale: Double // 0.5 to 1.0
    public var enableMetalFXUpscale: Bool // true = MetalFX, false = off
    public var enableGameMode: Bool // true = Full Screen (macOS Game Mode ON), false = Windowed
    public var enableGamepadProfile: Bool // true = Apply custom gamepad profile remapping, false = Native 1:1 controller input
    public var controllerProfileId: String? // nil = Global Active Profile; UUID string = Pinned Profile
    public var playerProfileIds: [String: String]? // [PlayerSlot: ProfileUUID] (ex: "0": "...", "1": "...")
    
    // Zelda OoT Enhanced Mode optimizations
    public var ootUpscalerMode: String // "off" = Ultra Boost (Bypass NDSR + AMD CAS), "metalfx" = MetalFX, "game" = Original NDSR
    public var ootSharpen: Double // 0.0 to 1.0 (default 0.35)
    public var ootFixedResolution: Bool // default true (lock internal render scale to 100% native)
    public var ootFixedScale: Double // default 1.0
    public var ootMicrophone: Bool // default true (microphone audio support)
    
    public init(
        enable60FPS: Bool = true,
        enableMetalHUD: Bool = false,
        isDockedMode: Bool = true,
        renderScale: Double = 1.0,
        enableMetalFXUpscale: Bool = false,
        enableGameMode: Bool = true,
        enableGamepadProfile: Bool = true,
        controllerProfileId: String? = nil,
        playerProfileIds: [String: String]? = nil,
        ootUpscalerMode: String = "off",
        ootSharpen: Double = 0.35,
        ootFixedResolution: Bool = true,
        ootFixedScale: Double = 1.0,
        ootMicrophone: Bool = true
    ) {
        self.enable60FPS = enable60FPS
        self.enableMetalHUD = enableMetalHUD
        self.isDockedMode = isDockedMode
        self.renderScale = renderScale
        self.enableMetalFXUpscale = enableMetalFXUpscale
        self.enableGameMode = enableGameMode
        self.enableGamepadProfile = enableGamepadProfile
        self.controllerProfileId = controllerProfileId
        self.playerProfileIds = playerProfileIds
        self.ootUpscalerMode = ootUpscalerMode
        self.ootSharpen = ootSharpen
        self.ootFixedResolution = ootFixedResolution
        self.ootFixedScale = ootFixedScale
        self.ootMicrophone = ootMicrophone
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.enable60FPS = try container.decodeIfPresent(Bool.self, forKey: .enable60FPS) ?? true
        self.enableMetalHUD = try container.decodeIfPresent(Bool.self, forKey: .enableMetalHUD) ?? false
        self.isDockedMode = try container.decodeIfPresent(Bool.self, forKey: .isDockedMode) ?? true
        self.renderScale = try container.decodeIfPresent(Double.self, forKey: .renderScale) ?? 1.0
        self.enableMetalFXUpscale = try container.decodeIfPresent(Bool.self, forKey: .enableMetalFXUpscale) ?? false
        self.enableGameMode = try container.decodeIfPresent(Bool.self, forKey: .enableGameMode) ?? true
        self.enableGamepadProfile = try container.decodeIfPresent(Bool.self, forKey: .enableGamepadProfile) ?? true
        self.controllerProfileId = try container.decodeIfPresent(String.self, forKey: .controllerProfileId)
        self.playerProfileIds = try container.decodeIfPresent([String: String].self, forKey: .playerProfileIds)
        self.ootUpscalerMode = try container.decodeIfPresent(String.self, forKey: .ootUpscalerMode) ?? "off"
        self.ootSharpen = try container.decodeIfPresent(Double.self, forKey: .ootSharpen) ?? 0.35
        self.ootFixedResolution = try container.decodeIfPresent(Bool.self, forKey: .ootFixedResolution) ?? true
        self.ootFixedScale = try container.decodeIfPresent(Double.self, forKey: .ootFixedScale) ?? 1.0
        self.ootMicrophone = try container.decodeIfPresent(Bool.self, forKey: .ootMicrophone) ?? true
    }
    
    public func toEnvironmentDict(for game: PortedGame? = nil, savePath: String? = nil) -> [String: String] {
        let posixLocale = Locale(identifier: "en_US_POSIX")
        var dict: [String: String] = [
            "DM_FPS_TARGET": enable60FPS ? "60" : "30",
            "DM_METAL_HUD": enableMetalHUD ? "1" : "0",
            "DM_OPMODE": isDockedMode ? "1" : "0",
            "DM_RENDER_SCALE": String(format: "%.2f", locale: posixLocale, renderScale),
            "DM_PRESENT_UPSCALE": enableMetalFXUpscale ? "metalfx" : "off",
            "DM_FULLSCREEN": enableGameMode ? "1" : "0",
            "DM_ENABLE_GAMEPAD_PROFILE": enableGamepadProfile ? "1" : "0",
            "DM_DISABLE_GAMEPAD_REMAP": enableGamepadProfile ? "0" : "1",
            "DM_LAUNCHER": "0"
        ]
        if let sp = savePath, !sp.isEmpty {
            dict["DM_SAVE"] = sp
        }
        
        let resolvedTitleId = (game?.titleId?.isEmpty == false) ? game?.titleId : (game != nil ? CompatibilityService.shared.findTitleId(forGameTitle: game!.name) : nil)
        let isOot = resolvedTitleId?.uppercased() == "0400486024DEC000" || (game?.name.localizedCaseInsensitiveContains("Ocarina of Time") == true)
        if isOot {
            dict["DM_UPSCALER"] = ootUpscalerMode
            dict["DM_SHARPEN"] = String(format: "%.2f", locale: posixLocale, ootSharpen)
            dict["DM_FIXED_RESOLUTION"] = ootFixedResolution ? "1" : "0"
            dict["DM_FIXED_SCALE"] = String(format: "%.2f", locale: posixLocale, ootFixedScale)
            dict["DM_MIC"] = ootMicrophone ? "1" : "0"
            dict["DM_NVN_COND_CONSERVATIVE"] = "1"
            dict["DM_TEX_RELEASE"] = "1"
            dict["DM_FPS_HOLD"] = "off"
            dict["DM_THERMAL_CAP"] = "0"
        }
        return dict
    }
    
    public func envFileContent() -> String {
        let posixLocale = Locale(identifier: "en_US_POSIX")
        var text = """
        # nxnative runtime configuration
        DM_FPS_TARGET=\(enable60FPS ? "60" : "30")
        DM_METAL_HUD=\(enableMetalHUD ? "1" : "0")
        DM_OPMODE=\(isDockedMode ? "1" : "0")
        DM_RENDER_SCALE=\(String(format: "%.2f", locale: posixLocale, renderScale))
        DM_PRESENT_UPSCALE=\(enableMetalFXUpscale ? "metalfx" : "off")
        DM_FULLSCREEN=\(enableGameMode ? "1" : "0")
        DM_ENABLE_GAMEPAD_PROFILE=\(enableGamepadProfile ? "1" : "0")
        DM_DISABLE_GAMEPAD_REMAP=\(enableGamepadProfile ? "0" : "1")
        DM_LAUNCHER=0
        """
        if let pid = controllerProfileId, !pid.isEmpty {
            text += "\nDM_CONTROLLER_PROFILE_ID=\(pid)"
        }
        return text
    }
    
    public static func defaultOotConfig() -> GameRuntimeConfig {
        return GameRuntimeConfig(
            enable60FPS: true,
            enableMetalHUD: false,
            isDockedMode: false, // Handheld portable 720p
            renderScale: 1.0,
            enableMetalFXUpscale: false,
            enableGameMode: true, // Game Mode on (fullscreen)
            enableGamepadProfile: true,
            controllerProfileId: nil,
            playerProfileIds: nil,
            ootUpscalerMode: "off", // Ultra Boost (Bypass NDSR + AMD FidelityFX CAS 35%)
            ootSharpen: 0.35, // 35% CAS Sharpening
            ootFixedResolution: false, // Fixed native resolution toggle off
            ootFixedScale: 1.0,
            ootMicrophone: true // Microphone support (ocarina on)
        )
    }
    
    public static func isOotGame(_ game: PortedGame) -> Bool {
        let resolvedTitleId = (game.titleId?.isEmpty == false) ? game.titleId : CompatibilityService.shared.findTitleId(forGameTitle: game.name)
        if resolvedTitleId?.uppercased() == "0400486024DEC000" { return true }
        if game.name.localizedCaseInsensitiveContains("Ocarina") { return true }
        if let bid = game.bundleId, bid.localizedCaseInsensitiveContains("0400486024dec000") { return true }
        if LibraryScanner.shared.isOcarinaOfTime(at: game.url) { return true }
        return false
    }

    public static func storageKey(for game: PortedGame) -> String {
        return "NXNative_GameConfig_" + game.uniqueKey
    }
    
    public static func load(for game: PortedGame) -> GameRuntimeConfig {
        let key = storageKey(for: game)
        let isOot = isOotGame(game)
        
        let migrationKey = "nxnative_oot_v201_defaults_applied_" + game.uniqueKey
        if isOot && !UserDefaults.standard.bool(forKey: migrationKey) {
            UserDefaults.standard.set(true, forKey: migrationKey)
            let defOot = defaultOotConfig()
            defOot.save(for: game)
            return defOot
        }

        if let data = UserDefaults.standard.data(forKey: key),
           let config = try? JSONDecoder().decode(GameRuntimeConfig.self, from: data) {
            return config
        }
        
        // Also check if an existing env.txt exists in Application Support or bundle
        if let titleId = game.titleId, !titleId.isEmpty {
            let appSup = FileManager.default.homeDirectoryForCurrentUser
                .appendingPathComponent("Library/Application Support/nxnative")
                .appendingPathComponent(titleId)
                .appendingPathComponent("env.txt")
            if let content = try? String(contentsOf: appSup, encoding: .utf8) {
                return parseEnvContent(content, isOot: isOot)
            }
        }
        
        let bundleEnv = game.url.appendingPathComponent("Contents/Resources/dm/env.txt")
        if let content = try? String(contentsOf: bundleEnv, encoding: .utf8) {
            return parseEnvContent(content, isOot: isOot)
        }
        
        if isOot {
            let defOot = defaultOotConfig()
            defOot.save(for: game)
            return defOot
        }
        
        return GameRuntimeConfig()
    }
    
    public func save(for game: PortedGame) {
        let key = GameRuntimeConfig.storageKey(for: game)
        if let data = try? JSONEncoder().encode(self) {
            UserDefaults.standard.set(data, forKey: key)
        }
        
        applyToDisk(for: game)
    }
    
    public func applyToDisk(for game: PortedGame) {
        let fm = FileManager.default
        
        // 1. Write to ~/Library/Application Support/nxnative/<titleId>/env.txt (both cases to avoid mismatch)
        let resolvedTitleId = (game.titleId?.isEmpty == false) ? game.titleId : CompatibilityService.shared.findTitleId(forGameTitle: game.name)
        let isOot = resolvedTitleId?.uppercased() == "0400486024DEC000" || game.name.localizedCaseInsensitiveContains("Ocarina of Time")
        if let titleId = resolvedTitleId, !titleId.isEmpty {
            let ids = Set([titleId, titleId.uppercased(), titleId.lowercased()])
            for tid in ids {
                let appSupDir = fm.homeDirectoryForCurrentUser
                    .appendingPathComponent("Library/Application Support/nxnative")
                    .appendingPathComponent(tid)
                try? fm.createDirectory(at: appSupDir, withIntermediateDirectories: true)
                let envFile = appSupDir.appendingPathComponent("env.txt")
                let existing = try? String(contentsOf: envFile, encoding: .utf8)
                let content = mergedEnvContent(existing: existing, isOot: isOot)
                try? content.write(to: envFile, atomically: true, encoding: .utf8)
            }
        }
        
        // 2. Also write to <Game.app>/Contents/Resources/dm/env.txt
        let dmDir = game.url.appendingPathComponent("Contents/Resources/dm")
        if fm.fileExists(atPath: dmDir.path) {
            let bundleEnv = dmDir.appendingPathComponent("env.txt")
            let existing = try? String(contentsOf: bundleEnv, encoding: .utf8)
            let content = mergedEnvContent(existing: existing, isOot: isOot)
            try? content.write(to: bundleEnv, atomically: true, encoding: .utf8)
        }
        
        // 3. Export resolved controller/keyboard mapping to the game bundle
        InputProfileManager.shared.exportMapping(for: game, config: self)
    }

    private func mergedEnvContent(existing: String?, isOot: Bool = false) -> String {
        let baseManagedKeys = ["DM_FPS_TARGET", "DM_METAL_HUD", "DM_OPMODE", "DM_RENDER_SCALE", "DM_PRESENT_UPSCALE", "DM_FULLSCREEN", "DM_ENABLE_GAMEPAD_PROFILE", "DM_DISABLE_GAMEPAD_REMAP", "DM_LAUNCHER", "DM_CONTROLLER_PROFILE_ID"]
        let ootManagedKeys = ["DM_UPSCALER", "DM_SHARPEN", "DM_FIXED_RESOLUTION", "DM_FIXED_SCALE", "DM_MIC", "DM_NVN_COND_CONSERVATIVE", "DM_TEX_RELEASE", "DM_FPS_HOLD", "DM_THERMAL_CAP"]
        let managedKeys = isOot ? (baseManagedKeys + ootManagedKeys) : baseManagedKeys
        var preservedLines: [String] = []
        if let existing = existing {
            for line in existing.components(separatedBy: .newlines) {
                let trimmed = line.trimmingCharacters(in: .whitespaces)
                if trimmed.isEmpty || trimmed.hasPrefix("#") {
                    continue
                }
                let isManaged = managedKeys.contains { k in
                    trimmed.hasPrefix("\(k)=")
                }
                if !isManaged {
                    preservedLines.append(trimmed)
                }
            }
        }
        let posixLocale = Locale(identifier: "en_US_POSIX")
        var outputLines = envFileContent().components(separatedBy: .newlines).filter { !$0.trimmingCharacters(in: .whitespaces).isEmpty }
        if isOot {
            outputLines.append("DM_UPSCALER=\(ootUpscalerMode)")
            outputLines.append("DM_SHARPEN=\(String(format: "%.2f", locale: posixLocale, ootSharpen))")
            outputLines.append("DM_FIXED_RESOLUTION=\(ootFixedResolution ? "1" : "0")")
            outputLines.append("DM_FIXED_SCALE=\(String(format: "%.2f", locale: posixLocale, ootFixedScale))")
            outputLines.append("DM_MIC=\(ootMicrophone ? "1" : "0")")
            outputLines.append("DM_NVN_COND_CONSERVATIVE=1")
            outputLines.append("DM_TEX_RELEASE=1")
            outputLines.append("DM_FPS_HOLD=off")
            outputLines.append("DM_THERMAL_CAP=0")
        }
        for preserved in preservedLines {
            outputLines.append(preserved)
        }
        return outputLines.joined(separator: "\n") + "\n"
    }
    
    private static func parseEnvContent(_ text: String, isOot: Bool = false) -> GameRuntimeConfig {
        var config = isOot ? defaultOotConfig() : GameRuntimeConfig()
        let lines = text.components(separatedBy: .newlines)
        for line in lines {
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            if trimmed.hasPrefix("#") || !trimmed.contains("=") { continue }
            let parts = trimmed.split(separator: "=", maxSplits: 1).map(String.init)
            guard parts.count == 2 else { continue }
            let key = parts[0].trimmingCharacters(in: .whitespaces)
            let val = parts[1].trimmingCharacters(in: .whitespaces)
            
            switch key {
            case "DM_FPS_TARGET":
                config.enable60FPS = (val == "60")
            case "DM_METAL_HUD":
                config.enableMetalHUD = (val == "1")
            case "DM_OPMODE":
                config.isDockedMode = (val != "0")
            case "DM_RENDER_SCALE":
                if let scale = Double(val), scale >= 0.5 && scale <= 1.0 {
                    config.renderScale = scale
                }
            case "DM_PRESENT_UPSCALE":
                config.enableMetalFXUpscale = (val.lowercased() == "metalfx" || val == "1")
            case "DM_FULLSCREEN":
                config.enableGameMode = (val != "0")
            case "DM_ENABLE_GAMEPAD_PROFILE":
                config.enableGamepadProfile = (val != "0")
            case "DM_DISABLE_GAMEPAD_REMAP":
                config.enableGamepadProfile = (val != "1")
            case "DM_CONTROLLER_PROFILE_ID":
                config.controllerProfileId = val.isEmpty ? nil : val
            case "DM_UPSCALER":
                config.ootUpscalerMode = val.lowercased()
            case "DM_SHARPEN":
                if let s = Double(val), s >= 0.0 && s <= 1.0 {
                    config.ootSharpen = s
                }
            case "DM_FIXED_RESOLUTION":
                config.ootFixedResolution = (val == "1")
            case "DM_FIXED_SCALE":
                if let s = Double(val), s >= 0.5 && s <= 1.0 {
                    config.ootFixedScale = s
                }
            case "DM_MIC":
                config.ootMicrophone = (val == "1")
            default:
                break
            }
        }
        return config
    }
}
