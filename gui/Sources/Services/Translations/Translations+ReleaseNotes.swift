import Foundation

extension Translations {
    static func releaseNotesTranslations(for language: AppLanguage) -> [String: String] {
        switch language {
        case .en, .system:
            return [
                "update_modal.upgrade_available": "Upgrade Available: v%@ → v%@",
                "update_modal.latest_release_label": "NxNative Launcher v%@ (Latest Release)",
                "update_modal.highlights_tab": "v%@ Highlights",
                "update_modal.commits_tab": "Git Commits (%d)",
                "update_modal.default_summary": "Latest fixes, game compatibility improvements, and engine updates from GitLab.",
                "update_modal.show_original": "Original (EN)",
                "update_modal.show_translated": "Translated",
                "update_modal.translating_notes": "Translating...",
                "update_modal.full_notes_hint": "Full technical changelog available in Settings → Updates.",
                "updates.subtitle_distribution": "Official Distribution & Upstream Engine Sync"
            ]
        case .ptBR:
            return [
                "update_modal.upgrade_available": "Atualização Disponível: v%@ → v%@",
                "update_modal.latest_release_label": "NxNative Launcher v%@ (Versão Mais Recente)",
                "update_modal.highlights_tab": "Destaques v%@",
                "update_modal.commits_tab": "Commits Git (%d)",
                "update_modal.default_summary": "Últimas correções, melhorias de compatibilidade e atualizações do motor no GitLab.",
                "update_modal.show_original": "Original (EN)",
                "update_modal.show_translated": "Traduzido",
                "update_modal.translating_notes": "Traduzindo...",
                "update_modal.full_notes_hint": "Changelog técnico completo disponível em Configurações → Atualizações.",
                "updates.subtitle_distribution": "Distribuição Oficial & Sincronização do Motor"
            ]
        case .ptPT:
            return [
                "update_modal.upgrade_available": "Atualização Disponível: v%@ → v%@",
                "update_modal.latest_release_label": "NxNative Launcher v%@ (Versão Mais Recente)",
                "update_modal.highlights_tab": "Destaques v%@",
                "update_modal.commits_tab": "Commits Git (%d)",
                "update_modal.default_summary": "Últimas correções, melhorias de compatibilidade e atualizações do motor no GitLab.",
                "update_modal.show_original": "Original (EN)",
                "update_modal.show_translated": "Traduzido",
                "update_modal.translating_notes": "A traduzir...",
                "update_modal.full_notes_hint": "Registo técnico completo disponível em Definições → Atualizações.",
                "updates.subtitle_distribution": "Distribuição Oficial & Sincronização do Motor"
            ]
        case .es:
            return [
                "update_modal.upgrade_available": "Actualización Disponible: v%@ → v%@",
                "update_modal.latest_release_label": "NxNative Launcher v%@ (Última Versión)",
                "update_modal.highlights_tab": "Novedades v%@",
                "update_modal.commits_tab": "Commits Git (%d)",
                "update_modal.default_summary": "Últimas correcciones, mejoras de compatibilidad y actualizaciones del motor desde GitLab.",
                "update_modal.show_original": "Original (EN)",
                "update_modal.show_translated": "Traducido",
                "update_modal.translating_notes": "Traduciendo...",
                "update_modal.full_notes_hint": "Registro técnico completo disponible en Ajustes → Actualizaciones.",
                "updates.subtitle_distribution": "Distribución Oficial y Sincronización del Motor"
            ]
        case .de:
            return [
                "update_modal.upgrade_available": "Update verfügbar: v%@ → v%@",
                "update_modal.latest_release_label": "NxNative Launcher v%@ (Neueste Version)",
                "update_modal.highlights_tab": "v%@ Highlights",
                "update_modal.commits_tab": "Git-Commits (%d)",
                "update_modal.default_summary": "Neueste Fehlerbehebungen, Spielkompatibilität und Engine-Updates von GitLab.",
                "update_modal.show_original": "Original (EN)",
                "update_modal.show_translated": "Übersetzt",
                "update_modal.translating_notes": "Übersetze...",
                "update_modal.full_notes_hint": "Vollständiges technisches Änderungsprotokoll unter Einstellungen → Updates.",
                "updates.subtitle_distribution": "Offizielle Distribution & Upstream-Engine-Sync"
            ]
        case .fr:
            return [
                "update_modal.upgrade_available": "Mise à jour disponible : v%@ → v%@",
                "update_modal.latest_release_label": "NxNative Launcher v%@ (Dernière version)",
                "update_modal.highlights_tab": "Nouveautés v%@",
                "update_modal.commits_tab": "Commits Git (%d)",
                "update_modal.default_summary": "Derniers correctifs, améliorations de compatibilité et mises à jour du moteur depuis GitLab.",
                "update_modal.show_original": "Original (EN)",
                "update_modal.show_translated": "Traduit",
                "update_modal.translating_notes": "Traduction...",
                "update_modal.full_notes_hint": "Journal technique complet disponible dans Paramètres → Mises à jour.",
                "updates.subtitle_distribution": "Distribution Officielle & Synchro Moteur"
            ]
        case .it:
            return [
                "update_modal.upgrade_available": "Aggiornamento disponibile: v%@ → v%@",
                "update_modal.latest_release_label": "NxNative Launcher v%@ (Ultima versione)",
                "update_modal.highlights_tab": "Novità v%@",
                "update_modal.commits_tab": "Commit Git (%d)",
                "update_modal.default_summary": "Ultime correzioni, miglioramenti di compatibilità e aggiornamenti del motore da GitLab.",
                "update_modal.show_original": "Originale (EN)",
                "update_modal.show_translated": "Tradotto",
                "update_modal.translating_notes": "Traduzione...",
                "update_modal.full_notes_hint": "Changelog tecnico completo disponibile in Impostazioni → Aggiornamenti.",
                "updates.subtitle_distribution": "Distribuzione Ufficiale & Sync Motore"
            ]
        case .ja:
            return [
                "update_modal.upgrade_available": "アップデート利用可能: v%@ → v%@",
                "update_modal.latest_release_label": "NxNative Launcher v%@ (最新リリース)",
                "update_modal.highlights_tab": "v%@ ハイライト",
                "update_modal.commits_tab": "Git コミット (%d)",
                "update_modal.default_summary": "GitLab からの最新の修正、互換性向上、エンジン更新。",
                "update_modal.show_original": "原文 (EN)",
                "update_modal.show_translated": "翻訳済み",
                "update_modal.translating_notes": "翻訳中...",
                "update_modal.full_notes_hint": "詳細な技術変更履歴は「設定 → アップデート」で確認できます。",
                "updates.subtitle_distribution": "公式配布 & アップストリーム同期"
            ]
        case .ko:
            return [
                "update_modal.upgrade_available": "업데이트 가능: v%@ → v%@",
                "update_modal.latest_release_label": "NxNative Launcher v%@ (최신 릴리스)",
                "update_modal.highlights_tab": "v%@ 주요 내용",
                "update_modal.commits_tab": "Git 커밋 (%d)",
                "update_modal.default_summary": "GitLab의 최신 수정 사항, 게임 호환성 개선 및 엔진 업데이트.",
                "update_modal.show_original": "원본 (EN)",
                "update_modal.show_translated": "번역됨",
                "update_modal.translating_notes": "번역 중...",
                "update_modal.full_notes_hint": "전체 기술 변경 내역은 설정 → 업데이트에서 확인할 수 있습니다.",
                "updates.subtitle_distribution": "공식 배포 및 업스트림 엔진 동기화"
            ]
        case .pl:
            return [
                "update_modal.upgrade_available": "Dostępna aktualizacja: v%@ → v%@",
                "update_modal.latest_release_label": "NxNative Launcher v%@ (Najnowsze wydanie)",
                "update_modal.highlights_tab": "Nowości v%@",
                "update_modal.commits_tab": "Commity Git (%d)",
                "update_modal.default_summary": "Najnowsze poprawki, ulepszenia kompatybilności i aktualizacje silnika z GitLab.",
                "update_modal.show_original": "Oryginał (EN)",
                "update_modal.show_translated": "Przetłumaczone",
                "update_modal.translating_notes": "Tłumaczenie...",
                "update_modal.full_notes_hint": "Pełny techniczny dziennik zmian dostępny w Ustawienia → Aktualizacje.",
                "updates.subtitle_distribution": "Oficjalna Dystrybucja i Synchronizacja Silnika"
            ]
        case .ru:
            return [
                "update_modal.upgrade_available": "Доступно обновление: v%@ → v%@",
                "update_modal.latest_release_label": "NxNative Launcher v%@ (Последний релиз)",
                "update_modal.highlights_tab": "Главное в v%@",
                "update_modal.commits_tab": "Коммиты Git (%d)",
                "update_modal.default_summary": "Последние исправления, улучшения совместимости и обновления движка с GitLab.",
                "update_modal.show_original": "Оригинал (EN)",
                "update_modal.show_translated": "Переведено",
                "update_modal.translating_notes": "Перевод...",
                "update_modal.full_notes_hint": "Полный технический список изменений доступен в Настройки → Обновления.",
                "updates.subtitle_distribution": "Официальная сборка и синхронизация движка"
            ]
        case .sv:
            return [
                "update_modal.upgrade_available": "Uppdatering tillgänglig: v%@ → v%@",
                "update_modal.latest_release_label": "NxNative Launcher v%@ (Senaste versionen)",
                "update_modal.highlights_tab": "v%@ Höjdpunkter",
                "update_modal.commits_tab": "Git-commits (%d)",
                "update_modal.default_summary": "Senaste buggfixarna, spelkompatibilitet och motoruppdateringar från GitLab.",
                "update_modal.show_original": "Original (EN)",
                "update_modal.show_translated": "Översatt",
                "update_modal.translating_notes": "Översätter...",
                "update_modal.full_notes_hint": "Fullständig teknisk ändringslogg finns i Inställningar → Uppdateringar.",
                "updates.subtitle_distribution": "Officiell distribution & motorsynkronisering"
            ]
        case .zhHans:
            return [
                "update_modal.upgrade_available": "有可用更新: v%@ → v%@",
                "update_modal.latest_release_label": "NxNative Launcher v%@ (最新版本)",
                "update_modal.highlights_tab": "v%@ 亮点",
                "update_modal.commits_tab": "Git 提交 (%d)",
                "update_modal.default_summary": "来自 GitLab 的最新修复、游戏兼容性改进和引擎更新。",
                "update_modal.show_original": "原文 (EN)",
                "update_modal.show_translated": "已翻译",
                "update_modal.translating_notes": "正在翻译...",
                "update_modal.full_notes_hint": "完整技术更新日志可在 设置 → 更新 中查看。",
                "updates.subtitle_distribution": "官方分发与上游引擎同步"
            ]
        case .zhHant:
            return [
                "update_modal.upgrade_available": "有可用更新: v%@ → v%@",
                "update_modal.latest_release_label": "NxNative Launcher v%@ (最新版本)",
                "update_modal.highlights_tab": "v%@ 重點摘要",
                "update_modal.commits_tab": "Git 提交 (%d)",
                "update_modal.default_summary": "來自 GitLab 的最新修復、遊戲相容性改進與引擎更新。",
                "update_modal.show_original": "原文 (EN)",
                "update_modal.show_translated": "已翻譯",
                "update_modal.translating_notes": "正在翻譯...",
                "update_modal.full_notes_hint": "完整技術更新日誌可在 設定 → 更新 中查看。",
                "updates.subtitle_distribution": "官方分發與上游引擎同步"
            ]
        }
    }
}
