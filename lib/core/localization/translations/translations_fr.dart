/// French translations for Binge Study
library;

const translationsFr = {
  // ============================================================
  // COMMON - Shared across multiple features
  // ============================================================
  'cancel': 'Annuler',
  'change': 'Modifier',
  'save': 'Enregistrer',
  'delete': 'Supprimer',
  'back': 'Retour',
  'finish': 'Terminer',
  'error': 'Erreur : ',
  'error_loading_question': 'Erreur de chargement de la question',
  'choose_avatar': 'Choisir un avatar',
  'tap_below': 'Appuyez ci-dessous',
  'true_option': 'Vrai',
  'false_option': 'Faux',
  'no_topics_provided': 'Aucun sujet fourni',
  'past': 'PASSÉ',
  // Loading tips
  'tip_be_precise': 'Astuce : Soyez précis pour des questions pertinentes',
  'tip_combine_topics': 'Astuce : Combinez les sujets pour des connexions uniques',
  'tip_use_subfields': "Astuce : Utilisez des sous-domaines comme 'Chimie organique'",
  'tip_practice_varied': "Astuce : Pratiquez souvent à différents niveaux de difficulté",
  'tip_review_solutions': 'Astuce : Consultez les solutions pour apprendre de vos erreurs',
  'tip_explain_answers': "Astuce : Expliquez-vous d'abord les réponses",
  'tip_focus_weak': 'Astuce : Concentrez-vous sur vos points faibles',

  // ============================================================
  // NAVIGATION - Bottom navigation and routing
  // ============================================================
  'nav_learn': 'Apprendre',
  'nav_exams': 'Examens',
  'nav_maps': 'Parcours',
  'nav_trophies': 'Trophées',

  // ============================================================
  // LEARN - Study session and quiz features
  // ============================================================
  'hint': 'Entrez un sujet...',
  'question': 'Question',
  'score': 'Votre score : ',
  'try_again': 'Menu principal',
  'Warmup': 'Échauffement',
  'Beginner': 'Débutant',
  'Intermediate': 'Intermédiaire',
  'Advanced': 'Avancé',
  'Adult': 'Intermédiaire',
  'Expert': 'Expert',
  'swipe': 'Glissez',
  'solution': 'Solution',
  'outstanding': 'Exceptionnel !',
  'good_job': 'Bien joué !',
  'keep_practicing': 'Continuez à pratiquer !',
  'add_topic': '+ Ajouter un sujet',
  'topic_limit': 'Limite de sujets atteinte',
  'answer_first': 'Répondez d\'abord',
  'correct_answer': 'BONNE RÉPONSE',
  'type_answer': 'Entrez votre réponse...',
  'submit_answer': 'Soumettre',
  'model_answer': 'Réponse correcte',
  'select_answers': 'Sélectionnez toutes les réponses correctes',
  'hold_drag_reorder': 'Maintenez et glissez pour réorganiser',
  'confirm_selection': 'Confirmer',
  'finish_quiz_title': 'Terminer le quiz ?',
  'finish_quiz_message':
      'Êtes-vous sûr de vouloir terminer ? Votre progression sera sauvegardée et vous verrez vos résultats.',
  // From File feature
  'from_file': 'Depuis un fichier',
  'from_file_title': 'Importer depuis un fichier',
  'from_file_desc':
      'Téléchargez un examen, un programme ou du matériel pour extraire automatiquement les sujets',
  'from_file_formats': 'Formats supportés : PDF, PNG, JPG, WEBP',
  'from_file_select': 'Sélectionner un fichier',
  'from_file_analyzing': 'Analyse de votre document...',
  'from_file_extracting': "Extraction des sujets par l'IA",
  'from_file_extracting_text': 'Extraction du texte du document...',
  'from_file_processing_chunk': 'Analyse de la section {current} sur {total}...',
  'from_file_merging_results': 'Fusion des résultats...',
  'from_file_success': 'Sujets extraits',
  'from_file_topics': 'Sujets trouvés',
  'from_file_create_exam': 'Créer un examen et étudier',
  'from_file_error': "Échec de l'analyse du fichier",
  'retry': 'Réessayer',
  // Camera feature
  'take_photo': 'Prendre une photo',
  'from_gallery': 'Choisir depuis la galerie',

  // ============================================================
  // EXAMS - Exam tracking and preparation
  // ============================================================
  'create_exam': 'Créer un examen',
  'add_exam': 'Ajouter un examen',
  'exam_singular': 'examen',
  'exam_plural': 'examens',
  'edit_exam': "Modifier l'examen",
  'exam_name': "Nom de l'examen",
  'exam_name_hint': 'ex. Partiel de physique',
  'no_date': 'Aucune date définie',
  'subtopics': 'Sous-sujets',
  'subtopics_hint': 'ex. Mécanique quantique',
  'max_subtopics': '5 sous-sujets maximum',
  'preparedness': 'Préparation',
  'no_exams': "Pas encore d'examens",
  'no_exams_desc': 'Créez votre premier examen pour suivre votre progression',
  'days_until': "jours avant l'",
  'today': "Aujourd'hui !",
  'tomorrow': 'Demain',
  'delete_exam': "Supprimer l'examen",
  'delete_exam_confirm': 'Êtes-vous sûr de vouloir supprimer cet examen ?',
  // Exam Detail Page
  'questions': 'questions',
  // Preparedness tiers
  // Exam form
  'create_exam_desc': 'Ajoutez un examen pour suivre votre préparation',
  'edit_exam_desc': "Mettez à jour les détails de l'examen",
  'error_exam_name_required': "Veuillez entrer un nom d'examen",
  'error_subtopic_required': 'Veuillez ajouter au moins un sous-sujet',
  'error_save_exam': "Échec de l'enregistrement. Veuillez réessayer.",
  'error_delete_exam': 'Échec de la suppression. Veuillez réessayer.',

  // ============================================================
  // STATS - Statistics and analytics
  // ============================================================
  'accuracy': 'Précision',
  'correct_short': 'correct',
  'wrong_short': 'faux',
  'total_short': 'total',
  'analyzing': 'Analyse...',
  'generating': 'Génération...',
  // XP and Level
  'xp': 'XP',
  'xp_to_level': 'pour le niveau',
  'sessions': 'Sessions',
  // Daily Challenges
  'daily_challenges': 'Défis quotidiens',
  'no_challenges_today': "Pas de défis aujourd'hui",
  // Challenge titles
  'challenge_warm_up': 'Échauffement',
  'challenge_quick_win': 'Victoire rapide',
  'challenge_get_going': 'En route',
  'challenge_keep_rolling': 'Continuez',
  'challenge_sharp_mind': 'Esprit vif',
  'challenge_double_up': 'Double mise',
  'challenge_power_hour': 'Heure de pointe',
  'challenge_ace_it': 'As du quiz',
  'challenge_flawless': 'Sans faute',
  // Challenge descriptions
  'challenge_answer_n': 'Répondre à {n} questions',
  'challenge_get_n_right': 'Obtenir {n} bonnes réponses',
  'challenge_start_session': 'Démarrer une session',
  'challenge_complete_n_sessions': 'Compléter {n} sessions',
  'challenge_perfect_session': 'Obtenir 100% dans une session',
  // Daily Goal
  'theme_title': 'Choisissez votre thème',
  'theme_subtitle': "Choisissez l'apparence qui vous convient",
  'theme_dark': 'Sombre',
  'theme_dark_desc': "Agréable pour les yeux, parfait pour l'étude nocturne",
  'theme_light': 'Clair',
  'theme_light_desc': 'Net et lumineux pour la concentration en journée',
  'theme_auto': 'Auto',
  'theme_auto_desc': "S'adapte au thème de votre appareil",
  'theme_mode': 'Thème',
  'goal_title': 'Définissez votre objectif quotidien',
  'goal_casual': 'Décontracté',
  'goal_casual_desc': 'Révision légère quotidienne',
  'goal_regular': 'Régulier',
  'goal_regular_desc': 'Pratique quotidienne constante',
  'goal_serious': 'Sérieux',
  'goal_serious_desc': 'Apprenant engagé',
  'goal_intense': 'Intense',
  'goal_intense_desc': 'Résultats maximaux',
  'goal_questions_per_day': '{n} questions/jour',
  'daily_goal': 'Objectif quotidien',
  'questions_short': 'questions',
  'goal_reached': 'Objectif atteint !',
  'goal_progress_title': 'Progrès du jour',
  // Trend card
  // SRS Health card
  // Stats card

  // ============================================================
  // ACHIEVEMENTS - Trophies and achievements
  // ============================================================
  'achievements': 'Succès',
  // Profile section
  'streak': 'Série',
  'day_streak': 'jour',
  'days_streak': 'jours',
  'unlocked': 'débloqué',
  'earned': 'Obtenu',
  'locked': 'Verrouillé',
  'progress_complete': 'Terminé',
  'achievement_unlocked': 'Succès débloqué !',
  'completed': 'Terminé',
  'progress': 'Progression',
  'category_mastery': 'Maîtrise',
  'category_dedication': 'Dévouement',
  'category_consistency': 'Régularité',
  'category_perfection': 'Perfection',
  'category_explorer': 'Explorateur',
  // Mastery achievements
  'ach_first_spark': 'Première étincelle',
  'ach_correct_5_desc': 'Répondre correctement à 5 questions',
  'ach_rising_star': 'Étoile montante',
  'ach_correct_25_desc': 'Répondre correctement à 25 questions',
  'ach_centurion': 'Centurion',
  'ach_correct_100_desc': 'Répondre correctement à 100 questions',
  'ach_sage': 'Sage',
  'ach_correct_500_desc': 'Répondre correctement à 500 questions',
  'ach_enlightened': 'Illuminé',
  'ach_correct_2000_desc': 'Répondre correctement à 2000 questions',
  // Dedication achievements
  'ach_first_step': 'Premier pas',
  'ach_sessions_1_desc': 'Compléter votre première session',
  'ach_committed': 'Engagé',
  'ach_sessions_10_desc': "Compléter 10 sessions d'étude",
  'ach_devoted': 'Dévoué',
  'ach_sessions_50_desc': "Compléter 50 sessions d'étude",
  'ach_scholar': 'Érudit',
  'ach_sessions_200_desc': "Compléter 200 sessions d'étude",
  'ach_grandmaster': 'Grand maître',
  'ach_sessions_1000_desc': "Compléter 1000 sessions d'étude",
  // Consistency achievements
  'ach_double_down': 'Double mise',
  'ach_streak_2_desc': 'Maintenir une série de 2 jours',
  'ach_week_warrior': 'Guerrier de la semaine',
  'ach_streak_7_desc': 'Maintenir une série de 7 jours',
  'ach_monthly_master': 'Maître du mois',
  'ach_streak_30_desc': 'Maintenir une série de 30 jours',
  'ach_unstoppable': 'Inarrêtable',
  'ach_streak_100_desc': 'Maintenir une série de 100 jours',
  'ach_eternal_flame': 'Flamme éternelle',
  'ach_streak_365_desc': 'Maintenir une série de 365 jours',
  // Perfection achievements
  'ach_flawless': 'Impeccable',
  'ach_perfect_1_desc': 'Compléter 1 session parfaite',
  'ach_precision': 'Précision',
  'ach_perfect_5_desc': 'Compléter 5 sessions parfaites',
  'ach_perfectionist': 'Perfectionniste',
  'ach_perfect_25_desc': 'Compléter 25 sessions parfaites',
  'ach_immaculate': 'Immaculé',
  'ach_perfect_100_desc': 'Compléter 100 sessions parfaites',
  'ach_transcendent': 'Transcendant',
  'ach_perfect_500_desc': 'Compléter 500 sessions parfaites',
  // Explorer achievements
  'ach_curious': 'Curieux',
  'ach_questions_10_desc': 'Répondre à 10 questions',
  'ach_inquisitive': 'Inquisiteur',
  'ach_questions_50_desc': 'Répondre à 50 questions',
  'ach_adventurer': 'Aventurier',
  'ach_questions_250_desc': 'Répondre à 250 questions',
  'ach_voyager': 'Voyageur',
  'ach_questions_1000_desc': 'Répondre à 1000 questions',
  'ach_infinite_mind': 'Esprit infini',
  'ach_questions_5000_desc': 'Répondre à 5000 questions',

  // ============================================================
  // PREMIUM - Subscription and paywall
  // ============================================================
  'continue': 'Continuer',
  'purchase_failed': "Échec de l'achat. Veuillez réessayer.",
  'restore_failed': 'Aucun achat à restaurer.',
  // New premium dialog
  // Document upload (Premium feature)
  // Premium carousel slides
  // Premium active state
  // Congratulations screen

  // ============================================================
  // STREAK CELEBRATION - Full-screen streak overlay
  // ============================================================
  'streak_celebrate_building': 'Vous créez une habitude !',
  'streak_celebrate_rolling': 'Vous êtes lancé !',
  'streak_celebrate_week': 'Bientôt une semaine complète !',
  'streak_celebrate_dedicated': 'Dévouement incroyable !',
  'streak_celebrate_month': 'Inarrêtable ! Continuez !',
  'streak_celebrate_legend': 'Engagement légendaire !',
  'streak_celebrate_year': 'Une année complète ! Vous êtes un maître !',
  'streak_celebrate_continue': 'Continuer',

  // ============================================================
  // REFERRAL - Referral system
  // ============================================================

  // ============================================================
  // RATE APP - In-app review prompt
  // ============================================================

  // ============================================================
  // SETTINGS - App settings and preferences
  // ============================================================
  'settings': 'Réglages',
  'app_section': 'Application',
  'sound': 'Son',
  'haptics': 'Vibrations',
  'text_scale': 'Taille du texte',
  'language': 'Langue',
  // Notifications
  'reminders': 'Rappels',
  'notification_time': 'Heure du rappel',
  'notifications_off_system': 'Notifications désactivées dans les réglages système',
  'clear_cache': 'Vider le cache',
  'cache_cleared': 'Cache vidé',
  'clear': 'Vider',
  'cached_questions_count': '{n} éléments',
  'clear_cache_confirm':
      'Cela supprimera toutes les questions et solutions en cache. Continuer ?',
  // Subscription management

  // ============================================================
  // SRS - Spaced Repetition System
  // ============================================================
  'no_reviews_due': 'Aucune révision prévue. Continuez à étudier pour construire votre paquet.',
  'start_review': 'Commencer la révision',
  'review_complete': 'Révision terminée !',
  'reviewed': 'Révisé',
  'done': 'Terminé',
  'exit_review': 'Quitter la révision ?',
  'exit_review_message': 'Votre progression a été sauvegardée.',
  'remaining': 'restant',
  'exit': 'Quitter',
  // Quick quiz from review cards
  'cards_to_review': 'cartes à revoir',
  'due_now': 'à revoir',

  // ============================================================
  // ONBOARDING
  // ============================================================
  'onboarding_choose_language': 'Choisissez votre langue',
  'onboarding_profile_title': 'Faisons connaissance',
  'onboarding_profile_subtitle':
      'Votre nom apparaîtra sur les succès et les résultats partagés',
  'onboarding_first_name': 'Prénom',
  'onboarding_last_name': 'Nom',
  'onboarding_add_avatar': 'Ajouter un avatar',
  'onboarding_tap_to_change': 'Appuyez pour changer',
  'onboarding_continue': 'Continuer',
  // Premium onboarding page
  // Premium feature highlights
  // Subscription required screen
  'onboarding_enter_first_name': 'Veuillez entrer votre prénom pour continuer',
  'onboarding_hello': 'Bonjour',
  'onboarding_welcome_tagline': 'Commençons à apprendre',
  // Hook Mini App
  'hook_title': 'Qu\'étudiez-vous ?',
  'hook_subtitle': 'Entrez un sujet et essayez un quiz rapide',
  'hook_generate': 'Générer le quiz',
  'hook_loading': 'Création de votre quiz...',
  'hook_loading_tip': 'L\'IA génère des questions rien que pour vous',
  'hook_results_title': 'Quiz terminé !',
  'hook_score_perfect': 'Parfait ! Vous êtes un génie naturel !',
  'hook_score_great': 'Impressionnant ! Presque parfait !',
  'hook_score_good': 'Bon début ! Continuez !',
  'hook_score_ok': 'Bel effort ! C\'est en forgeant qu\'on devient forgeron',
  'hook_score_low': 'Chaque expert a un jour été débutant',
  'hook_continue': 'Continuer',
  'hook_skip': 'Passer',
  'hook_error_network': 'Pas de connexion internet. Veuillez réessayer.',
  'hook_error_generation': 'Impossible de générer les questions. Essayez un autre sujet.',
  'hook_studies_prefix': '{name} étudie',

  // ============================================================
  // ROADMAPS - Study roadmaps feature
  // ============================================================
  'roadmaps': 'Parcours',
  'search_roadmaps': 'Rechercher des parcours...',
  'no_results': 'Aucun résultat trouvé',
  'sections': 'Sections',
  'topics': 'Sujets',
  'study': 'Étudier',
  'preparedness_explanation':
      'Votre score de préparation est basé sur la pratique et la précision. Plus vous répondez correctement, plus votre préparation augmente.',
  'got_it': 'Compris',
  'started': 'Commencé',
  'explore': 'Explorer',
  'no_started_roadmaps': 'Aucun parcours commencé. Explorez et commencez à apprendre !',
  'use_topics': 'Utiliser les sujets',

  // ============================================================
  // ROADMAP CONTENT - Names, descriptions, and categories
  // ============================================================
  // Categories
  'category_social_sciences': 'Sciences sociales',
  'category_science': 'Sciences',
  'category_mathematics': 'Mathématiques',
  'category_technology': 'Technologie',
  'category_humanities': 'Sciences humaines',
  'category_business': 'Commerce',
  'category_languages': 'Langues',
  'category_exams': 'Examens',

  // Roadmap: Psychology 101
  // Roadmap: Introduction to Biology
  // Roadmap: Calculus I
  // Roadmap: Microeconomics
  // Roadmap: Intro to Computer Science

  // ============================================================
  // AUTH & SYNC
  // ============================================================
  'auth_error_generic': 'Une erreur est survenue. Veuillez réessayer.',

  // Social
  'notifications': 'Notifications',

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
  'level_short': 'Niv.',
  'error_share_failed': 'Échec du partage',

  // ============================================================
  // SHAREABLE CARD LABELS - Share card images
  // ============================================================

  // ============================================================
  // NOTIFICATIONS - Push notification titles and bodies
  // ============================================================
  'notif_exam_7_days_title': 'Examen dans 7 jours',
  'notif_exam_7_days_body': '{name} approche ! Il est temps de commencer à réviser.',
  'notif_exam_3_days_title': 'Examen dans 3 jours',
  'notif_exam_3_days_body': '{name} est presque là ! Concentrez-vous sur les points faibles.',
  'notif_exam_tomorrow_title': 'Examen demain !',
  'notif_exam_tomorrow_body': '{name} est demain. Dernière révision !',
  'notif_streak_title': 'Maintenez votre série !',
  'notif_streak_body': "Vous n'avez pas encore étudié aujourd'hui. Ne brisez pas votre série !",
  'notif_streak_title_2': 'Votre série vous attend !',
  'notif_streak_body_2': 'Quelques minutes suffisent. Gardez le rythme !',
  'notif_streak_title_3': "N'arrêtez pas maintenant !",
  'notif_streak_body_3': 'Vous êtes en forme. Ouvrez l\'appli et continuez votre série !',
  'notif_streak_title_4': '5 minutes suffisent',
  'notif_streak_body_4': "Protégez votre série avec une courte session d'étude aujourd'hui.",
  'notif_streak_title_5': "Encore le temps d'étudier !",
  'notif_streak_body_5': 'Votre série est en jeu. Étudiez avant la fin de la journée !',
  'notif_challenge_title': 'Nouveaux défis quotidiens !',
  'notif_challenge_body': 'De nouveaux défis vous attendent. Pouvez-vous tous les compléter ?',
  'notif_challenge_title_2': 'Les défis du jour sont prêts !',
  'notif_challenge_body_2': 'De nouvelles questions vous attendent. Essayez-les !',
  'notif_challenge_title_3': 'Prêt à vous tester ?',
  'notif_challenge_body_3': 'Vos défis quotidiens sont à jour. C\'est parti !',
  'notif_challenge_title_4': 'Relevez le défi aujourd\'hui !',
  'notif_challenge_body_4': 'Voyez combien vous avez appris. Nouveaux défis disponibles !',
  'notif_challenge_title_5': "C'est l'heure de progresser !",
  'notif_challenge_body_5': "Les défis du jour sont là. Gagnez de l'XP et affûtez vos compétences !",
  'notif_review_title': 'Cartes prêtes à réviser !',
  'notif_review_body': 'Vous avez des cartes à réviser. Une révision rapide garde les connaissances fraîches !',
  'notif_review_title_2': "C'est l'heure de réviser !",
  'notif_review_body_2': 'Renforcez votre mémoire — vos cartes de révision vous attendent.',
  'notif_review_title_3': "N'oubliez pas de réviser !",
  'notif_review_body_3': 'La répétition espacée fonctionne mieux quand vous révisez à temps.',

  // ============================================================
  // ERROR MESSAGES - User-facing API and service errors
  // ============================================================
  'error_quota_exceeded': 'Quota API dépassé. Veuillez réessayer plus tard.',
  'error_network': 'Erreur réseau. Veuillez vérifier votre connexion.',
  'error_timeout': 'La requête a expiré. Veuillez réessayer.',
  'error_service_unavailable': 'Service temporairement indisponible. Veuillez réessayer.',
  'error_ai_no_content': "L'IA n'a pas pu générer de contenu. Essayez un autre sujet.",
  'error_content_blocked': "Ce contenu n'est pas disponible dans notre application. Choisissez un sujet éducatif.",
  'error_safety_filter': 'Sujet restreint par les filtres de sécurité. Essayez un autre sujet.',
  'error_recitation': 'Contenu trop similaire à des sources existantes. Veuillez reformuler.',
  'error_empty_response': "La réponse de l'IA était vide. Veuillez réessayer.",
  'error_invalid_format': "L'IA a renvoyé un format vide ou invalide.",
  'error_invalid_structure': "L'IA a renvoyé un format invalide (incompatibilité de structure).",
  'error_no_internet': 'Pas de connexion internet. Vérifiez votre réseau et réessayez.',
  'error_exam_no_subtopics': "L'examen n'a pas de sous-sujets",

  // ============================================================
  // MISSING TRANSLATIONS - Previously hardcoded strings
  // ============================================================
  // Solution view
  'solution_ai_subtitle': 'Explication par IA',
  'solution_generating': "Génération de l'explication...",
  // Error fallbacks
  'error_unknown': 'Erreur inconnue',
  // Rate limiter
  'error_rate_limit_wait': 'Veuillez patienter avant de faire une autre requête.',
  'error_rate_limit_minute': 'Limite atteinte. Veuillez attendre une minute avant de réessayer.',
  'error_rate_limit_hour': 'Limite horaire atteinte. Veuillez réessayer plus tard.',
  'error_rate_limit_day': 'Limite quotidienne atteinte. Veuillez réessayer demain.',
  'error_session_limit': "Limite de sessions atteinte. Veuillez attendre avant d'en démarrer une nouvelle.",
  'error_max_questions': 'Nombre maximum de questions atteint pour cette session. Veuillez en démarrer une nouvelle.',
  // Daily question limit
  'daily_limit_reached': "Vous avez atteint votre limite quotidienne de questions. Revenez demain ou passez en Premium !",
  // Auth errors
  'error_auth_failed': "Échec de l'authentification",
  // Exam file
  'error_pdf_encrypted': 'Ce PDF est protégé par un mot de passe et ne peut pas être traité.',
  'error_file_too_large': 'Le fichier est trop volumineux. Taille maximale : 10 Mo.',
  'error_too_many_pages': 'Le PDF a trop de pages. Maximum 25 pages autorisées.',
  // Attachments
  'attachments': 'Pièces jointes',
  'add_attachment': 'Ajouter un fichier',
  'max_attachments': 'Maximum {count} fichiers par examen',
  'camera': 'Appareil photo',
  'gallery': 'Galerie',
  'file': 'Fichier',
  'analyzing_attachments': 'Analyse du contenu de la pièce jointe...',
  'extraction_retry_success': 'Pièce jointe réanalysée avec succès',
  'extraction_retry_failed': 'Échec de la réanalyse de la pièce jointe',
  // AI topic generation
  'ai_generate_topics': 'Sujets IA',
  'error_generate_topics': 'Impossible de générer les sujets',
  'error_name_required_for_ai': "Entrez d'abord un nom d'examen",
  // Profile hints
  'hint_first_name': 'Prénom',
  'hint_last_name': 'Nom',
  // XP Level titles
  'xp_level_newcomer': 'Nouveau',
  'xp_level_student': 'Étudiant',
  'xp_level_learner': 'Apprenant',
  'xp_level_apprentice': 'Apprenti',
  'xp_level_scholar': 'Érudit',
  'xp_level_achiever': 'Performeur',
  'xp_level_expert': 'Expert',
  'xp_level_master': 'Maître',
  'xp_level_grandmaster': 'Grand maître',
  'xp_level_legend': 'Légende',
  'xp_level_mythic': 'Mythique',
  'xp_level_transcendent': 'Transcendant',
  'xp_level_enlightened': 'Illuminé',
  'xp_level_sage': 'Sage',
  'xp_level_oracle': 'Oracle',
  'xp_level_visionary': 'Visionnaire',
  'xp_level_luminary': 'Luminaire',
  'xp_level_paragon': 'Parangon',
  'xp_level_titan': 'Titan',
  'xp_level_apex': 'Apogée',
  'xp_level_apex_n': 'Apogée {n}',

  // Onboarding agreement (COPPA / Apple Nov 2025)
  'agreement_accept': 'Accepter et continuer',
};

/// Localized subject examples for French
const localizedSubjectsFr = [
  'Mécanique quantique',
  'Histoire mondiale',
  'Chimie organique',
  'Microéconomie',
  'Calcul',
  'Psychologie',
  "Histoire de l'art",
  'Informatique',
  'Biologie moléculaire',
  'Philosophie',
  'Littérature française',
  'Astronomie',
  'Sociologie',
  'Théorie musicale',
  'Science politique',
  'Linguistique',
  'Apprentissage automatique',
  'Anatomie humaine',
  'Droit constitutionnel',
  'Statistiques',
  'Sciences de l\'environnement',
  'Design graphique',
  'Neurosciences',
  'Rome antique',
  'Entrepreneuriat',
  'Grammaire espagnole',
];
