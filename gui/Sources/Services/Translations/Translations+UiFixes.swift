import Foundation

extension Translations {
    internal static func uiFixTranslations(for language: AppLanguage) -> [String: String] {
        switch language {
        case .system:
            return uiFixTranslations(for: AppLanguage.resolve())
        case .en:
            return uiFixesEn
        case .ptBR:
            return uiFixesPtBR
        case .ptPT:
            return uiFixesPtPT
        case .es:
            return uiFixesEs
        case .de:
            return uiFixesDe
        case .fr:
            return uiFixesFr
        case .it:
            return uiFixesIt
        case .ja:
            return uiFixesJa
        case .ko:
            return uiFixesKo
        case .pl:
            return uiFixesPl
        case .ru:
            return uiFixesRu
        case .sv:
            return uiFixesSv
        case .zhHans:
            return uiFixesZhHans
        case .zhHant:
            return uiFixesZhHant
        }
    }

    private static let uiFixesEn: [String: String] = [
        "hero.storage": "STORAGE",
        "menubar.icon_style_match": "Match App Icon",
        "about.issues": "Issues",
        "about.pull_requests": "Pull Requests",
        "about.credit_nxnative": "nxnative Core Engine",
        "about.credit_oot": "kidwithasword OoT Remake",
        "about.credit_swordboi": "swordboiMacNative Fork",
        "about.credit_d2r": "Execution Architecture",
        "about.credit_ryujinx": "Shader Translator",
        "about.credit_atmosphere": "Kernel Semantics",
        "about.credit_libhac": "NSP Filesystem",
        "about.credit_khronos": "SPIRV-Cross & Box Art",
        "about.sys_credit_nxnative": "nxnative Engine, NVN/Metal host & ARM64 rewriter",
        "about.sys_credit_d2r": "Foundational native execution architecture",
        "about.sys_credit_ryujinx": "Maxwell shader translator & SPIR-V generator",
        "about.sys_credit_atmosphere": "Mesosphère kernel synchronization semantics",
        "about.sys_credit_libhac": "NSP reading and PFS/HFS layered filesystem",
        "about.sys_credit_khronos": "SPIRV-Cross Metal Shading Language compiler",
        "settings_modal.game_language_title": "Game Language",
        "settings_modal.game_language_label": "Default Launch Language",
        "settings_modal.game_language_desc": "Applied automatically when launching the game (DM_LANG)"
    ]

    private static let uiFixesPtBR: [String: String] = [
        "hero.storage": "ARMAZENAMENTO",
        "menubar.icon_style_match": "Igual ao Ícone do App",
        "about.issues": "Problemas",
        "about.pull_requests": "Pull Requests",
        "about.credit_nxnative": "Motor Principal nxnative",
        "about.credit_oot": "Remake de OoT kidwithasword",
        "about.credit_swordboi": "Fork swordboiMacNative",
        "about.credit_d2r": "Arquitetura de Execução",
        "about.credit_ryujinx": "Tradutor de Shaders",
        "about.credit_atmosphere": "Semântica do Kernel",
        "about.credit_libhac": "Sistema de Arquivos NSP",
        "about.credit_khronos": "SPIRV-Cross e Capas",
        "about.sys_credit_nxnative": "Motor nxnative, host NVN/Metal e reescritor ARM64",
        "about.sys_credit_d2r": "Arquitetura base de execução nativa",
        "about.sys_credit_ryujinx": "Tradutor de shaders Maxwell e gerador SPIR-V",
        "about.sys_credit_atmosphere": "Semântica de sincronização do kernel Mesosphère",
        "about.sys_credit_libhac": "Leitura de NSP e sistema de arquivos PFS/HFS",
        "about.sys_credit_khronos": "Compilador SPIRV-Cross para Metal Shading Language",
        "settings_modal.game_language_title": "Idioma do Jogo",
        "settings_modal.game_language_label": "Idioma Padrão ao Iniciar",
        "settings_modal.game_language_desc": "Aplicado automaticamente ao iniciar o jogo (DM_LANG)"
    ]

    private static let uiFixesPtPT: [String: String] = [
        "hero.storage": "ARMAZENAMENTO",
        "menubar.icon_style_match": "Igual ao Ícone da App",
        "about.issues": "Problemas",
        "about.pull_requests": "Pull Requests",
        "about.credit_nxnative": "Motor Principal nxnative",
        "about.credit_oot": "Remake de OoT kidwithasword",
        "about.credit_swordboi": "Fork swordboiMacNative",
        "about.credit_d2r": "Arquitetura de Execução",
        "about.credit_ryujinx": "Tradutor de Shaders",
        "about.credit_atmosphere": "Semântica do Kernel",
        "about.credit_libhac": "Sistema de Ficheiros NSP",
        "about.credit_khronos": "SPIRV-Cross e Capas",
        "about.sys_credit_nxnative": "Motor nxnative, anfitrião NVN/Metal e reescritor ARM64",
        "about.sys_credit_d2r": "Arquitetura base de execução nativa",
        "about.sys_credit_ryujinx": "Tradutor de shaders Maxwell e gerador SPIR-V",
        "about.sys_credit_atmosphere": "Semântica de sincronização do kernel Mesosphère",
        "about.sys_credit_libhac": "Leitura de NSP e sistema de ficheiros PFS/HFS",
        "about.sys_credit_khronos": "Compilador SPIRV-Cross para Metal Shading Language",
        "settings_modal.game_language_title": "Idioma do Jogo",
        "settings_modal.game_language_label": "Idioma Predefinido ao Iniciar",
        "settings_modal.game_language_desc": "Aplicado automaticamente ao iniciar o jogo (DM_LANG)"
    ]

    private static let uiFixesEs: [String: String] = [
        "hero.storage": "ALMACENAMIENTO",
        "menubar.icon_style_match": "Igual al Ícono de la App",
        "about.issues": "Incidencias",
        "about.pull_requests": "Pull Requests",
        "about.credit_nxnative": "Motor Principal nxnative",
        "about.credit_oot": "Remake de OoT kidwithasword",
        "about.credit_swordboi": "Fork swordboiMacNative",
        "about.credit_d2r": "Arquitectura de Ejecución",
        "about.credit_ryujinx": "Traductor de Shaders",
        "about.credit_atmosphere": "Semántica del Kernel",
        "about.credit_libhac": "Sistema de Archivos NSP",
        "about.credit_khronos": "SPIRV-Cross y Carátulas",
        "about.sys_credit_nxnative": "Motor nxnative, host NVN/Metal y reescritor ARM64",
        "about.sys_credit_d2r": "Arquitectura base de ejecución nativa",
        "about.sys_credit_ryujinx": "Traductor de shaders Maxwell y generador SPIR-V",
        "about.sys_credit_atmosphere": "Semántica de sincronización del kernel Mesosphère",
        "about.sys_credit_libhac": "Lectura de NSP y sistema de archivos PFS/HFS",
        "about.sys_credit_khronos": "Compilador SPIRV-Cross para Metal Shading Language",
        "settings_modal.game_language_title": "Idioma del Juego",
        "settings_modal.game_language_label": "Idioma Predeterminado al Iniciar",
        "settings_modal.game_language_desc": "Se aplica automáticamente al iniciar el juego (DM_LANG)"
    ]

    private static let uiFixesDe: [String: String] = [
        "hero.storage": "SPEICHER",
        "menubar.icon_style_match": "Wie App-Symbol",
        "about.issues": "Probleme",
        "about.pull_requests": "Pull Requests",
        "about.credit_nxnative": "nxnative-Kern-Engine",
        "about.credit_oot": "kidwithasword OoT Remake",
        "about.credit_swordboi": "swordboiMacNative-Fork",
        "about.credit_d2r": "Ausführungsarchitektur",
        "about.credit_ryujinx": "Shader-Übersetzer",
        "about.credit_atmosphere": "Kernel-Semantik",
        "about.credit_libhac": "NSP-Dateisystem",
        "about.credit_khronos": "SPIRV-Cross & Cover",
        "about.sys_credit_nxnative": "nxnative-Engine, NVN/Metal-Host & ARM64-Rewriter",
        "about.sys_credit_d2r": "Grundlegende native Ausführungsarchitektur",
        "about.sys_credit_ryujinx": "Maxwell-Shader-Übersetzer & SPIR-V-Generator",
        "about.sys_credit_atmosphere": "Mesosphère-Kernel-Synchronisationssemantik",
        "about.sys_credit_libhac": "NSP-Auslesen und PFS/HFS-Dateisystem",
        "about.sys_credit_khronos": "SPIRV-Cross Metal Shading Language Compiler",
        "settings_modal.game_language_title": "Spielsprache",
        "settings_modal.game_language_label": "Standardsprache beim Start",
        "settings_modal.game_language_desc": "Wird beim Spielstart automatisch angewendet (DM_LANG)"
    ]

    private static let uiFixesFr: [String: String] = [
        "hero.storage": "STOCKAGE",
        "menubar.icon_style_match": "Comme l’icône de l’app",
        "about.issues": "Tickets",
        "about.pull_requests": "Pull Requests",
        "about.credit_nxnative": "Moteur Principal nxnative",
        "about.credit_oot": "Remake OoT kidwithasword",
        "about.credit_swordboi": "Fork swordboiMacNative",
        "about.credit_d2r": "Architecture d’Exécution",
        "about.credit_ryujinx": "Traducteur de Shaders",
        "about.credit_atmosphere": "Sémantique du Noyau",
        "about.credit_libhac": "Système de Fichiers NSP",
        "about.credit_khronos": "SPIRV-Cross & Jaquettes",
        "about.sys_credit_nxnative": "Moteur nxnative, hôte NVN/Metal et réécrivain ARM64",
        "about.sys_credit_d2r": "Architecture fondamentale d’exécution native",
        "about.sys_credit_ryujinx": "Traducteur de shaders Maxwell et générateur SPIR-V",
        "about.sys_credit_atmosphere": "Sémantique de synchronisation du noyau Mesosphère",
        "about.sys_credit_libhac": "Lecture NSP et système de fichiers PFS/HFS",
        "about.sys_credit_khronos": "Compilateur SPIRV-Cross vers Metal Shading Language",
        "settings_modal.game_language_title": "Langue du Jeu",
        "settings_modal.game_language_label": "Langue par Défaut au Lancement",
        "settings_modal.game_language_desc": "Appliquée automatiquement au lancement du jeu (DM_LANG)"
    ]

    private static let uiFixesIt: [String: String] = [
        "hero.storage": "ARCHIVIAZIONE",
        "menubar.icon_style_match": "Come l’icona dell’app",
        "about.issues": "Segnalazioni",
        "about.pull_requests": "Pull Requests",
        "about.credit_nxnative": "Motore Principale nxnative",
        "about.credit_oot": "Remake OoT kidwithasword",
        "about.credit_swordboi": "Fork swordboiMacNative",
        "about.credit_d2r": "Architettura di Esecuzione",
        "about.credit_ryujinx": "Traduttore Shader",
        "about.credit_atmosphere": "Semantica del Kernel",
        "about.credit_libhac": "Filesystem NSP",
        "about.credit_khronos": "SPIRV-Cross & Copertine",
        "about.sys_credit_nxnative": "Motore nxnative, host NVN/Metal e rewriter ARM64",
        "about.sys_credit_d2r": "Architettura di base per l’esecuzione nativa",
        "about.sys_credit_ryujinx": "Traduttore shader Maxwell e generatore SPIR-V",
        "about.sys_credit_atmosphere": "Semantica di sincronizzazione kernel Mesosphère",
        "about.sys_credit_libhac": "Lettura NSP e filesystem stratificato PFS/HFS",
        "about.sys_credit_khronos": "Compilatore SPIRV-Cross per Metal Shading Language",
        "settings_modal.game_language_title": "Lingua del Gioco",
        "settings_modal.game_language_label": "Lingua Predefinita all'Avvio",
        "settings_modal.game_language_desc": "Applicata automaticamente all'avvio del gioco (DM_LANG)"
    ]

    private static let uiFixesJa: [String: String] = [
        "hero.storage": "ストレージ",
        "menubar.icon_style_match": "アプリアイコンに合わせる",
        "about.issues": "課題",
        "about.pull_requests": "プルリクエスト",
        "about.credit_nxnative": "nxnative コアエンジン",
        "about.credit_oot": "kidwithasword 時オカリメイク",
        "about.credit_swordboi": "swordboiMacNative フォーク",
        "about.credit_d2r": "実行アーキテクチャ",
        "about.credit_ryujinx": "シェーダー変換",
        "about.credit_atmosphere": "カーネル仕様",
        "about.credit_libhac": "NSP ファイルシステム",
        "about.credit_khronos": "SPIRV-Cross & アート",
        "about.sys_credit_nxnative": "nxnative エンジン、NVN/Metal ホスト & ARM64 リライター",
        "about.sys_credit_d2r": "基盤となるネイティブ実行アーキテクチャ",
        "about.sys_credit_ryujinx": "Maxwell シェーダー変換 & SPIR-V 生成",
        "about.sys_credit_atmosphere": "Mesosphère カーネル同期セマンティクス",
        "about.sys_credit_libhac": "NSP 読み込みと PFS/HFS ファイルシステム",
        "about.sys_credit_khronos": "SPIRV-Cross Metal Shading Language コンパイラ",
        "settings_modal.game_language_title": "ゲームの言語",
        "settings_modal.game_language_label": "起動時のデフォルト言語",
        "settings_modal.game_language_desc": "ゲーム起動時に自動適用されます (DM_LANG)"
    ]

    private static let uiFixesKo: [String: String] = [
        "hero.storage": "저장 공간",
        "menubar.icon_style_match": "앱 아이콘과 동일",
        "about.issues": "이슈",
        "about.pull_requests": "Pull Request",
        "about.credit_nxnative": "nxnative 코어 엔진",
        "about.credit_oot": "kidwithasword OoT 리메이크",
        "about.credit_swordboi": "swordboiMacNative 포크",
        "about.credit_d2r": "실행 아키텍처",
        "about.credit_ryujinx": "셰이더 변환기",
        "about.credit_atmosphere": "커널 시맨틱",
        "about.credit_libhac": "NSP 파일 시스템",
        "about.credit_khronos": "SPIRV-Cross & 커버 아트",
        "about.sys_credit_nxnative": "nxnative 엔진, NVN/Metal 호스트 & ARM64 리라이터",
        "about.sys_credit_d2r": "기반 네이티브 실행 아키텍처",
        "about.sys_credit_ryujinx": "Maxwell 셰이더 변환기 & SPIR-V 생성기",
        "about.sys_credit_atmosphere": "Mesosphère 커널 동기화 시맨틱",
        "about.sys_credit_libhac": "NSP 읽기 및 PFS/HFS 계층형 파일 시스템",
        "about.sys_credit_khronos": "SPIRV-Cross Metal 셰이딩 언어 컴파일러",
        "settings_modal.game_language_title": "게임 언어",
        "settings_modal.game_language_label": "기본 실행 언어",
        "settings_modal.game_language_desc": "게임 실행 시 자동으로 적용됩니다 (DM_LANG)"
    ]

    private static let uiFixesPl: [String: String] = [
        "hero.storage": "PAMIĘĆ",
        "menubar.icon_style_match": "Dopasuj do ikony aplikacji",
        "about.issues": "Zgłoszenia",
        "about.pull_requests": "Pull Requesty",
        "about.credit_nxnative": "Silnik główny nxnative",
        "about.credit_oot": "Remake OoT kidwithasword",
        "about.credit_swordboi": "Fork swordboiMacNative",
        "about.credit_d2r": "Architektura wykonywania",
        "about.credit_ryujinx": "Translator shaderów",
        "about.credit_atmosphere": "Semantyka jądra",
        "about.credit_libhac": "System plików NSP",
        "about.credit_khronos": "SPIRV-Cross i okładki",
        "about.sys_credit_nxnative": "Silnik nxnative, host NVN/Metal i przepisywacz ARM64",
        "about.sys_credit_d2r": "Podstawowa architektura natywnego wykonywania",
        "about.sys_credit_ryujinx": "Translator shaderów Maxwell i generator SPIR-V",
        "about.sys_credit_atmosphere": "Semantyka synchronizacji jądra Mesosphère",
        "about.sys_credit_libhac": "Odczyt NSP i warstwowy system plików PFS/HFS",
        "about.sys_credit_khronos": "Kompilator SPIRV-Cross do języka Metal Shading",
        "settings_modal.game_language_title": "Język Gry",
        "settings_modal.game_language_label": "Domyślny Język Uruchamiania",
        "settings_modal.game_language_desc": "Stosowany automatycznie przy uruchamianiu gry (DM_LANG)"
    ]

    private static let uiFixesRu: [String: String] = [
        "hero.storage": "НАКОПИТЕЛЬ",
        "menubar.icon_style_match": "Как иконка приложения",
        "about.issues": "Ошибки",
        "about.pull_requests": "Pull Request’ы",
        "about.credit_nxnative": "Ядро nxnative Engine",
        "about.credit_oot": "Ремейк OoT от kidwithasword",
        "about.credit_swordboi": "Форк swordboiMacNative",
        "about.credit_d2r": "Архитектура выполнения",
        "about.credit_ryujinx": "Транслятор шейдеров",
        "about.credit_atmosphere": "Семантика ядра",
        "about.credit_libhac": "Файловая система NSP",
        "about.credit_khronos": "SPIRV-Cross и обложки",
        "about.sys_credit_nxnative": "Движок nxnative, хост NVN/Metal и рерайтер ARM64",
        "about.sys_credit_d2r": "Базовая архитектура нативного выполнения",
        "about.sys_credit_ryujinx": "Транслятор шейдеров Maxwell и генератор SPIR-V",
        "about.sys_credit_atmosphere": "Семантика синхронизации ядра Mesosphère",
        "about.sys_credit_libhac": "Чтение NSP и многослойная ФС PFS/HFS",
        "about.sys_credit_khronos": "Компилятор SPIRV-Cross для Metal Shading Language",
        "settings_modal.game_language_title": "Язык игры",
        "settings_modal.game_language_label": "Язык запуска по умолчанию",
        "settings_modal.game_language_desc": "Автоматически применяется при запуске игры (DM_LANG)"
    ]

    private static let uiFixesSv: [String: String] = [
        "hero.storage": "LAGRING",
        "menubar.icon_style_match": "Matcha appikon",
        "about.issues": "Ärenden",
        "about.pull_requests": "Pull-förfrågningar",
        "about.credit_nxnative": "nxnative-kärnmotor",
        "about.credit_oot": "kidwithasword OoT-remake",
        "about.credit_swordboi": "swordboiMacNative-fork",
        "about.credit_d2r": "Exekveringsarkitektur",
        "about.credit_ryujinx": "Shader-översättare",
        "about.credit_atmosphere": "Kärnsemantik",
        "about.credit_libhac": "NSP-filsystem",
        "about.credit_khronos": "SPIRV-Cross & Omslag",
        "about.sys_credit_nxnative": "nxnative-motor, NVN/Metal-värd & ARM64-omskrivare",
        "about.sys_credit_d2r": "Grundläggande arkitektur för nativ körning",
        "about.sys_credit_ryujinx": "Maxwell-shaderöversättare & SPIR-V-generator",
        "about.sys_credit_atmosphere": "Synkroniseringssemantik för Mesosphère-kärnan",
        "about.sys_credit_libhac": "NSP-läsning och PFS/HFS-filsystem",
        "about.sys_credit_khronos": "SPIRV-Cross-kompilator för Metal Shading Language",
        "settings_modal.game_language_title": "Spelspråk",
        "settings_modal.game_language_label": "Standardspråk vid Start",
        "settings_modal.game_language_desc": "Tillämpas automatiskt när spelet startas (DM_LANG)"
    ]

    private static let uiFixesZhHans: [String: String] = [
        "hero.storage": "存储空间",
        "menubar.icon_style_match": "匹配应用图标",
        "about.issues": "问题反馈",
        "about.pull_requests": "拉取请求",
        "about.credit_nxnative": "nxnative 核心引擎",
        "about.credit_oot": "kidwithasword 时之笛重制",
        "about.credit_swordboi": "swordboiMacNative 分支",
        "about.credit_d2r": "执行架构",
        "about.credit_ryujinx": "着色器转换器",
        "about.credit_atmosphere": "内核语义",
        "about.credit_libhac": "NSP 文件系统",
        "about.credit_khronos": "SPIRV-Cross 与封面",
        "about.sys_credit_nxnative": "nxnative 引擎、NVN/Metal 宿主与 ARM64 重写器",
        "about.sys_credit_d2r": "基础原生执行架构",
        "about.sys_credit_ryujinx": "Maxwell 着色器转换器与 SPIR-V 生成器",
        "about.sys_credit_atmosphere": "Mesosphère 内核同步语义",
        "about.sys_credit_libhac": "NSP 读取与 PFS/HFS 分层文件系统",
        "about.sys_credit_khronos": "SPIRV-Cross Metal 着色语言编译器",
        "settings_modal.game_language_title": "游戏语言",
        "settings_modal.game_language_label": "默认启动语言",
        "settings_modal.game_language_desc": "启动游戏时自动应用 (DM_LANG)"
    ]

    private static let uiFixesZhHant: [String: String] = [
        "hero.storage": "儲存空間",
        "menubar.icon_style_match": "配合 App 圖示",
        "about.issues": "問題回報",
        "about.pull_requests": "合併請求",
        "about.credit_nxnative": "nxnative 核心引擎",
        "about.credit_oot": "kidwithasword 時之笛重製",
        "about.credit_swordboi": "swordboiMacNative 分支",
        "about.credit_d2r": "執行架構",
        "about.credit_ryujinx": "著色器轉換器",
        "about.credit_atmosphere": "核心語意",
        "about.credit_libhac": "NSP 檔案系統",
        "about.credit_khronos": "SPIRV-Cross 與封面圖",
        "about.sys_credit_nxnative": "nxnative 引擎、NVN/Metal 主機與 ARM64 重寫器",
        "about.sys_credit_d2r": "基礎原生執行架構",
        "about.sys_credit_ryujinx": "Maxwell 著色器轉換器與 SPIR-V 產生器",
        "about.sys_credit_atmosphere": "Mesosphère 核心同步語意",
        "about.sys_credit_libhac": "NSP 讀取與 PFS/HFS 分層檔案系統",
        "about.sys_credit_khronos": "SPIRV-Cross Metal 著色語言編譯器",
        "settings_modal.game_language_title": "遊戲語言",
        "settings_modal.game_language_label": "預設啟動語言",
        "settings_modal.game_language_desc": "啟動遊戲時自動套用 (DM_LANG)"
    ]
}
