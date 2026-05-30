/// German translations for Binge Study
library;

const translationsDe = {
  // ============================================================
  // COMMON - Shared across multiple features
  // ============================================================
  'cancel': 'Abbrechen',
  'change': 'Ändern',
  'save': 'Speichern',
  'delete': 'Löschen',
  'back': 'Zurück',
  'finish': 'Beenden',
  'error': 'Fehler: ',
  'error_loading_question': 'Fehler beim Laden der Frage',
  'choose_avatar': 'Avatar wählen',
  'tap_below': 'Tippe unten',
  'true_option': 'Wahr',
  'false_option': 'Falsch',
  'no_topics_provided': 'Keine Themen angegeben',
  'past': 'VERGANGEN',
  // Loading tips
  'tip_be_precise': 'Tipp: Sei präzise für relevante Fragen',
  'tip_combine_topics': 'Tipp: Kombiniere Themen für einzigartige Verbindungen',
  'tip_use_subfields':
      "Tipp: Nutze spezifische Teilgebiete wie 'Organische Chemie'",
  'tip_practice_varied':
      'Tipp: Übe regelmäßig mit verschiedenen Schwierigkeitsgraden',
  'tip_review_solutions':
      'Tipp: Überprüfe die Lösungen, um aus Fehlern zu lernen',
  'tip_explain_answers':
      'Tipp: Erkläre dir die Antworten zuerst selbst',
  'tip_focus_weak': 'Tipp: Konzentriere dich gezielt auf deine Schwächen',

  // ============================================================
  // NAVIGATION - Bottom navigation and routing
  // ============================================================
  'nav_learn': 'Lernen',
  'nav_exams': 'Prüfungen',
  'nav_maps': 'Karten',
  'nav_trophies': 'Trophäen',

  // ============================================================
  // LEARN - Study session and quiz features
  // ============================================================
  'hint': 'Thema eingeben...',
  'question': 'Frage',
  'score': 'Dein Ergebnis: ',
  'try_again': 'Hauptmenü',
  'Warmup': 'Aufwärmen',
  'Beginner': 'Anfänger',
  'Intermediate': 'Fortgeschritten',
  'Advanced': 'Weit Fortgeschritten',
  'Adult': 'Fortgeschritten',
  'Expert': 'Experte',
  'swipe': 'Wischen',
  'solution': 'Lösung',
  'outstanding': 'Hervorragend!',
  'good_job': 'Gut Gemacht!',
  'keep_practicing': 'Weiter Üben!',
  'add_topic': '+ Weiteres Thema hinzufügen',
  'topic_limit': 'Themenlimit Erreicht',
  'answer_first': 'Erst antworten',
  'correct_answer': 'RICHTIGE ANTWORT',
  'type_answer': 'Deine Antwort eingeben...',
  'submit_answer': 'Absenden',
  'model_answer': 'Richtige Antwort',
  'select_answers': 'Wähle alle zutreffenden aus',
  'hold_drag_reorder': 'Halten & ziehen zum Sortieren',
  'confirm_selection': 'Bestätigen',
  'finish_quiz_title': 'Quiz Beenden?',
  'finish_quiz_message':
      'Bist du sicher, dass du beenden möchtest? Dein Fortschritt wird gespeichert und du siehst deine Ergebnisse.',
  // From File feature
  'from_file': 'Aus Datei',
  'from_file_title': 'Aus Datei Importieren',
  'from_file_desc':
      'Lade eine Prüfung, einen Lehrplan oder Lernmaterial hoch, um automatisch Themen zu extrahieren',
  'from_file_formats': 'Unterstützt: PDF, PNG, JPG, WEBP',
  'from_file_select': 'Datei Auswählen',
  'from_file_analyzing': 'Dein Dokument wird analysiert...',
  'from_file_extracting': 'Themen werden mit KI extrahiert',
  'from_file_extracting_text': 'Text wird aus Dokument extrahiert...',
  'from_file_processing_chunk': 'Abschnitt {current} von {total} wird analysiert...',
  'from_file_merging_results': 'Ergebnisse werden zusammengeführt...',
  'from_file_success': 'Themen Extrahiert',
  'from_file_topics': 'Themen Gefunden',
  'from_file_create_exam': 'Prüfung Erstellen & Lernen',
  'from_file_error': 'Datei konnte nicht analysiert werden',
  'retry': 'Erneut Versuchen',
  // Camera feature
  'take_photo': 'Foto Aufnehmen',
  'from_gallery': 'Aus Galerie Wählen',

  // ============================================================
  // EXAMS - Exam tracking and preparation
  // ============================================================
  'create_exam': 'Prüfung Erstellen',
  'add_exam': 'Prüfung hinzufügen',
  'exam_singular': 'Prüfung',
  'exam_plural': 'Prüfungen',
  'edit_exam': 'Prüfung Bearbeiten',
  'exam_name': 'Prüfungsname',
  'exam_name_hint': 'z.B. Physik Zwischenprüfung',
  'no_date': 'Kein Datum gesetzt',
  'subtopics': 'Unterthemen',
  'subtopics_hint': 'z.B. Quantenmechanik',
  'max_subtopics': 'Maximal 5 Unterthemen',
  'preparedness': 'Vorbereitung',
  'no_exams': 'Noch Keine Prüfungen',
  'no_exams_desc':
      'Erstelle deine erste Prüfung, um deinen Vorbereitungsfortschritt zu verfolgen',
  'days_until': 'Tage bis',
  'today': 'Heute!',
  'tomorrow': 'Morgen',
  'delete_exam': 'Prüfung Löschen',
  'delete_exam_confirm': 'Bist du sicher, dass du diese Prüfung löschen möchtest?',
  // Exam Detail Page
  'questions': 'Fragen',
  // Preparedness tiers
  // Exam form
  'create_exam_desc': 'Füge eine Prüfung hinzu, um deine Vorbereitung zu verfolgen',
  'edit_exam_desc': 'Aktualisiere deine Prüfungsdetails',
  'error_exam_name_required': 'Bitte gib einen Prüfungsnamen ein',
  'error_subtopic_required': 'Bitte füge mindestens ein Unterthema hinzu',
  'error_save_exam':
      'Prüfung konnte nicht gespeichert werden. Bitte versuche es erneut.',
  'error_delete_exam':
      'Prüfung konnte nicht gelöscht werden. Bitte versuche es erneut.',

  // ============================================================
  // STATS - Statistics and analytics
  // ============================================================
  'accuracy': 'Genauigkeit',
  'correct_short': 'richtig',
  'wrong_short': 'falsch',
  'total_short': 'gesamt',
  'analyzing': 'Analysiere...',
  'generating': 'Generiere...',
  // XP and Level
  'xp': 'XP',
  'xp_to_level': 'bis Level',
  'sessions': 'Sitzungen',
  // Daily Challenges
  'daily_challenges': 'Tägliche Herausforderungen',
  'no_challenges_today': 'Heute keine Herausforderungen',
  // Challenge titles
  'challenge_warm_up': 'Aufwärmen',
  'challenge_quick_win': 'Schneller Sieg',
  'challenge_get_going': 'Loslegen',
  'challenge_keep_rolling': 'Weiter So',
  'challenge_sharp_mind': 'Scharfer Verstand',
  'challenge_double_up': 'Doppelter Einsatz',
  'challenge_power_hour': 'Power-Stunde',
  'challenge_ace_it': 'Meistere Es',
  'challenge_flawless': 'Makellos',
  // Challenge descriptions
  'challenge_answer_n': 'Beantworte {n} Fragen',
  'challenge_get_n_right': 'Beantworte {n} richtig',
  'challenge_start_session': 'Starte eine Sitzung',
  'challenge_complete_n_sessions': 'Schließe {n} Sitzungen ab',
  'challenge_perfect_session': 'Erziele 100% in einer Sitzung',
  // Daily Goal
  'theme_title': 'Wähle Dein Design',
  'theme_subtitle': 'Wähle den Stil, der dir am besten gefällt',
  'theme_dark': 'Dunkel',
  'theme_dark_desc': 'Augenschonend, perfekt zum Lernen am Abend',
  'theme_light': 'Hell',
  'theme_light_desc': 'Klar und hell für konzentriertes Lernen am Tag',
  'theme_auto': 'Auto',
  'theme_auto_desc': 'Passt sich dem aktuellen Design deines Geräts an',
  'theme_mode': 'Design',
  'goal_title': 'Setze Dein Tagesziel',
  'goal_casual': 'Entspannt',
  'goal_casual_desc': 'Leichte tägliche Wiederholung',
  'goal_regular': 'Regelmäßig',
  'goal_regular_desc': 'Stetige tägliche Übung',
  'goal_serious': 'Ernsthaft',
  'goal_serious_desc': 'Engagierter Lerner',
  'goal_intense': 'Intensiv',
  'goal_intense_desc': 'Maximale Ergebnisse',
  'goal_questions_per_day': '{n} Fragen/Tag',
  'daily_goal': 'Tagesziel',
  'questions_short': 'Fragen',
  'goal_reached': 'Ziel erreicht!',
  'goal_progress_title': 'Tagesfortschritt',
  // Trend card
  // SRS Health card
  // Stats card

  // ============================================================
  // ACHIEVEMENTS - Trophies and achievements
  // ============================================================
  'achievements': 'Erfolge',
  // Profile section
  'streak': 'Serie',
  'day_streak': 'Tag',
  'days_streak': 'Tage',
  'unlocked': 'freigeschaltet',
  'earned': 'Verdient',
  'locked': 'Gesperrt',
  'progress_complete': 'Abgeschlossen',
  'achievement_unlocked': 'Erfolg Freigeschaltet!',
  'completed': 'Abgeschlossen',
  'progress': 'Fortschritt',
  'category_mastery': 'Meisterschaft',
  'category_dedication': 'Hingabe',
  'category_consistency': 'Beständigkeit',
  'category_perfection': 'Perfektion',
  'category_explorer': 'Entdecker',
  // Mastery achievements
  'ach_first_spark': 'Erster Funke',
  'ach_correct_5_desc': 'Beantworte 5 Fragen richtig',
  'ach_rising_star': 'Aufsteigender Stern',
  'ach_correct_25_desc': 'Beantworte 25 Fragen richtig',
  'ach_centurion': 'Zenturio',
  'ach_correct_100_desc': 'Beantworte 100 Fragen richtig',
  'ach_sage': 'Weiser',
  'ach_correct_500_desc': 'Beantworte 500 Fragen richtig',
  'ach_enlightened': 'Erleuchtet',
  'ach_correct_2000_desc': 'Beantworte 2000 Fragen richtig',
  // Dedication achievements
  'ach_first_step': 'Erster Schritt',
  'ach_sessions_1_desc': 'Schließe deine erste Sitzung ab',
  'ach_committed': 'Engagiert',
  'ach_sessions_10_desc': 'Schließe 10 Lernsitzungen ab',
  'ach_devoted': 'Hingegeben',
  'ach_sessions_50_desc': 'Schließe 50 Lernsitzungen ab',
  'ach_scholar': 'Gelehrter',
  'ach_sessions_200_desc': 'Schließe 200 Lernsitzungen ab',
  'ach_grandmaster': 'Großmeister',
  'ach_sessions_1000_desc': 'Schließe 1000 Lernsitzungen ab',
  // Consistency achievements
  'ach_double_down': 'Doppelter Einsatz',
  'ach_streak_2_desc': 'Halte eine 2-Tage-Serie',
  'ach_week_warrior': 'Wochenkrieger',
  'ach_streak_7_desc': 'Halte eine 7-Tage-Serie',
  'ach_monthly_master': 'Monatsmeister',
  'ach_streak_30_desc': 'Halte eine 30-Tage-Serie',
  'ach_unstoppable': 'Unaufhaltsam',
  'ach_streak_100_desc': 'Halte eine 100-Tage-Serie',
  'ach_eternal_flame': 'Ewige Flamme',
  'ach_streak_365_desc': 'Halte eine 365-Tage-Serie',
  // Perfection achievements
  'ach_flawless': 'Makellos',
  'ach_perfect_1_desc': 'Schließe 1 perfekte Sitzung ab',
  'ach_precision': 'Präzision',
  'ach_perfect_5_desc': 'Schließe 5 perfekte Sitzungen ab',
  'ach_perfectionist': 'Perfektionist',
  'ach_perfect_25_desc': 'Schließe 25 perfekte Sitzungen ab',
  'ach_immaculate': 'Tadellos',
  'ach_perfect_100_desc': 'Schließe 100 perfekte Sitzungen ab',
  'ach_transcendent': 'Transzendent',
  'ach_perfect_500_desc': 'Schließe 500 perfekte Sitzungen ab',
  // Explorer achievements
  'ach_curious': 'Neugierig',
  'ach_questions_10_desc': 'Beantworte 10 Fragen',
  'ach_inquisitive': 'Wissbegierig',
  'ach_questions_50_desc': 'Beantworte 50 Fragen',
  'ach_adventurer': 'Abenteurer',
  'ach_questions_250_desc': 'Beantworte 250 Fragen',
  'ach_voyager': 'Weltenbummler',
  'ach_questions_1000_desc': 'Beantworte 1000 Fragen',
  'ach_infinite_mind': 'Unendlicher Geist',
  'ach_questions_5000_desc': 'Beantworte 5000 Fragen',

  // ============================================================
  // PREMIUM - Subscription and paywall
  // ============================================================
  'continue': 'Weiter',
  'purchase_failed': 'Kauf fehlgeschlagen. Bitte versuche es erneut.',
  'restore_failed': 'Keine Käufe zum Wiederherstellen.',
  // New premium dialog
  // Document upload (Premium feature)
  // Premium carousel slides
  // Premium active state
  // Congratulations screen

  // ============================================================
  // STREAK CELEBRATION - Full-screen streak overlay
  // ============================================================
  'streak_celebrate_building': 'Du baust eine Gewohnheit auf!',
  'streak_celebrate_rolling': 'Du bist auf einer Erfolgswelle!',
  'streak_celebrate_week': 'Fast eine ganze Woche!',
  'streak_celebrate_dedicated': 'Unglaubliche Hingabe!',
  'streak_celebrate_month': 'Unaufhaltsam! Weiter so!',
  'streak_celebrate_legend': 'Legendäres Engagement!',
  'streak_celebrate_year': 'Ein ganzes Jahr! Du bist ein Meister!',
  'streak_celebrate_continue': 'Weiter',

  // ============================================================
  // REFERRAL - Referral system
  // ============================================================

  // ============================================================
  // RATE APP - In-app review prompt
  // ============================================================

  // ============================================================
  // SETTINGS - App settings and preferences
  // ============================================================
  'settings': 'Einstellungen',
  'app_section': 'App',
  'sound': 'Ton',
  'haptics': 'Haptik',
  'text_scale': 'Textgröße',
  'language': 'Sprache',
  // Notifications
  'reminders': 'Erinnerungen',
  'notification_time': 'Erinnerungszeit',
  'notifications_off_system':
      'Benachrichtigungen in den Systemeinstellungen deaktiviert',
  'clear_cache': 'Cache Leeren',
  'cache_cleared': 'Cache geleert',
  'clear': 'Leeren',
  'cached_questions_count': '{n} Einträge',
  'clear_cache_confirm':
      'Alle zwischengespeicherten Fragen und Lösungen werden gelöscht. Fortfahren?',
  // Subscription management

  // ============================================================
  // SRS - Spaced Repetition System
  // ============================================================
  'no_reviews_due':
      'Keine Wiederholungen fällig. Lerne weiter, um deinen Stapel aufzubauen.',
  'start_review': 'Wiederholung Starten',
  'review_complete': 'Wiederholung Abgeschlossen!',
  'reviewed': 'Wiederholt',
  'done': 'Fertig',
  'exit_review': 'Wiederholung Beenden?',
  'exit_review_message': 'Dein Fortschritt wurde gespeichert.',
  'remaining': 'verbleibend',
  'exit': 'Beenden',
  // Quick quiz from review cards
  'cards_to_review': 'Karten zu wiederholen',
  'due_now': 'fällig',

  // ============================================================
  // ONBOARDING
  // ============================================================
  'onboarding_choose_language': 'Wähle deine Sprache',
  'onboarding_profile_title': 'Lass uns dich kennenlernen',
  'onboarding_profile_subtitle':
      'Dein Name erscheint bei Erfolgen und geteilten Ergebnissen',
  'onboarding_first_name': 'Vorname',
  'onboarding_last_name': 'Nachname',
  'onboarding_add_avatar': 'Avatar hinzufügen',
  'onboarding_tap_to_change': 'Tippen zum Ändern',
  'onboarding_continue': 'Weiter',
  // Premium onboarding page
  // Premium feature highlights
  // Subscription required screen
  'onboarding_enter_first_name':
      'Bitte gib deinen Vornamen ein, um fortzufahren',
  'onboarding_hello': 'Hallo',
  'onboarding_welcome_tagline': 'Lass uns mit dem Lernen beginnen',
  // Hook Mini App
  'hook_title': 'Was lernst du gerade?',
  'hook_subtitle': 'Gib ein Thema ein und probiere ein schnelles Quiz',
  'hook_generate': 'Quiz erstellen',
  'hook_loading': 'Dein Quiz wird erstellt...',
  'hook_loading_tip': 'KI erstellt Fragen speziell für dich',
  'hook_results_title': 'Quiz abgeschlossen!',
  'hook_score_perfect': 'Perfekt! Du bist ein Naturtalent!',
  'hook_score_great': 'Beeindruckend! Fast perfekt!',
  'hook_score_good': 'Guter Anfang! Weiter so!',
  'hook_score_ok': 'Guter Versuch! Übung macht den Meister',
  'hook_score_low': 'Jeder Experte war einmal Anfänger',
  'hook_continue': 'Weiter',
  'hook_skip': 'Überspringen',
  'hook_error_network': 'Keine Internetverbindung. Bitte erneut versuchen.',
  'hook_error_generation': 'Fragen konnten nicht erstellt werden. Versuche ein anderes Thema.',
  'hook_studies_prefix': '{name} lernt',

  // ============================================================
  // ROADMAPS - Study roadmaps feature
  // ============================================================
  'roadmaps': 'Lernpfade',
  'search_roadmaps': 'Lernpfade durchsuchen...',
  'no_results': 'Keine Ergebnisse gefunden',
  'sections': 'Abschnitte',
  'topics': 'Themen',
  'study': 'Lernen',
  'preparedness_explanation':
      'Dein Vorbereitungsgrad basiert auf Übung und Genauigkeit. Mehr richtig beantwortete Fragen führen zu höherer Vorbereitung.',
  'got_it': 'Verstanden',
  'started': 'Begonnen',
  'explore': 'Entdecken',
  'no_started_roadmaps':
      'Noch keine Lernpfade begonnen. Entdecke und fang an zu lernen!',
  'use_topics': 'Themen Verwenden',

  // ============================================================
  // ROADMAP CONTENT - Names, descriptions, and categories
  // ============================================================
  // Categories
  'category_social_sciences': 'Sozialwissenschaften',
  'category_science': 'Naturwissenschaften',
  'category_mathematics': 'Mathematik',
  'category_technology': 'Technologie',
  'category_humanities': 'Geisteswissenschaften',
  'category_business': 'Wirtschaft',
  'category_languages': 'Sprachen',
  'category_exams': 'Prüfungen',

  // Roadmap: Psychology 101
  // Roadmap: Introduction to Biology
  // Roadmap: Calculus I
  // Roadmap: Microeconomics
  // Roadmap: Intro to Computer Science

  // ============================================================
  // AUTH & SYNC
  // ============================================================
  'auth_error_generic': 'Etwas ist schiefgelaufen. Bitte versuche es erneut.',

  // Social
  'notifications': 'Benachrichtigungen',

  // Privacy & compliance settings

  // ============================================================
  // TIME FORMATTING - Compact relative time for cards/lists
  // ============================================================

  // ============================================================
  // FORECAST - Review deck forecast day labels
  // ============================================================

  // ============================================================
  // UI LABELS - Misc UI strings
  // ============================================================
  'level_short': 'Lv.',
  'error_share_failed': 'Teilen fehlgeschlagen',

  // ============================================================
  // SHAREABLE CARD LABELS - Share card images
  // ============================================================

  // ============================================================
  // NOTIFICATIONS - Push notification titles and bodies
  // ============================================================
  'notif_exam_7_days_title': 'Prüfung in 7 Tagen',
  'notif_exam_7_days_body':
      '{name} rückt näher! Zeit, mit der Wiederholung zu beginnen.',
  'notif_exam_3_days_title': 'Prüfung in 3 Tagen',
  'notif_exam_3_days_body':
      '{name} ist fast da! Konzentriere dich auf schwache Bereiche.',
  'notif_exam_tomorrow_title': 'Prüfung morgen!',
  'notif_exam_tomorrow_body':
      '{name} ist morgen. Zeit für die letzte Wiederholung!',
  'notif_streak_title': 'Halte deine Serie am Leben!',
  'notif_streak_body':
      'Du hast heute noch nicht gelernt. Brich deine Serie nicht ab!',
  'notif_streak_title_2': 'Deine Serie wartet!',
  'notif_streak_body_2': 'Eine kurze Sitzung genügt. Bleib am Ball!',
  'notif_streak_title_3': 'Jetzt nicht aufhören!',
  'notif_streak_body_3': 'Du machst das toll. Öffne die App und halte deine Serie!',
  'notif_streak_title_4': '5 Minuten reichen aus',
  'notif_streak_body_4': 'Schütze deine Serie mit einer kurzen Lernsitzung heute.',
  'notif_streak_title_5': 'Noch Zeit zum Lernen!',
  'notif_streak_body_5': 'Deine Serie steht auf dem Spiel. Lerne noch vor Tagesende!',
  'notif_challenge_title': 'Neue tägliche Herausforderungen!',
  'notif_challenge_body':
      'Neue Herausforderungen warten auf dich. Kannst du alle schaffen?',
  'notif_challenge_title_2': 'Die Herausforderungen von heute sind bereit!',
  'notif_challenge_body_2': 'Neue Fragen warten auf dich. Probier es aus!',
  'notif_challenge_title_3': 'Bereit dich zu testen?',
  'notif_challenge_body_3': 'Deine täglichen Herausforderungen sind neu. Los geht\'s!',
  'notif_challenge_title_4': 'Fordere dich heute heraus!',
  'notif_challenge_body_4': 'Schau, wie viel du schon gelernt hast. Neue Aufgaben sind da!',
  'notif_challenge_title_5': 'Zeit aufzusteigen!',
  'notif_challenge_body_5': 'Die Herausforderungen von heute sind da. Sammle XP und schärfe dein Wissen!',
  'notif_review_title': 'Karten bereit zur Wiederholung!',
  'notif_review_body': 'Du hast fällige Karten. Eine kurze Wiederholung hält das Wissen frisch!',
  'notif_review_title_2': 'Zeit zum Wiederholen!',
  'notif_review_body_2': 'Stärke dein Gedächtnis — deine Wiederholungskarten warten.',
  'notif_review_title_3': 'Vergiss die Wiederholung nicht!',
  'notif_review_body_3': 'Verteiltes Wiederholen funktioniert am besten, wenn du pünktlich übst.',

  // ============================================================
  // ERROR MESSAGES - User-facing API and service errors
  // ============================================================
  'error_quota_exceeded':
      'API-Kontingent überschritten. Bitte versuche es später erneut.',
  'error_network':
      'Netzwerkfehler. Bitte überprüfe deine Verbindung.',
  'error_timeout':
      'Zeitüberschreitung. Bitte versuche es erneut.',
  'error_service_unavailable':
      'Dienst vorübergehend nicht verfügbar. Bitte versuche es erneut.',
  'error_ai_no_content':
      'KI konnte keinen Inhalt generieren. Bitte versuche ein anderes Thema.',
  'error_content_blocked':
      'Dieser Inhalt ist in unserer App nicht verfügbar. Bitte wähle ein Bildungsthema.',
  'error_safety_filter':
      'Thema durch Sicherheitsfilter eingeschränkt. Bitte versuche ein anderes Thema.',
  'error_recitation':
      'Inhalt zu ähnlich zu bestehenden Quellen. Bitte formuliere deine Anfrage um.',
  'error_empty_response':
      'KI-Antwort war leer. Bitte versuche es erneut.',
  'error_invalid_format':
      'KI hat ein leeres oder ungültiges Format zurückgegeben.',
  'error_invalid_structure':
      'KI hat ein ungültiges Format zurückgegeben (Strukturfehler).',
  'error_no_internet':
      'Keine Internetverbindung. Bitte überprüfe dein Netzwerk und versuche es erneut.',
  'error_exam_no_subtopics': 'Prüfung hat keine Unterthemen',

  // ============================================================
  // MISSING TRANSLATIONS - Previously hardcoded strings
  // ============================================================
  // Solution view
  'solution_ai_subtitle': 'KI-gestützte Erklärung',
  'solution_generating': 'Erklärung wird generiert...',
  // Error fallbacks
  'error_unknown': 'Unbekannter Fehler',
  // Rate limiter
  'error_rate_limit_wait':
      'Bitte warte einen Moment, bevor du eine weitere Anfrage stellst.',
  'error_rate_limit_minute':
      'Anfragelimit erreicht. Bitte warte eine Minute, bevor du es erneut versuchst.',
  'error_rate_limit_hour':
      'Stündliches Limit erreicht. Bitte versuche es später erneut.',
  'error_rate_limit_day':
      'Tageslimit erreicht. Bitte versuche es morgen erneut.',
  'error_session_limit':
      'Sitzungslimit erreicht. Bitte warte, bevor du eine neue Lernsitzung startest.',
  'error_max_questions':
      'Maximale Fragenanzahl für diese Sitzung erreicht. Bitte starte eine neue Sitzung.',
  // Daily question limit
  'daily_limit_reached':
      'Du hast dein tägliches Fragenlimit erreicht. Komm morgen wieder oder upgrade!',
  // Auth errors
  'error_auth_failed': 'Authentifizierung fehlgeschlagen',
  // Exam file
  'error_pdf_encrypted':
      'Diese PDF ist passwortgeschützt und kann nicht verarbeitet werden.',
  'error_file_too_large':
      'Datei ist zu groß. Maximale Größe ist 10 MB.',
  'error_too_many_pages':
      'PDF hat zu viele Seiten. Maximal 25 Seiten erlaubt.',
  // Attachments
  'attachments': 'Anhänge',
  'add_attachment': 'Datei hinzufügen',
  'max_attachments': 'Maximal {count} Dateien pro Prüfung',
  'camera': 'Kamera',
  'gallery': 'Galerie',
  'file': 'Datei',
  'analyzing_attachments': 'Anhanginhalt wird analysiert...',
  'extraction_retry_success': 'Anhang erfolgreich erneut analysiert',
  'extraction_retry_failed': 'Anhang konnte nicht erneut analysiert werden',
  // AI topic generation
  'ai_generate_topics': 'KI-Themen',
  'error_generate_topics': 'Themen konnten nicht generiert werden',
  'error_name_required_for_ai': 'Gib zuerst einen Prüfungsnamen ein',
  // Profile hints
  'hint_first_name': 'Vorname',
  'hint_last_name': 'Nachname',
  // XP Level titles
  'xp_level_newcomer': 'Neuling',
  'xp_level_student': 'Student',
  'xp_level_learner': 'Lernender',
  'xp_level_apprentice': 'Lehrling',
  'xp_level_scholar': 'Gelehrter',
  'xp_level_achiever': 'Leistungsträger',
  'xp_level_expert': 'Experte',
  'xp_level_master': 'Meister',
  'xp_level_grandmaster': 'Großmeister',
  'xp_level_legend': 'Legende',
  'xp_level_mythic': 'Mythisch',
  'xp_level_transcendent': 'Transzendent',
  'xp_level_enlightened': 'Erleuchtet',
  'xp_level_sage': 'Weiser',
  'xp_level_oracle': 'Orakel',
  'xp_level_visionary': 'Visionär',
  'xp_level_luminary': 'Koryphäe',
  'xp_level_paragon': 'Vorbild',
  'xp_level_titan': 'Titan',
  'xp_level_apex': 'Gipfel',
  'xp_level_apex_n': 'Gipfel {n}',

  // Onboarding agreement (COPPA / Apple Nov 2025)
  'agreement_accept': 'Zustimmen & Weiter',
};

/// Localized subject examples for German
const localizedSubjectsDe = [
  'Quantenmechanik',
  'Weltgeschichte',
  'Organische Chemie',
  'Mikroökonomie',
  'Analysis',
  'Psychologie',
  'Kunstgeschichte',
  'Informatik',
  'Molekularbiologie',
  'Philosophie',
  'Deutsche Literatur',
  'Astronomie',
  'Soziologie',
  'Musiktheorie',
  'Politikwissenschaft',
  'Linguistik',
  'Maschinelles Lernen',
  'Menschliche Anatomie',
  'Verfassungsrecht',
  'Statistik',
  'Umweltwissenschaften',
  'Grafikdesign',
  'Neurowissenschaften',
  'Antikes Rom',
  'Unternehmertum',
  'Deutsche Grammatik',
];
