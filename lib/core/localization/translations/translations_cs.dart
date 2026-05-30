/// Czech translations for Binge Study
library;

const translationsCs = {
  // ============================================================
  // COMMON - Shared across multiple features
  // ============================================================
  'cancel': 'Zrušit',
  'change': 'Změnit',
  'save': 'Uložit',
  'delete': 'Smazat',
  'back': 'Zpět',
  'finish': 'Dokončit',
  'error': 'Chyba: ',
  'error_loading_question': 'Chyba při načítání otázky',
  'choose_avatar': 'Vybrat avatar',
  'tap_below': 'Klepněte níže',
  'true_option': 'Pravda',
  'false_option': 'Nepravda',
  'no_topics_provided': 'Nebyla zadána žádná témata',
  'past': 'MINULÉ',
  // Loading tips
  'tip_be_precise': 'Tip: Buďte přesní pro relevantnější otázky',
  'tip_combine_topics': 'Tip: Kombinujte témata pro unikátní propojení',
  'tip_use_subfields': 'Tip: Používejte konkrétní obory jako „Organická chemie"',
  'tip_practice_varied': 'Tip: Procvičujte často a s různou obtížností',
  'tip_review_solutions': 'Tip: Prostudujte si řešení a poučte se z chyb',
  'tip_explain_answers': 'Tip: Nejprve si odpovědi vysvětlete sami',
  'tip_focus_weak': 'Tip: Zaměřte se na slabé stránky',

  // ============================================================
  // NAVIGATION - Bottom navigation and routing
  // ============================================================
  'nav_learn': 'Učení',
  'nav_exams': 'Zkoušky',
  'nav_maps': 'Mapy',
  'nav_trophies': 'Trofeje',

  // ============================================================
  // LEARN - Study session and quiz features
  // ============================================================
  'hint': 'Zadejte téma...',
  'question': 'Otázka',
  'score': 'Vaše skóre: ',
  'try_again': 'Hlavní menu',
  'Warmup': 'Rozcvička',
  'Beginner': 'Začátečník',
  'Intermediate': 'Středně pokročilý',
  'Advanced': 'Pokročilý',
  'Adult': 'Středně pokročilý',
  'Expert': 'Expert',
  'swipe': 'Přejeďte',
  'solution': 'Řešení',
  'outstanding': 'Vynikající!',
  'good_job': 'Dobrá práce!',
  'keep_practicing': 'Pokračujte v procvičování!',
  'add_topic': '+ Přidat další téma',
  'topic_limit': 'Dosažen limit témat',
  'answer_first': 'Nejprve odpovězte',
  'correct_answer': 'SPRÁVNÁ ODPOVĚĎ',
  'type_answer': 'Zadejte svou odpověď...',
  'submit_answer': 'Odeslat',
  'model_answer': 'Správná odpověď',
  'select_answers': 'Vyberte všechny správné odpovědi',
  'hold_drag_reorder': 'Podržte a přetáhněte pro seřazení',
  'confirm_selection': 'Potvrdit',
  'finish_quiz_title': 'Ukončit kvíz?',
  'finish_quiz_message':
      'Opravdu chcete ukončit? Váš pokrok bude uložen a uvidíte své výsledky.',
  // From File feature
  'from_file': 'Ze souboru',
  'from_file_title': 'Import ze souboru',
  'from_file_desc':
      'Nahrajte zkoušku, sylabus nebo studijní materiál pro automatické rozpoznání témat',
  'from_file_formats': 'Podporované: PDF, PNG, JPG, WEBP',
  'from_file_select': 'Vybrat soubor',
  'from_file_analyzing': 'Analyzuji váš dokument...',
  'from_file_extracting': 'Rozpoznávání témat pomocí AI',
  'from_file_extracting_text': 'Extrahuji text z dokumentu...',
  'from_file_processing_chunk': 'Analyzuji sekci {current} z {total}...',
  'from_file_merging_results': 'Slučuji výsledky...',
  'from_file_success': 'Témata rozpoznána',
  'from_file_topics': 'Nalezená témata',
  'from_file_create_exam': 'Vytvořit zkoušku a studovat',
  'from_file_error': 'Nepodařilo se analyzovat soubor',
  'retry': 'Zkusit znovu',
  // Camera feature
  'take_photo': 'Vyfotit',
  'from_gallery': 'Vybrat z galerie',

  // ============================================================
  // EXAMS - Exam tracking and preparation
  // ============================================================
  'create_exam': 'Vytvořit zkoušku',
  'add_exam': 'Přidat zkoušku',
  'exam_singular': 'zkouška',
  'exam_plural': 'zkoušky',
  'edit_exam': 'Upravit zkoušku',
  'exam_name': 'Název zkoušky',
  'exam_name_hint': 'např. Fyzika – pololetní test',
  'no_date': 'Datum nenastaveno',
  'subtopics': 'Podtémata',
  'subtopics_hint': 'např. Kvantová mechanika',
  'max_subtopics': 'Maximálně 5 podtémat',
  'preparedness': 'Připravenost',
  'no_exams': 'Zatím žádné zkoušky',
  'no_exams_desc': 'Vytvořte první zkoušku pro sledování pokroku v přípravě',
  'days_until': 'dní do',
  'today': 'Dnes!',
  'tomorrow': 'Zítra',
  'delete_exam': 'Smazat zkoušku',
  'delete_exam_confirm': 'Opravdu chcete smazat tuto zkoušku?',
  // Exam Detail Page
  'questions': 'otázky',
  // Preparedness tiers
  // Exam form
  'create_exam_desc': 'Přidejte zkoušku pro sledování přípravy',
  'edit_exam_desc': 'Aktualizujte detaily zkoušky',
  'error_exam_name_required': 'Zadejte prosím název zkoušky',
  'error_subtopic_required': 'Přidejte prosím alespoň jedno podtéma',
  'error_save_exam': 'Nepodařilo se uložit zkoušku. Zkuste to prosím znovu.',
  'error_delete_exam': 'Nepodařilo se smazat zkoušku. Zkuste to prosím znovu.',

  // ============================================================
  // STATS - Statistics and analytics
  // ============================================================
  'accuracy': 'Přesnost',
  'correct_short': 'správně',
  'wrong_short': 'špatně',
  'total_short': 'celkem',
  'analyzing': 'Analyzuji...',
  'generating': 'Generuji...',
  // XP and Level
  'xp': 'XP',
  'xp_to_level': 'do úrovně',
  'sessions': 'Relace',
  // Daily Challenges
  'daily_challenges': 'Denní výzvy',
  'no_challenges_today': 'Dnes žádné výzvy',
  // Challenge titles
  'challenge_warm_up': 'Rozcvička',
  'challenge_quick_win': 'Rychlá výhra',
  'challenge_get_going': 'Do toho',
  'challenge_keep_rolling': 'Pokračuj',
  'challenge_sharp_mind': 'Bystrá mysl',
  'challenge_double_up': 'Zdvojnásob',
  'challenge_power_hour': 'Hodina síly',
  'challenge_ace_it': 'Na jedničku',
  'challenge_flawless': 'Bezchybně',
  // Challenge descriptions
  'challenge_answer_n': 'Zodpovězte {n} otázek',
  'challenge_get_n_right': 'Získejte {n} správně',
  'challenge_start_session': 'Zahajte relaci',
  'challenge_complete_n_sessions': 'Dokončete {n} relací',
  'challenge_perfect_session': 'Dosáhněte 100 % v relaci',
  // Daily Goal
  'theme_title': 'Zvolte si motiv',
  'theme_subtitle': 'Vyberte si vzhled, který vám vyhovuje',
  'theme_dark': 'Tmavý',
  'theme_dark_desc': 'Šetrný k očím, ideální pro noční studium',
  'theme_light': 'Světlý',
  'theme_light_desc': 'Čistý a jasný pro denní soustředění',
  'theme_auto': 'Automatický',
  'theme_auto_desc': 'Přizpůsobí se nastavení vašeho zařízení',
  'theme_mode': 'Motiv',
  'goal_title': 'Nastavte si denní cíl',
  'goal_casual': 'Příležitostný',
  'goal_casual_desc': 'Lehké denní opakování',
  'goal_regular': 'Pravidelný',
  'goal_regular_desc': 'Pravidelné denní procvičování',
  'goal_serious': 'Seriózní',
  'goal_serious_desc': 'Odhodlaný student',
  'goal_intense': 'Intenzivní',
  'goal_intense_desc': 'Maximální výsledky',
  'goal_questions_per_day': '{n} otázek/den',
  'daily_goal': 'Denní cíl',
  'questions_short': 'otázky',
  'goal_reached': 'Cíl dosažen!',
  'goal_progress_title': 'Denní pokrok',
  // Trend card
  // SRS Health card
  // Stats card

  // ============================================================
  // ACHIEVEMENTS - Trophies and achievements
  // ============================================================
  'achievements': 'Úspěchy',
  // Profile section
  'streak': 'Série',
  'day_streak': 'den',
  'days_streak': 'dní',
  'unlocked': 'odemčeno',
  'earned': 'Získáno',
  'locked': 'Zamčeno',
  'progress_complete': 'Hotovo',
  'achievement_unlocked': 'Úspěch odemčen!',
  'completed': 'Dokončeno',
  'progress': 'Pokrok',
  'category_mastery': 'Mistrovství',
  'category_dedication': 'Oddanost',
  'category_consistency': 'Stálost',
  'category_perfection': 'Dokonalost',
  'category_explorer': 'Průzkumník',
  // Mastery achievements
  'ach_first_spark': 'První jiskra',
  'ach_correct_5_desc': 'Zodpovězte 5 otázek správně',
  'ach_rising_star': 'Vycházející hvězda',
  'ach_correct_25_desc': 'Zodpovězte 25 otázek správně',
  'ach_centurion': 'Centurion',
  'ach_correct_100_desc': 'Zodpovězte 100 otázek správně',
  'ach_sage': 'Mudrc',
  'ach_correct_500_desc': 'Zodpovězte 500 otázek správně',
  'ach_enlightened': 'Osvícený',
  'ach_correct_2000_desc': 'Zodpovězte 2000 otázek správně',
  // Dedication achievements
  'ach_first_step': 'První krok',
  'ach_sessions_1_desc': 'Dokončete svou první relaci',
  'ach_committed': 'Odhodlaný',
  'ach_sessions_10_desc': 'Dokončete 10 studijních relací',
  'ach_devoted': 'Oddaný',
  'ach_sessions_50_desc': 'Dokončete 50 studijních relací',
  'ach_scholar': 'Učenec',
  'ach_sessions_200_desc': 'Dokončete 200 studijních relací',
  'ach_grandmaster': 'Velmistr',
  'ach_sessions_1000_desc': 'Dokončete 1000 studijních relací',
  // Consistency achievements
  'ach_double_down': 'Zdvojnásob',
  'ach_streak_2_desc': 'Udržte 2denní sérii',
  'ach_week_warrior': 'Týdenní bojovník',
  'ach_streak_7_desc': 'Udržte 7denní sérii',
  'ach_monthly_master': 'Měsíční mistr',
  'ach_streak_30_desc': 'Udržte 30denní sérii',
  'ach_unstoppable': 'Nezastavitelný',
  'ach_streak_100_desc': 'Udržte 100denní sérii',
  'ach_eternal_flame': 'Věčný plamen',
  'ach_streak_365_desc': 'Udržte 365denní sérii',
  // Perfection achievements
  'ach_flawless': 'Bezchybný',
  'ach_perfect_1_desc': 'Dokončete 1 perfektní relaci',
  'ach_precision': 'Přesnost',
  'ach_perfect_5_desc': 'Dokončete 5 perfektních relací',
  'ach_perfectionist': 'Perfekcionista',
  'ach_perfect_25_desc': 'Dokončete 25 perfektních relací',
  'ach_immaculate': 'Bezvadný',
  'ach_perfect_100_desc': 'Dokončete 100 perfektních relací',
  'ach_transcendent': 'Transcendentní',
  'ach_perfect_500_desc': 'Dokončete 500 perfektních relací',
  // Explorer achievements
  'ach_curious': 'Zvědavý',
  'ach_questions_10_desc': 'Zodpovězte 10 otázek',
  'ach_inquisitive': 'Pátrající',
  'ach_questions_50_desc': 'Zodpovězte 50 otázek',
  'ach_adventurer': 'Dobrodruh',
  'ach_questions_250_desc': 'Zodpovězte 250 otázek',
  'ach_voyager': 'Cestovatel',
  'ach_questions_1000_desc': 'Zodpovězte 1000 otázek',
  'ach_infinite_mind': 'Nekonečná mysl',
  'ach_questions_5000_desc': 'Zodpovězte 5000 otázek',

  // ============================================================
  // PREMIUM - Subscription and paywall
  // ============================================================
  'continue': 'Pokračovat',
  'purchase_failed': 'Nákup se nezdařil. Zkuste to prosím znovu.',
  'restore_failed': 'Žádné nákupy k obnovení.',
  // New premium dialog
  // Document upload (Premium feature)
  // Premium carousel slides
  // Premium active state
  // Congratulations screen

  // ============================================================
  // STREAK CELEBRATION - Full-screen streak overlay
  // ============================================================
  'streak_celebrate_building': 'Budujete si návyk!',
  'streak_celebrate_rolling': 'Jste v ráži!',
  'streak_celebrate_week': 'Téměř celý týden!',
  'streak_celebrate_dedicated': 'Neuvěřitelná oddanost!',
  'streak_celebrate_month': 'Nezastavitelný! Pokračujte!',
  'streak_celebrate_legend': 'Legendární odhodlání!',
  'streak_celebrate_year': 'Celý rok! Jste mistr!',
  'streak_celebrate_continue': 'Pokračovat',

  // ============================================================
  // REFERRAL - Referral system
  // ============================================================

  // ============================================================
  // RATE APP - In-app review prompt
  // ============================================================

  // ============================================================
  // SETTINGS - App settings and preferences
  // ============================================================
  'settings': 'Nastavení',
  'app_section': 'Aplikace',
  'sound': 'Zvuk',
  'haptics': 'Vibrace',
  'text_scale': 'Velikost textu',
  'language': 'Jazyk',
  // Notifications
  'reminders': 'Připomínky',
  'notification_time': 'Čas připomínky',
  'notifications_off_system': 'Oznámení zakázána v nastavení systému',
  'clear_cache': 'Vymazat mezipaměť',
  'cache_cleared': 'Mezipaměť vymazána',
  'clear': 'Vymazat',
  'cached_questions_count': '{n} položek',
  'clear_cache_confirm':
      'Tímto smažete všechny uložené otázky a řešení. Pokračovat?',
  // Subscription management

  // ============================================================
  // SRS - Spaced Repetition System
  // ============================================================
  'no_reviews_due': 'Žádné opakování. Studujte dál a vytvořte si sadu kartiček.',
  'start_review': 'Zahájit opakování',
  'review_complete': 'Opakování dokončeno!',
  'reviewed': 'Opakováno',
  'done': 'Hotovo',
  'exit_review': 'Ukončit opakování?',
  'exit_review_message': 'Váš pokrok byl uložen.',
  'remaining': 'zbývá',
  'exit': 'Ukončit',
  // Quick quiz from review cards
  'cards_to_review': 'kartiček k opakování',
  'due_now': 'na řadě',

  // ============================================================
  // ONBOARDING
  // ============================================================
  'onboarding_choose_language': 'Vyberte si jazyk',
  'onboarding_profile_title': 'Pojďme se poznat',
  'onboarding_profile_subtitle':
      'Vaše jméno se zobrazí u úspěchů a sdílených výsledků',
  'onboarding_first_name': 'Jméno',
  'onboarding_last_name': 'Příjmení',
  'onboarding_add_avatar': 'Přidat avatar',
  'onboarding_tap_to_change': 'Klepněte pro změnu',
  'onboarding_continue': 'Pokračovat',
  // Premium onboarding page
  // Premium feature highlights
  // Subscription required screen
  'onboarding_enter_first_name': 'Pro pokračování zadejte své jméno',
  'onboarding_hello': 'Ahoj',
  'onboarding_welcome_tagline': 'Pojďme se učit',
  // Hook Mini App
  'hook_title': 'Co studuješ?',
  'hook_subtitle': 'Zadej libovolné téma a vyzkoušej rychlý kvíz',
  'hook_generate': 'Vytvořit kvíz',
  'hook_loading': 'Vytváříme tvůj kvíz...',
  'hook_loading_tip': 'AI generuje otázky speciálně pro tebe',
  'hook_results_title': 'Kvíz dokončen!',
  'hook_score_perfect': 'Perfektní! Jsi přirozený talent!',
  'hook_score_great': 'Skvělé! Téměř dokonalé!',
  'hook_score_good': 'Dobrý začátek! Pokračuj!',
  'hook_score_ok': 'Dobrá snaha! Cvičení dělá mistra',
  'hook_score_low': 'Každý expert byl jednou začátečník',
  'hook_continue': 'Pokračovat',
  'hook_skip': 'Přeskočit',
  'hook_error_network': 'Žádné připojení k internetu. Zkuste to znovu.',
  'hook_error_generation': 'Nepodařilo se vytvořit otázky. Zkuste jiné téma.',
  'hook_studies_prefix': '{name} studuje',

  // ============================================================
  // ROADMAPS - Study roadmaps feature
  // ============================================================
  'roadmaps': 'Studijní plány',
  'search_roadmaps': 'Hledat studijní plány...',
  'no_results': 'Žádné výsledky',
  'sections': 'Sekce',
  'topics': 'Témata',
  'study': 'Studovat',
  'preparedness_explanation':
      'Vaše skóre připravenosti je založeno na procvičování a přesnosti. Více správně zodpovězených otázek vede k vyšší připravenosti.',
  'got_it': 'Rozumím',
  'started': 'Zahájeno',
  'explore': 'Prozkoumat',
  'no_started_roadmaps': 'Zatím žádné zahájené plány. Prozkoumejte a začněte se učit!',
  'use_topics': 'Použít témata',

  // ============================================================
  // ROADMAP CONTENT - Names, descriptions, and categories
  // ============================================================
  // Categories
  'category_social_sciences': 'Společenské vědy',
  'category_science': 'Přírodní vědy',
  'category_mathematics': 'Matematika',
  'category_technology': 'Technologie',
  'category_humanities': 'Humanitní vědy',
  'category_business': 'Podnikání',
  'category_languages': 'Jazyky',
  'category_exams': 'Zkoušky',

  // Roadmap: Psychology 101
  // Roadmap: Introduction to Biology
  // Roadmap: Calculus I
  // Roadmap: Microeconomics
  // Roadmap: Intro to Computer Science

  // ============================================================
  // AUTH & SYNC
  // ============================================================
  'auth_error_generic': 'Něco se pokazilo. Zkuste to prosím znovu.',

  // Social
  'notifications': 'Oznámení',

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
  'level_short': 'Úr.',
  'error_share_failed': 'Sdílení se nezdařilo',

  // ============================================================
  // SHAREABLE CARD LABELS - Share card images
  // ============================================================

  // ============================================================
  // NOTIFICATIONS - Push notification titles and bodies
  // ============================================================
  'notif_exam_7_days_title': 'Zkouška za 7 dní',
  'notif_exam_7_days_body': '{name} se blíží! Čas začít opakovat.',
  'notif_exam_3_days_title': 'Zkouška za 3 dny',
  'notif_exam_3_days_body': '{name} je téměř tady! Zaměřte se na slabé stránky.',
  'notif_exam_tomorrow_title': 'Zkouška zítra!',
  'notif_exam_tomorrow_body': '{name} je zítra. Čas na závěrečné opakování!',
  'notif_streak_title': 'Udržte svou sérii!',
  'notif_streak_body': 'Dnes jste ještě nestudovali. Nepřerušujte svou sérii!',
  'notif_streak_title_2': 'Vaše série čeká!',
  'notif_streak_body_2': 'Stačí pár minut. Udržte si tempo!',
  'notif_streak_title_3': 'Nezastavujte se!',
  'notif_streak_body_3': 'Daří se vám skvěle. Otevřete aplikaci a udržte svou sérii!',
  'notif_streak_title_4': 'Stačí 5 minut',
  'notif_streak_body_4': 'Ochraňte svou sérii rychlou studijní lekcí dnes.',
  'notif_streak_title_5': 'Ještě je čas se učit!',
  'notif_streak_body_5': 'Vaše série je v ohrožení. Stihnete to ještě dnes!',
  'notif_challenge_title': 'Nové denní výzvy!',
  'notif_challenge_body': 'Čekají na vás nové výzvy. Zvládnete je všechny?',
  'notif_challenge_title_2': 'Dnešní výzvy jsou připraveny!',
  'notif_challenge_body_2': 'Nové otázky na vás čekají. Zkuste to!',
  'notif_challenge_title_3': 'Připraveni se otestovat?',
  'notif_challenge_body_3': 'Vaše denní výzvy se právě obnovily. Pojďme na to!',
  'notif_challenge_title_4': 'Vyzvěte se dnes!',
  'notif_challenge_body_4': 'Podívejte se, kolik jste se naučili. Nové výzvy jsou tu!',
  'notif_challenge_title_5': 'Čas postoupit výš!',
  'notif_challenge_body_5': 'Dnešní výzvy jsou tu. Získejte XP a zdokonalte své znalosti!',
  'notif_review_title': 'Kartičky připraveny k opakování!',
  'notif_review_body': 'Máte kartičky k opakování. Rychlé zopakování udrží znalosti čerstvé!',
  'notif_review_title_2': 'Čas na opakování!',
  'notif_review_body_2': 'Posílte svou paměť — kartičky k opakování čekají.',
  'notif_review_title_3': 'Nezapomeňte opakovat!',
  'notif_review_body_3': 'Rozložené opakování funguje nejlépe, když opakujete včas.',

  // ============================================================
  // ERROR MESSAGES - User-facing API and service errors
  // ============================================================
  'error_quota_exceeded': 'Kvóta API překročena. Zkuste to prosím později.',
  'error_network': 'Chyba sítě. Zkontrolujte prosím připojení.',
  'error_timeout': 'Vypršel časový limit požadavku. Zkuste to prosím znovu.',
  'error_service_unavailable': 'Služba dočasně nedostupná. Zkuste to prosím znovu.',
  'error_ai_no_content': 'AI nemohla vygenerovat obsah. Zkuste prosím jiné téma.',
  'error_content_blocked': 'Tento obsah není v naší aplikaci dostupný. Zvolte prosím vzdělávací téma.',
  'error_safety_filter': 'Téma omezeno bezpečnostními filtry. Zkuste prosím jiné téma.',
  'error_recitation': 'Obsah příliš podobný existujícím zdrojům. Přeformulujte prosím svůj požadavek.',
  'error_empty_response': 'Odpověď AI byla prázdná. Zkuste to prosím znovu.',
  'error_invalid_format': 'AI vrátila prázdný nebo neplatný formát.',
  'error_invalid_structure': 'AI vrátila neplatný formát (nesoulad struktury).',
  'error_no_internet': 'Žádné připojení k internetu. Zkontrolujte síť a zkuste znovu.',
  'error_exam_no_subtopics': 'Zkouška nemá žádná podtémata',

  // ============================================================
  // MISSING TRANSLATIONS - Previously hardcoded strings
  // ============================================================
  // Solution view
  'solution_ai_subtitle': 'Vysvětlení pomocí AI',
  'solution_generating': 'Generuji vysvětlení...',
  // Error fallbacks
  'error_unknown': 'Neznámá chyba',
  // Rate limiter
  'error_rate_limit_wait': 'Počkejte prosím chvíli, než odešlete další požadavek.',
  'error_rate_limit_minute': 'Dosažen limit rychlosti. Počkejte prosím minutu.',
  'error_rate_limit_hour': 'Dosažen hodinový limit. Zkuste to prosím později.',
  'error_rate_limit_day': 'Dosažen denní limit. Zkuste to prosím zítra.',
  'error_session_limit': 'Dosažen limit relací. Počkejte prosím před zahájením nové relace.',
  'error_max_questions': 'Dosažen maximální počet otázek pro tuto relaci. Zahajte prosím novou relaci.',
  // Daily question limit
  'daily_limit_reached': 'Dosáhli jste denního limitu otázek. Vraťte se zítra nebo upgradujte!',
  // Auth errors
  'error_auth_failed': 'Ověření se nezdařilo',
  // Exam file
  'error_pdf_encrypted': 'Tento PDF je chráněn heslem a nelze ho zpracovat.',
  'error_file_too_large': 'Soubor je příliš velký. Maximální velikost je 10 MB.',
  'error_too_many_pages': 'PDF má příliš mnoho stránek. Povoleno maximálně 25 stránek.',
  // Attachments
  'attachments': 'Přílohy',
  'add_attachment': 'Přidat soubor',
  'max_attachments': 'Maximálně {count} souborů na zkoušku',
  'camera': 'Fotoaparát',
  'gallery': 'Galerie',
  'file': 'Soubor',
  'analyzing_attachments': 'Analyzuji obsah přílohy...',
  'extraction_retry_success': 'Příloha úspěšně znovu analyzována',
  'extraction_retry_failed': 'Nepodařilo se znovu analyzovat přílohu',
  // AI topic generation
  'ai_generate_topics': 'AI témata',
  'error_generate_topics': 'Nepodařilo se vygenerovat témata',
  'error_name_required_for_ai': 'Nejprve zadejte název zkoušky',
  // Profile hints
  'hint_first_name': 'Jméno',
  'hint_last_name': 'Příjmení',
  // XP Level titles
  'xp_level_newcomer': 'Nováček',
  'xp_level_student': 'Student',
  'xp_level_learner': 'Učeň',
  'xp_level_apprentice': 'Praktikant',
  'xp_level_scholar': 'Učenec',
  'xp_level_achiever': 'Úspěšný',
  'xp_level_expert': 'Expert',
  'xp_level_master': 'Mistr',
  'xp_level_grandmaster': 'Velmistr',
  'xp_level_legend': 'Legenda',
  'xp_level_mythic': 'Mýtický',
  'xp_level_transcendent': 'Transcendentní',
  'xp_level_enlightened': 'Osvícený',
  'xp_level_sage': 'Mudrc',
  'xp_level_oracle': 'Věštec',
  'xp_level_visionary': 'Vizionář',
  'xp_level_luminary': 'Luminář',
  'xp_level_paragon': 'Paragon',
  'xp_level_titan': 'Titán',
  'xp_level_apex': 'Vrchol',
  'xp_level_apex_n': 'Vrchol {n}',

  // Onboarding agreement (COPPA / Apple Nov 2025)
  'agreement_accept': 'Souhlasím a pokračuji',
};

/// Localized subject examples for Czech
const localizedSubjectsCs = [
  'Kvantová mechanika',
  'Světové dějiny',
  'Organická chemie',
  'Mikroekonomie',
  'Kalkulus',
  'Psychologie',
  'Dějiny umění',
  'Informatika',
  'Molekulární biologie',
  'Filozofie',
  'Anglická literatura',
  'Astronomie',
  'Sociologie',
  'Hudební teorie',
  'Politologie',
  'Lingvistika',
  'Strojové učení',
  'Anatomie člověka',
  'Ústavní právo',
  'Statistika',
  'Environmentální vědy',
  'Grafický design',
  'Neurovědy',
  'Starověký Řím',
  'Podnikání',
  'Španělská gramatika',
];
