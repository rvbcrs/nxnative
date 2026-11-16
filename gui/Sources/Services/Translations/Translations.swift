import Foundation

public enum Translations {
    private static let cacheLock = NSLock()
    private static var cachedLanguage: AppLanguage? = nil
    private static var cachedDictionary: [String: String]? = nil

    public static func dictionary(for language: AppLanguage) -> [String: String] {
        let resolved: AppLanguage = (language == .system) ? AppLanguage.resolve() : language
        cacheLock.lock()
        if cachedLanguage == resolved, let existing = cachedDictionary {
            cacheLock.unlock()
            return existing
        }
        cacheLock.unlock()

        let built: [String: String]
        if resolved == .en {
            built = buildDictionary(for: .en)
                .merging(provisioningTranslations(for: .en)) { _, new in new }
                .merging(onboardingTranslations(for: .en)) { _, new in new }
                .merging(uiFixTranslations(for: .en)) { _, new in new }
                .merging(hoverFixTranslations(for: .en)) { _, new in new }
                .merging(comprehensiveAdditionsTranslations(for: .en)) { _, new in new }
                .merging(releaseNotesTranslations(for: .en)) { _, new in new }
        } else {
            built = buildDictionary(for: resolved)
                .merging(provisioningTranslations(for: .en)) { _, new in new }
                .merging(onboardingTranslations(for: .en)) { _, new in new }
                .merging(uiFixTranslations(for: .en)) { _, new in new }
                .merging(hoverFixTranslations(for: .en)) { _, new in new }
                .merging(comprehensiveAdditionsTranslations(for: .en)) { _, new in new }
                .merging(releaseNotesTranslations(for: .en)) { _, new in new }
                .merging(provisioningTranslations(for: resolved)) { _, new in new }
                .merging(onboardingTranslations(for: resolved)) { _, new in new }
                .merging(uiFixTranslations(for: resolved)) { _, new in new }
                .merging(hoverFixTranslations(for: resolved)) { _, new in new }
                .merging(comprehensiveAdditionsTranslations(for: resolved)) { _, new in new }
                .merging(releaseNotesTranslations(for: resolved)) { _, new in new }
        }
        cacheLock.lock()
        cachedLanguage = resolved
        cachedDictionary = built
        cacheLock.unlock()
        return built
    }

    private static func buildDictionary(for language: AppLanguage) -> [String: String] {
        switch language {
        case .system:
            return buildDictionary(for: AppLanguage.resolve())
        case .en:
            return baseEnglish
        case .ptBR:
            return baseEnglish
                .merging(portuguese) { _, new in new }
                .merging(controllerProfilePtBR) { _, new in new }
                .merging(wizardGamerPtBR) { _, new in new }
                .merging(portugueseAdditions) { _, new in new }
                .merging(nxnLauncherPtBR) { _, new in new }
                .merging(updatesPtBR) { _, new in new }
                .merging(libraryTabsPtBR) { _, new in new }
        case .ptPT:
            return baseEnglish
                .merging(portuguese) { _, new in new }
                .merging(portugueseAdditions) { _, new in new }
                .merging(nxnLauncherPtBR) { _, new in new }
                .merging(updatesPtBR) { _, new in new }
                .merging(libraryTabsPtBR) { _, new in new }
                .merging(portuguesePortugal) { _, new in new }
                .merging(controllerProfilePtPT) { _, new in new }
                .merging(wizardGamerPtBR) { _, new in new }
                .merging(portuguesePortugalAdditions) { _, new in new }
                .merging(nxnLauncherPtPT) { _, new in new }
                .merging(updatesPtPT) { _, new in new }
                .merging(libraryTabsPtPT) { _, new in new }
        case .es:
            return baseEnglish
                .merging(spanish) { _, new in new }
                .merging(spanishAdditions) { _, new in new }
                .merging(nxnLauncherEs) { _, new in new }
                .merging(updatesEs) { _, new in new }
                .merging(libraryTabsEs) { _, new in new }
        case .de:
            return baseEnglish
                .merging(german) { _, new in new }
                .merging(germanAdditions) { _, new in new }
                .merging(nxnLauncherDe) { _, new in new }
                .merging(updatesDe) { _, new in new }
                .merging(libraryTabsDe) { _, new in new }
        case .fr:
            return baseEnglish
                .merging(french) { _, new in new }
                .merging(frenchAdditions) { _, new in new }
                .merging(nxnLauncherFr) { _, new in new }
                .merging(updatesFr) { _, new in new }
                .merging(libraryTabsFr) { _, new in new }
        case .it:
            return baseEnglish
                .merging(italian) { _, new in new }
                .merging(italianAdditions) { _, new in new }
                .merging(nxnLauncherIt) { _, new in new }
                .merging(updatesIt) { _, new in new }
                .merging(libraryTabsIt) { _, new in new }
        case .ja:
            return baseEnglish
                .merging(japanese) { _, new in new }
                .merging(japaneseAdditions) { _, new in new }
                .merging(nxnLauncherJa) { _, new in new }
                .merging(updatesJa) { _, new in new }
                .merging(libraryTabsJa) { _, new in new }
        case .ko:
            return baseEnglish
                .merging(korean) { _, new in new }
                .merging(koreanAdditions) { _, new in new }
                .merging(nxnLauncherKo) { _, new in new }
                .merging(updatesKo) { _, new in new }
                .merging(libraryTabsKo) { _, new in new }
        case .pl:
            return baseEnglish
                .merging(polish) { _, new in new }
                .merging(polishAdditions) { _, new in new }
                .merging(nxnLauncherPl) { _, new in new }
                .merging(updatesPl) { _, new in new }
                .merging(libraryTabsPl) { _, new in new }
        case .ru:
            return baseEnglish
                .merging(russian) { _, new in new }
                .merging(russianAdditions) { _, new in new }
                .merging(nxnLauncherRu) { _, new in new }
                .merging(updatesRu) { _, new in new }
                .merging(libraryTabsRu) { _, new in new }
        case .sv:
            return baseEnglish
                .merging(swedish) { _, new in new }
                .merging(swedishAdditions) { _, new in new }
                .merging(nxnLauncherSv) { _, new in new }
                .merging(updatesSv) { _, new in new }
                .merging(libraryTabsSv) { _, new in new }
        case .zhHans:
            return baseEnglish
                .merging(chineseSimplified) { _, new in new }
                .merging(chineseSimplifiedAdditions) { _, new in new }
                .merging(nxnLauncherZhHans) { _, new in new }
                .merging(updatesZhHans) { _, new in new }
                .merging(libraryTabsZhHans) { _, new in new }
        case .zhHant:
            return baseEnglish
                .merging(chineseTraditional) { _, new in new }
                .merging(chineseTraditionalAdditions) { _, new in new }
                .merging(nxnLauncherZhHant) { _, new in new }
                .merging(updatesZhHant) { _, new in new }
                .merging(libraryTabsZhHant) { _, new in new }
        }
    }

    private static var baseEnglish: [String: String] {
        english
            .merging(controllerProfileEn) { _, new in new }
            .merging(wizardGamerEn) { _, new in new }
            .merging(englishAdditions) { _, new in new }
            .merging(nxnLauncherEn) { _, new in new }
            .merging(updatesEn) { _, new in new }
            .merging(libraryTabsEn) { _, new in new }
    }

    private static let wizardGamerEn: [String: String] = [
        "build.step_1_gamer": "Select Game",
        "build.step_2_gamer": "Where to Play",
        "build.step_3_gamer": "Ready to Play",
        "build.dropzone_gamer_title": "Drop your Switch game here",
        "build.dropzone_gamer_sub": "Supports .nsp, .xci, .nup, .zip files or folders",
        "build.platform_mac_title": "Mac (This Computer)",
        "build.platform_mac_desc": "Play directly on your Mac with controller or keyboard, high resolution, and up to 60 FPS.",
        "build.platform_ios_title": "iPhone & iPad",
        "build.platform_ios_desc": "Creates a package ready to install on your mobile device via AirDrop, AltStore, or TrollStore.",
        "build.celebration_title": "Game Ported Successfully!",
        "build.celebration_desc": "Your game is ready. Connect your controller and have fun!",
        "build.play_now": "Play Now",
        "build.show_in_finder": "Show in Finder",
        "build.view_in_library": "View in Library",
        "build.port_another": "Port Another Game",
        "build.dev_mode_title": "Developer Mode",
        "build.dev_mode_desc": "Enable advanced compilation options, live terminal drawer, and detailed system diagnostics.",
        "build.show_tech_logs": "Show technical details",
        "build.hide_tech_logs": "Hide technical details",
        "build.env_ready_pill": "Environment Ready",
        "build.game_ready_badge": "Ready for your Mac",
        "build.storage_clear_badge": "%@ available",
        "build.back_to_select": "Back to Selection",
        "build.port_game_now": "Port Game Now"
    ]

    private static let wizardGamerPtBR: [String: String] = [
        "build.step_1_gamer": "Escolher Jogo",
        "build.step_2_gamer": "Onde Jogar",
        "build.step_3_gamer": "Pronto para Jogar",
        "build.dropzone_gamer_title": "Arraste seu jogo do Switch aqui",
        "build.dropzone_gamer_sub": "Compatível com arquivos .nsp, .xci, .nup, .zip ou pastas",
        "build.platform_mac_title": "Mac (Este Computador)",
        "build.platform_mac_desc": "Jogue diretamente no seu Mac com controle ou teclado, alta resolução e até 60 FPS.",
        "build.platform_ios_title": "iPhone e iPad",
        "build.platform_ios_desc": "Cria o pacote pronto para instalar no seu aparelho via AirDrop, AltStore ou TrollStore.",
        "build.celebration_title": "Jogo Portado com Sucesso!",
        "build.celebration_desc": "Seu jogo já está pronto para rodar. Conecte seu controle e aproveite!",
        "build.play_now": "Jogar Agora",
        "build.show_in_finder": "Mostrar no Finder",
        "build.view_in_library": "Ver na Biblioteca",
        "build.port_another": "Portar Outro Jogo",
        "build.dev_mode_title": "Modo Desenvolvedor",
        "build.dev_mode_desc": "Habilita opções avançadas de compilação, terminal ao vivo e diagnósticos detalhados.",
        "build.show_tech_logs": "Ver detalhes técnicos",
        "build.hide_tech_logs": "Ocultar detalhes técnicos",
        "build.env_ready_pill": "Ambiente Pronto",
        "build.game_ready_badge": "Pronto para o seu Mac",
        "build.storage_clear_badge": "%@ disponíveis",
        "build.back_to_select": "Voltar à Seleção",
        "build.port_game_now": "Portar Jogo Agora"
    ]

    private static let controllerProfileEn: [String: String] = [
        "settings_modal.controller_profile_title": "Gamepad Profile & Remapping",
        "settings_modal.controller_profile_desc": "Choose a specific controller profile for this game, or follow the global profile.",
        "settings_modal.controller_profile_global": "Global Default (%@)",
        "settings_modal.gamepad_profile_enabled": "Gamepad Profile Remapping Active",
        "settings_modal.gamepad_profile_disabled": "Native Controller Input (Remapping Disabled)",
        "settings_modal.gamepad_profile_desc_on": "Applies custom button mappings, curves, and selected profiles to this game.",
        "settings_modal.gamepad_profile_desc_off": "Passes raw 1:1 controller signals to prevent conflicts with in-game button mapping.",
        "settings_modal.gamepad_profile_native_notice": "Native Controller Input: Auto-remapping is bypassed to prevent conflicts with in-game button mapping.",
        "settings_modal.background_section_title": "Background Wallpaper (16:9)",
        "settings_modal.background_custom_active": "Custom Background Active",
        "settings_modal.background_auto_active": "Default / Automatic Background",
        "settings_modal.background_custom_desc": "Custom widescreen wallpaper active for this game.",
        "settings_modal.background_auto_desc": "Set a custom widescreen 16:9 wallpaper for this game. Fixes black backgrounds. Supports PNG, JPG, JPEG, WebP, SVG.",
        "settings_modal.background_choose_btn": "Choose Background...",
        "settings_modal.background_panel_title": "Select Game Background Image (PNG, JPG, WebP, SVG)",
        "settings_modal.background_reset_btn": "Reset Background",
        "settings_modal.background_no_image": "No Wallpaper",
        "settings_modal.controller_add_btn": "Add Controller",
        "settings_modal.controller_remove_btn": "Remove Controller",
        "settings_modal.controller_configured_count": "Configured Controllers (%d/8)",
        "settings_modal.controller_max_reached": "Maximum 8 controllers configured",
        "settings_modal.controller_player_label": "Player %d (P%d)"
    ]

    private static let controllerProfilePtBR: [String: String] = [
        "settings_modal.controller_profile_title": "Perfil de Controle e Remapeamento",
        "settings_modal.controller_profile_desc": "Escolha um perfil de controle para este jogo ou siga o perfil global ativo.",
        "settings_modal.controller_profile_global": "Padrão Global (%@)",
        "settings_modal.gamepad_profile_enabled": "Remapeamento de Controle Ativo",
        "settings_modal.gamepad_profile_disabled": "Entrada Nativa de Controle (Remapeamento Desativado)",
        "settings_modal.gamepad_profile_desc_on": "Aplica remapeamento de botões, curvas e perfis selecionados a este jogo.",
        "settings_modal.gamepad_profile_desc_off": "Envia comandos 1:1 diretos para evitar conflitos com o remapeamento próprio do jogo.",
        "settings_modal.gamepad_profile_native_notice": "Entrada Nativa de Controle: Auto-remapeamento desativado para evitar conflito com os controles do jogo.",
        "settings_modal.background_section_title": "Plano de Fundo (16:9)",
        "settings_modal.background_custom_active": "Plano de Fundo Personalizado Ativo",
        "settings_modal.background_auto_active": "Plano de Fundo Padrão / Automático",
        "settings_modal.background_custom_desc": "Papel de parede widescreen personalizado ativo para este jogo.",
        "settings_modal.background_auto_desc": "Defina um papel de parede widescreen 16:9 para este jogo. Corrige fundos pretos. Suporta PNG, JPG, JPEG, WebP, SVG.",
        "settings_modal.background_choose_btn": "Escolher Plano de Fundo...",
        "settings_modal.background_panel_title": "Selecionar Imagem de Fundo do Jogo (PNG, JPG, WebP, SVG)",
        "settings_modal.background_reset_btn": "Redefinir Plano de Fundo",
        "settings_modal.background_no_image": "Sem Imagem",
        "settings_modal.controller_add_btn": "Adicionar Controle",
        "settings_modal.controller_remove_btn": "Remover Controle",
        "settings_modal.controller_configured_count": "Controles Configurados (%d/8)",
        "settings_modal.controller_max_reached": "Máximo de 8 controles configurados",
        "settings_modal.controller_player_label": "Jogador %d (P%d)"
    ]

    private static let controllerProfilePtPT: [String: String] = [
        "settings_modal.controller_profile_title": "Perfil de Comando e Remapeamento",
        "settings_modal.controller_profile_desc": "Escolhe um perfil de comando para este jogo ou segue o perfil global ativo.",
        "settings_modal.controller_profile_global": "Padrão Global (%@)",
        "settings_modal.gamepad_profile_enabled": "Remapeamento de Comando Ativo",
        "settings_modal.gamepad_profile_disabled": "Entrada Nativa de Comando (Remapeamento Desativado)",
        "settings_modal.gamepad_profile_desc_on": "Aplica remapeamento de botões, curvas e perfis selecionados a este jogo.",
        "settings_modal.gamepad_profile_desc_off": "Envia comandos 1:1 diretos para evitar conflitos com o remapeamento próprio do jogo.",
        "settings_modal.gamepad_profile_native_notice": "Entrada Nativa de Comando: Auto-remapeamento desativado para evitar conflito com os controlos do jogo.",
        "settings_modal.background_section_title": "Plano de Fundo (16:9)",
        "settings_modal.background_custom_active": "Plano de Fundo Personalizado Ativo",
        "settings_modal.background_auto_active": "Plano de Fundo Padrão / Automático",
        "settings_modal.background_custom_desc": "Papel de parede widescreen personalizado ativo para este jogo.",
        "settings_modal.background_auto_desc": "Define um papel de parede widescreen 16:9 para este jogo. Corrige fundos pretos. Suporta PNG, JPG, JPEG, WebP, SVG.",
        "settings_modal.background_choose_btn": "Escolher Plano de Fundo...",
        "settings_modal.background_panel_title": "Selecionar Imagem de Fundo do Jogo (PNG, JPG, WebP, SVG)",
        "settings_modal.background_reset_btn": "Redefinir Plano de Fundo",
        "settings_modal.background_no_image": "Sem Imagem",
        "settings_modal.controller_add_btn": "Adicionar Comando",
        "settings_modal.controller_remove_btn": "Remover Comando",
        "settings_modal.controller_configured_count": "Comandos Configurados (%d/8)",
        "settings_modal.controller_max_reached": "Máximo de 8 comandos configurados",
        "settings_modal.controller_player_label": "Jogador %d (P%d)"
    ]
}
