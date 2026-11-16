import Foundation

// Hover (.help) and label strings that were previously hardcoded in English.
extension Translations {
    internal static func hoverFixTranslations(for language: AppLanguage) -> [String: String] {
        switch language {
        case .system: return hoverFixTranslations(for: AppLanguage.resolve())
        case .en: return hoverFixesEn
        case .ptBR: return hoverFixesPtBR
        case .ptPT: return hoverFixesPtPT
        case .es: return hoverFixesEs
        case .de: return hoverFixesDe
        case .fr: return hoverFixesFr
        case .it: return hoverFixesIt
        case .ja: return hoverFixesJa
        case .ko: return hoverFixesKo
        case .pl: return hoverFixesPl
        case .ru: return hoverFixesRu
        case .sv: return hoverFixesSv
        case .zhHans: return hoverFixesZhHans
        case .zhHant: return hoverFixesZhHant
        }
    }

    private static let hoverFixesEn: [String: String] = [
        "hover.reset_core_repo": "Reset to automatic Core repository path",
        "hover.compat_mac_ram": "Show only games compatible with this Mac (%dGB RAM)",
        "hover.filter_new_verified": "Filter newly verified games",
        "hover.filter_switch_gen": "Filter by Switch generation",
        "updates.pull_requests": "Pull Requests",
        "shader.prebuild_required": "Prebuild Required"
    ]

    private static let hoverFixesPtBR: [String: String] = [
        "hover.reset_core_repo": "Restaurar o caminho automático do repositório Core",
        "hover.compat_mac_ram": "Mostrar apenas jogos compatíveis com este Mac (%dGB de RAM)",
        "hover.filter_new_verified": "Filtrar jogos recém-verificados",
        "hover.filter_switch_gen": "Filtrar por geração do Switch",
        "updates.pull_requests": "Pull Requests",
        "shader.prebuild_required": "Pré-compilação necessária"
    ]

    private static let hoverFixesPtPT: [String: String] = [
        "hover.reset_core_repo": "Repor o caminho automático do repositório Core",
        "hover.compat_mac_ram": "Mostrar apenas jogos compatíveis com este Mac (%dGB de RAM)",
        "hover.filter_new_verified": "Filtrar jogos recentemente verificados",
        "hover.filter_switch_gen": "Filtrar por geração da Switch",
        "updates.pull_requests": "Pull Requests",
        "shader.prebuild_required": "Pré-compilação necessária"
    ]

    private static let hoverFixesEs: [String: String] = [
        "hover.reset_core_repo": "Restablecer la ruta automática del repositorio Core",
        "hover.compat_mac_ram": "Mostrar solo juegos compatibles con este Mac (%d GB de RAM)",
        "hover.filter_new_verified": "Filtrar juegos verificados recientemente",
        "hover.filter_switch_gen": "Filtrar por generación de Switch",
        "updates.pull_requests": "Pull Requests",
        "shader.prebuild_required": "Precompilación necesaria"
    ]

    private static let hoverFixesDe: [String: String] = [
        "hover.reset_core_repo": "Automatischen Pfad des Core-Repositorys wiederherstellen",
        "hover.compat_mac_ram": "Nur mit diesem Mac kompatible Spiele anzeigen (%d GB RAM)",
        "hover.filter_new_verified": "Neu verifizierte Spiele filtern",
        "hover.filter_switch_gen": "Nach Switch-Generation filtern",
        "updates.pull_requests": "Pull Requests",
        "shader.prebuild_required": "Vorab-Kompilierung erforderlich"
    ]

    private static let hoverFixesFr: [String: String] = [
        "hover.reset_core_repo": "Rétablir le chemin automatique du dépôt Core",
        "hover.compat_mac_ram": "Afficher uniquement les jeux compatibles avec ce Mac (%d Go de RAM)",
        "hover.filter_new_verified": "Filtrer les jeux récemment vérifiés",
        "hover.filter_switch_gen": "Filtrer par génération de Switch",
        "updates.pull_requests": "Pull Requests",
        "shader.prebuild_required": "Précompilation requise"
    ]

    private static let hoverFixesIt: [String: String] = [
        "hover.reset_core_repo": "Ripristina il percorso automatico del repository Core",
        "hover.compat_mac_ram": "Mostra solo i giochi compatibili con questo Mac (%d GB di RAM)",
        "hover.filter_new_verified": "Filtra i giochi verificati di recente",
        "hover.filter_switch_gen": "Filtra per generazione di Switch",
        "updates.pull_requests": "Pull Requests",
        "shader.prebuild_required": "Precompilazione richiesta"
    ]

    private static let hoverFixesJa: [String: String] = [
        "hover.reset_core_repo": "Coreリポジトリのパスを自動設定に戻す",
        "hover.compat_mac_ram": "このMacと互換性のあるゲームのみ表示(RAM %dGB)",
        "hover.filter_new_verified": "新たに検証されたゲームで絞り込む",
        "hover.filter_switch_gen": "Switchの世代で絞り込む",
        "updates.pull_requests": "プルリクエスト",
        "shader.prebuild_required": "事前ビルドが必要"
    ]

    private static let hoverFixesKo: [String: String] = [
        "hover.reset_core_repo": "Core 저장소 경로를 자동으로 되돌리기",
        "hover.compat_mac_ram": "이 Mac과 호환되는 게임만 표시 (RAM %dGB)",
        "hover.filter_new_verified": "새로 검증된 게임 필터링",
        "hover.filter_switch_gen": "Switch 세대별 필터링",
        "updates.pull_requests": "풀 리퀘스트",
        "shader.prebuild_required": "사전 빌드 필요"
    ]

    private static let hoverFixesPl: [String: String] = [
        "hover.reset_core_repo": "Przywróć automatyczną ścieżkę repozytorium Core",
        "hover.compat_mac_ram": "Pokaż tylko gry zgodne z tym Makiem (%d GB RAM)",
        "hover.filter_new_verified": "Filtruj niedawno zweryfikowane gry",
        "hover.filter_switch_gen": "Filtruj według generacji Switcha",
        "updates.pull_requests": "Pull requesty",
        "shader.prebuild_required": "Wymagana prekompilacja"
    ]

    private static let hoverFixesRu: [String: String] = [
        "hover.reset_core_repo": "Сбросить путь к репозиторию Core на автоматический",
        "hover.compat_mac_ram": "Показывать только игры, совместимые с этим Mac (%d ГБ ОЗУ)",
        "hover.filter_new_verified": "Фильтр недавно проверенных игр",
        "hover.filter_switch_gen": "Фильтр по поколению Switch",
        "updates.pull_requests": "Pull-запросы",
        "shader.prebuild_required": "Требуется предварительная сборка"
    ]

    private static let hoverFixesSv: [String: String] = [
        "hover.reset_core_repo": "Återställ till automatisk sökväg för Core-förrådet",
        "hover.compat_mac_ram": "Visa bara spel som är kompatibla med den här Macen (%d GB RAM)",
        "hover.filter_new_verified": "Filtrera nyligen verifierade spel",
        "hover.filter_switch_gen": "Filtrera efter Switch-generation",
        "updates.pull_requests": "Pull requests",
        "shader.prebuild_required": "Förbygge krävs"
    ]

    private static let hoverFixesZhHans: [String: String] = [
        "hover.reset_core_repo": "恢复为自动的 Core 仓库路径",
        "hover.compat_mac_ram": "仅显示与此 Mac 兼容的游戏(%dGB 内存)",
        "hover.filter_new_verified": "筛选新近验证的游戏",
        "hover.filter_switch_gen": "按 Switch 世代筛选",
        "updates.pull_requests": "拉取请求",
        "shader.prebuild_required": "需要预构建"
    ]

    private static let hoverFixesZhHant: [String: String] = [
        "hover.reset_core_repo": "還原為自動的 Core 儲存庫路徑",
        "hover.compat_mac_ram": "僅顯示與此 Mac 相容的遊戲(%dGB 記憶體)",
        "hover.filter_new_verified": "篩選新近驗證的遊戲",
        "hover.filter_switch_gen": "依 Switch 世代篩選",
        "updates.pull_requests": "拉取請求",
        "shader.prebuild_required": "需要預先建置"
    ]
}
