import Foundation

extension Translations {
    internal static func provisioningTranslations(for language: AppLanguage) -> [String: String] {
        switch language {
        case .system:
            return provisioningTranslations(for: AppLanguage.resolve())
        case .en:
            return [
                "provisioning.cloning_repo": "Downloading Core Repository...",
                "provisioning.needs_clt": "Xcode CLT Required (Open Settings)",
                "provisioning.installing_deps": "Installing Dependencies (%d)...",
                "provisioning.installing_item": "Installing: %@",
                "provisioning.downloading_metal": "Downloading Metal Toolchain...",
                "provisioning.pill_help": "Click to inspect dependency installation progress and logs"
            ]
        case .ptBR:
            return [
                "provisioning.cloning_repo": "Baixando Repositório Base...",
                "provisioning.needs_clt": "Requer Xcode CLT (Abrir Ajustes)",
                "provisioning.installing_deps": "Instalando Dependências (%d)...",
                "provisioning.installing_item": "Instalando: %@",
                "provisioning.downloading_metal": "Baixando Metal Toolchain...",
                "provisioning.pill_help": "Clique para acompanhar o progresso e o log das dependências"
            ]
        case .ptPT:
            return [
                "provisioning.cloning_repo": "A Transferir Repositório Base...",
                "provisioning.needs_clt": "Requer Xcode CLT (Abrir Definições)",
                "provisioning.installing_deps": "A Instalar Dependências (%d)...",
                "provisioning.installing_item": "A Instalar: %@",
                "provisioning.downloading_metal": "A Transferir Metal Toolchain...",
                "provisioning.pill_help": "Clique para ver o progresso e o registo das dependências"
            ]
        case .es:
            return [
                "provisioning.cloning_repo": "Descargando Repositorio Base...",
                "provisioning.needs_clt": "Requiere Xcode CLT (Abrir Ajustes)",
                "provisioning.installing_deps": "Instalando Dependencias (%d)...",
                "provisioning.installing_item": "Instalando: %@",
                "provisioning.downloading_metal": "Descargando Metal Toolchain...",
                "provisioning.pill_help": "Haz clic para ver el progreso y el registro de dependencias"
            ]
        case .fr:
            return [
                "provisioning.cloning_repo": "Téléchargement du dépôt central...",
                "provisioning.needs_clt": "Xcode CLT requis (Ouvrir Réglages)",
                "provisioning.installing_deps": "Installation des dépendances (%d)...",
                "provisioning.installing_item": "Installation : %@",
                "provisioning.downloading_metal": "Téléchargement de Metal Toolchain...",
                "provisioning.pill_help": "Cliquez pour voir la progression et les journaux d'installation"
            ]
        case .de:
            return [
                "provisioning.cloning_repo": "Basis-Repository wird geladen...",
                "provisioning.needs_clt": "Xcode CLT erforderlich (Einstellungen öffnen)",
                "provisioning.installing_deps": "Abhängigkeiten werden installiert (%d)...",
                "provisioning.installing_item": "Wird installiert: %@",
                "provisioning.downloading_metal": "Metal Toolchain wird geladen...",
                "provisioning.pill_help": "Klicken, um Installationsfortschritt und Protokoll anzuzeigen"
            ]
        case .it:
            return [
                "provisioning.cloning_repo": "Scaricamento repository base...",
                "provisioning.needs_clt": "Xcode CLT richiesto (Apri Impostazioni)",
                "provisioning.installing_deps": "Installazione dipendenze (%d)...",
                "provisioning.installing_item": "Installazione: %@",
                "provisioning.downloading_metal": "Scaricamento Metal Toolchain...",
                "provisioning.pill_help": "Fai clic per visualizzare avanzamento e log delle dipendenze"
            ]
        case .ja:
            return [
                "provisioning.cloning_repo": "コアリポジトリをダウンロード中...",
                "provisioning.needs_clt": "Xcode CLT が必要です（設定を開く）",
                "provisioning.installing_deps": "依存関係をインストール中 (%d)...",
                "provisioning.installing_item": "インストール中: %@",
                "provisioning.downloading_metal": "Metal Toolchain をダウンロード中...",
                "provisioning.pill_help": "クリックして依存関係のインストール状況とログを表示"
            ]
        case .ko:
            return [
                "provisioning.cloning_repo": "코어 저장소 다운로드 중...",
                "provisioning.needs_clt": "Xcode CLT 필요 (설정 열기)",
                "provisioning.installing_deps": "종속성 설치 중 (%d)...",
                "provisioning.installing_item": "설치 중: %@",
                "provisioning.downloading_metal": "Metal Toolchain 다운로드 중...",
                "provisioning.pill_help": "클릭하여 종속성 설치 진행률 및 로그 보기"
            ]
        case .pl:
            return [
                "provisioning.cloning_repo": "Pobieranie repozytorium bazowego...",
                "provisioning.needs_clt": "Wymagane Xcode CLT (Otwórz Ustawienia)",
                "provisioning.installing_deps": "Instalowanie zależności (%d)...",
                "provisioning.installing_item": "Instalowanie: %@",
                "provisioning.downloading_metal": "Pobieranie Metal Toolchain...",
                "provisioning.pill_help": "Kliknij, aby zobaczyć postęp i dziennik instalacji"
            ]
        case .ru:
            return [
                "provisioning.cloning_repo": "Загрузка базового репозитория...",
                "provisioning.needs_clt": "Требуется Xcode CLT (Открыть настройки)",
                "provisioning.installing_deps": "Установка зависимостей (%d)...",
                "provisioning.installing_item": "Установка: %@",
                "provisioning.downloading_metal": "Загрузка Metal Toolchain...",
                "provisioning.pill_help": "Нажмите, чтобы открыть прогресс и журнал установки"
            ]
        case .sv:
            return [
                "provisioning.cloning_repo": "Laddar ner basförråd...",
                "provisioning.needs_clt": "Xcode CLT krävs (Öppna Inställningar)",
                "provisioning.installing_deps": "Installerar beroenden (%d)...",
                "provisioning.installing_item": "Installerar: %@",
                "provisioning.downloading_metal": "Laddar ner Metal Toolchain...",
                "provisioning.pill_help": "Klicka för att visa installationsstatus och loggar"
            ]
        case .zhHans:
            return [
                "provisioning.cloning_repo": "正在下载核心仓库...",
                "provisioning.needs_clt": "需要 Xcode CLT（打开设置）",
                "provisioning.installing_deps": "正在安装依赖项 (%d)...",
                "provisioning.installing_item": "正在安装: %@",
                "provisioning.downloading_metal": "正在下载 Metal Toolchain...",
                "provisioning.pill_help": "点击查看依赖项安装进度与日志"
            ]
        case .zhHant:
            return [
                "provisioning.cloning_repo": "正在下載核心倉庫...",
                "provisioning.needs_clt": "需要 Xcode CLT（開啟設定）",
                "provisioning.installing_deps": "正在安裝相依項目 (%d)...",
                "provisioning.installing_item": "正在安裝: %@",
                "provisioning.downloading_metal": "正在下載 Metal Toolchain...",
                "provisioning.pill_help": "點擊查看相依項目安裝進度與日誌"
            ]
        }
    }
}
