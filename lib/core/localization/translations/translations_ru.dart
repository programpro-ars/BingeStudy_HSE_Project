/// Russian translations for Binge Study
library;

const translationsRu = {
  // ============================================================
  // COMMON - Shared across multiple features
  // ============================================================
  'cancel': 'Отмена',
  'change': 'Изменить',
  'save': 'Сохранить',
  'delete': 'Удалить',
  'back': 'Назад',
  'finish': 'Завершить',
  'error': 'Ошибка: ',
  'error_loading_question': 'Ошибка загрузки вопроса',
  'choose_avatar': 'Выберите аватар',
  'tap_below': 'Нажмите ниже',
  'true_option': 'Верно',
  'false_option': 'Неверно',
  'no_topics_provided': 'Темы не указаны',
  'past': 'ПРОШЁЛ',
  // Loading tips
  'tip_be_precise': 'Совет: Будьте точны для релевантных вопросов',
  'tip_combine_topics': 'Совет: Комбинируйте темы для уникальных связей',
  'tip_use_subfields':
      "Совет: Используйте конкретные области, например 'Органическая химия'",
  'tip_practice_varied': 'Совет: Практикуйтесь на разных уровнях сложности',
  'tip_review_solutions': 'Совет: Изучайте решения, чтобы учиться на ошибках',
  'tip_explain_answers': 'Совет: Сначала объясните ответ самому себе',
  'tip_focus_weak': 'Совет: Сосредоточьтесь на слабых местах',

  // ============================================================
  // NAVIGATION - Bottom navigation and routing
  // ============================================================
  'nav_learn': 'Учёба',
  'nav_exams': 'Экзамены',
  'nav_maps': 'Карты',
  'nav_trophies': 'Достижения',

  // ============================================================
  // LEARN - Study session and quiz features
  // ============================================================
  'hint': 'Введите тему...',
  'question': 'Вопрос',
  'score': 'Счет: ',
  'try_again': 'Главное меню',
  'Warmup': 'Разминка',
  'Beginner': 'Начинающий',
  'Intermediate': 'Средний',
  'Advanced': 'Продвинутый',
  'Adult': 'Средний',
  'Expert': 'Эксперт',
  'swipe': 'Свайп',
  'solution': 'Решение',
  'outstanding': 'Отлично!',
  'good_job': 'Хорошая работа!',
  'keep_practicing': 'Продолжайте практиковаться!',
  'add_topic': '+ Добавить тему',
  'topic_limit': 'Лимит тем исчерпан',
  'answer_first': 'Сначала ответьте',
  'correct_answer': 'ПРАВИЛЬНЫЙ ОТВЕТ',
  'type_answer': 'Введите ответ...',
  'submit_answer': 'Отправить',
  'model_answer': 'Правильный Ответ',
  'select_answers': 'Выберите все подходящие',
  'hold_drag_reorder': 'Удерживайте и перетащите',
  'confirm_selection': 'Подтвердить',
  'finish_quiz_title': 'Завершить тест?',
  'finish_quiz_message':
      'Вы уверены, что хотите завершить? Ваш прогресс будет сохранен, и вы увидите результаты.',
  // From File feature
  'from_file': 'Из файла',
  'from_file_title': 'Импорт из файла',
  'from_file_desc':
      'Загрузите экзамен, учебный план или материал для автоматического извлечения тем',
  'from_file_formats': 'Поддерживается: PDF, PNG, JPG, WEBP',
  'from_file_select': 'Выбрать файл',
  'from_file_analyzing': 'Анализируем документ...',
  'from_file_extracting': 'Извлекаем темы с помощью ИИ',
  'from_file_extracting_text': 'Извлекаем текст из документа...',
  'from_file_processing_chunk': 'Анализируем раздел {current} из {total}...',
  'from_file_merging_results': 'Объединяем результаты...',
  'from_file_success': 'Темы извлечены',
  'from_file_topics': 'Найденные темы',
  'from_file_create_exam': 'Создать экзамен и учиться',
  'from_file_error': 'Не удалось проанализировать файл',
  'retry': 'Попробовать снова',
  // Camera feature
  'take_photo': 'Сделать фото',
  'from_gallery': 'Выбрать из галереи',

  // ============================================================
  // EXAMS - Exam tracking and preparation
  // ============================================================
  'create_exam': 'Создать экзамен',
  'add_exam': 'Добавить экзамен',
  'exam_singular': 'экзамен',
  'exam_plural': 'экзаменов',
  'edit_exam': 'Изменить экзамен',
  'exam_name': 'Название экзамена',
  'exam_name_hint': 'например, Промежуточный экзамен по физике',
  'no_date': 'Дата не указана',
  'subtopics': 'Подтемы',
  'subtopics_hint': 'например, Квантовая механика',
  'max_subtopics': 'Максимум 5 подтем',
  'preparedness': 'Подготовленность',
  'no_exams': 'Нет экзаменов',
  'no_exams_desc':
      'Создайте первый экзамен, чтобы отслеживать прогресс подготовки',
  'days_until': 'дней до',
  'today': 'Сегодня!',
  'tomorrow': 'Завтра',
  'delete_exam': 'Удалить экзамен',
  'delete_exam_confirm': 'Вы уверены, что хотите удалить этот экзамен?',
  // Exam Detail Page
  'questions': 'вопросов',
  // Preparedness tiers
  // Exam form
  'create_exam_desc': 'Добавьте экзамен для отслеживания подготовки',
  'edit_exam_desc': 'Обновите данные экзамена',
  'error_exam_name_required': 'Введите название экзамена',
  'error_subtopic_required': 'Добавьте хотя бы одну подтему',
  'error_save_exam': 'Не удалось сохранить экзамен. Попробуйте ещё раз.',
  'error_delete_exam': 'Не удалось удалить экзамен. Попробуйте ещё раз.',

  // ============================================================
  // STATS - Statistics and analytics
  // ============================================================
  'accuracy': 'Точность',
  'correct_short': 'правильно',
  'wrong_short': 'неверно',
  'total_short': 'всего',
  'analyzing': 'Анализ...',
  'generating': 'Генерация...',
  // XP and Level
  'xp': 'Опыт',
  'xp_to_level': 'до уровня',
  'sessions': 'Сессии',
  // Daily Challenges
  'daily_challenges': 'Ежедневные задания',
  'no_challenges_today': 'Сегодня нет заданий',
  // Challenge titles
  'challenge_warm_up': 'Разминка',
  'challenge_quick_win': 'Быстрая победа',
  'challenge_get_going': 'Начать',
  'challenge_keep_rolling': 'Продолжай',
  'challenge_sharp_mind': 'Острый ум',
  'challenge_double_up': 'Удвоить',
  'challenge_power_hour': 'Час силы',
  'challenge_ace_it': 'На отлично',
  'challenge_flawless': 'Безупречно',
  // Challenge descriptions
  'challenge_answer_n': 'Ответить на {n} вопросов',
  'challenge_get_n_right': 'Ответить правильно {n} раз',
  'challenge_start_session': 'Начать сессию',
  'challenge_complete_n_sessions': 'Завершить {n} сессий',
  'challenge_perfect_session': 'Набрать 100% в сессии',
  // Daily Goal
  'theme_title': 'Выбери тему',
  'theme_subtitle': 'Выбери оформление, которое тебе подходит',
  'theme_dark': 'Тёмная',
  'theme_dark_desc': 'Приятна для глаз, идеальна для ночных занятий',
  'theme_light': 'Светлая',
  'theme_light_desc': 'Чистая и яркая для дневной учёбы',
  'theme_auto': 'Авто',
  'theme_auto_desc': 'Следует за темой устройства',
  'theme_mode': 'Тема',
  'goal_title': 'Установи дневную цель',
  'goal_casual': 'Лёгкий',
  'goal_casual_desc': 'Лёгкое ежедневное повторение',
  'goal_regular': 'Обычный',
  'goal_regular_desc': 'Стабильная ежедневная практика',
  'goal_serious': 'Серьёзный',
  'goal_serious_desc': 'Целеустремлённый ученик',
  'goal_intense': 'Интенсивный',
  'goal_intense_desc': 'Максимальные результаты',
  'goal_questions_per_day': '{n} вопросов/день',
  'daily_goal': 'Дневная цель',
  'questions_short': 'вопросов',
  'goal_reached': 'Цель достигнута!',
  'goal_progress_title': 'Дневной прогресс',
  // Trend card
  // SRS Health card
  // Stats card

  // ============================================================
  // ACHIEVEMENTS - Trophies and achievements
  // ============================================================
  'achievements': 'Достижения',
  // Profile section
  'streak': 'Серия',
  'day_streak': 'день',
  'days_streak': 'дней',
  'unlocked': 'открыто',
  'earned': 'Получено',
  'locked': 'Закрыто',
  'progress_complete': 'Прогресс',
  'achievement_unlocked': 'Достижение получено!',
  'completed': 'Выполнено',
  'progress': 'Прогресс',
  'category_mastery': 'Мастерство',
  'category_dedication': 'Преданность',
  'category_consistency': 'Постоянство',
  'category_perfection': 'Совершенство',
  'category_explorer': 'Исследователь',
  // Mastery achievements
  'ach_first_spark': 'Первая искра',
  'ach_correct_5_desc': 'Ответьте правильно на 5 вопросов',
  'ach_rising_star': 'Восходящая звезда',
  'ach_correct_25_desc': 'Ответьте правильно на 25 вопросов',
  'ach_centurion': 'Центурион',
  'ach_correct_100_desc': 'Ответьте правильно на 100 вопросов',
  'ach_sage': 'Мудрец',
  'ach_correct_500_desc': 'Ответьте правильно на 500 вопросов',
  'ach_enlightened': 'Просветлённый',
  'ach_correct_2000_desc': 'Ответьте правильно на 2000 вопросов',
  // Dedication achievements
  'ach_first_step': 'Первый шаг',
  'ach_sessions_1_desc': 'Завершите первую сессию',
  'ach_committed': 'Преданный',
  'ach_sessions_10_desc': 'Завершите 10 сессий',
  'ach_devoted': 'Увлечённый',
  'ach_sessions_50_desc': 'Завершите 50 сессий',
  'ach_scholar': 'Учёный',
  'ach_sessions_200_desc': 'Завершите 200 сессий',
  'ach_grandmaster': 'Гроссмейстер',
  'ach_sessions_1000_desc': 'Завершите 1000 сессий',
  // Consistency achievements
  'ach_double_down': 'Удвоение',
  'ach_streak_2_desc': 'Поддерживайте серию 2 дня',
  'ach_week_warrior': 'Недельный воин',
  'ach_streak_7_desc': 'Поддерживайте серию 7 дней',
  'ach_monthly_master': 'Месячный мастер',
  'ach_streak_30_desc': 'Поддерживайте серию 30 дней',
  'ach_unstoppable': 'Неудержимый',
  'ach_streak_100_desc': 'Поддерживайте серию 100 дней',
  'ach_eternal_flame': 'Вечный огонь',
  'ach_streak_365_desc': 'Поддерживайте серию 365 дней',
  // Perfection achievements
  'ach_flawless': 'Безупречный',
  'ach_perfect_1_desc': 'Завершите 1 идеальную сессию',
  'ach_precision': 'Точность',
  'ach_perfect_5_desc': 'Завершите 5 идеальных сессий',
  'ach_perfectionist': 'Перфекционист',
  'ach_perfect_25_desc': 'Завершите 25 идеальных сессий',
  'ach_immaculate': 'Непогрешимый',
  'ach_perfect_100_desc': 'Завершите 100 идеальных сессий',
  'ach_transcendent': 'Трансцендентный',
  'ach_perfect_500_desc': 'Завершите 500 идеальных сессий',
  // Explorer achievements
  'ach_curious': 'Любопытный',
  'ach_questions_10_desc': 'Ответьте на 10 вопросов',
  'ach_inquisitive': 'Пытливый',
  'ach_questions_50_desc': 'Ответьте на 50 вопросов',
  'ach_adventurer': 'Искатель',
  'ach_questions_250_desc': 'Ответьте на 250 вопросов',
  'ach_voyager': 'Путешественник',
  'ach_questions_1000_desc': 'Ответьте на 1000 вопросов',
  'ach_infinite_mind': 'Бесконечный разум',
  'ach_questions_5000_desc': 'Ответьте на 5000 вопросов',

  // ============================================================
  // PREMIUM - Subscription and paywall
  // ============================================================
  'continue': 'Продолжить',
  'purchase_failed': 'Ошибка покупки. Попробуйте снова.',
  'restore_failed': 'Нет покупок для восстановления.',
  // New premium dialog
  // Document upload (Premium feature)
  // Premium carousel slides
  // Premium active state
  // Congratulations screen

  // ============================================================
  // STREAK CELEBRATION - Full-screen streak overlay
  // ============================================================
  'streak_celebrate_building': 'Вы формируете привычку!',
  'streak_celebrate_rolling': 'Вы на волне успеха!',
  'streak_celebrate_week': 'Почти целая неделя!',
  'streak_celebrate_dedicated': 'Невероятная целеустремлённость!',
  'streak_celebrate_month': 'Вас не остановить! Продолжайте!',
  'streak_celebrate_legend': 'Легендарная настойчивость!',
  'streak_celebrate_year': 'Целый год! Вы мастер!',
  'streak_celebrate_continue': 'Продолжить',

  // ============================================================
  // REFERRAL - Referral system
  // ============================================================

  // RATE APP

  // ============================================================
  // SETTINGS - App settings and preferences
  // ============================================================
  'settings': 'Настройки',
  'app_section': 'Приложение',
  'sound': 'Звук',
  'haptics': 'Вибрация',
  'text_scale': 'Масштаб текста',
  'language': 'Язык',
  // Notifications
  'reminders': 'Напоминания',
  'notification_time': 'Время напоминания',
  'notifications_off_system': 'Уведомления отключены в настройках системы',
  'clear_cache': 'Очистить кэш',
  'cache_cleared': 'Кэш очищен',
  'clear': 'Очистить',
  'cached_questions_count': '{n} элементов',
  'clear_cache_confirm':
      'Все кэшированные вопросы и решения будут удалены. Продолжить?',
  // Subscription management

  // ============================================================
  // SRS - Spaced Repetition System
  // ============================================================
  'no_reviews_due': 'Нет карточек для повторения. Продолжайте учиться.',
  'start_review': 'Начать повторение',
  'review_complete': 'Повторение завершено!',
  'reviewed': 'Повторено',
  'done': 'Готово',
  'exit_review': 'Выйти из повторения?',
  'exit_review_message': 'Ваш прогресс сохранён.',
  'remaining': 'осталось',
  'exit': 'Выйти',
  // Quick quiz from review cards
  'cards_to_review': 'карточек для повторения',
  'due_now': 'к повтору',

  // ============================================================
  // ONBOARDING
  // ============================================================
  'onboarding_choose_language': 'Выберите язык',
  'onboarding_profile_title': 'Давай познакомимся',
  'onboarding_profile_subtitle':
      'Твоё имя будет отображаться в достижениях и при шеринге',
  'onboarding_first_name': 'Имя',
  'onboarding_last_name': 'Фамилия',
  'onboarding_add_avatar': 'Добавить аватар',
  'onboarding_tap_to_change': 'Нажми, чтобы изменить',
  'onboarding_continue': 'Далее',
  // Premium onboarding page
  // Premium feature highlights
  // Subscription required screen
  'onboarding_enter_first_name': 'Пожалуйста, введите имя для продолжения',
  'onboarding_hello': 'Привет',
  'onboarding_welcome_tagline': 'Начнём учиться',

  // Hook Mini App
  'hook_title': 'Что вы изучаете?',
  'hook_subtitle': 'Введите любую тему и попробуйте быстрый тест',
  'hook_generate': 'Создать тест',
  'hook_loading': 'Создаём ваш тест...',
  'hook_loading_tip': 'ИИ генерирует вопросы специально для вас',
  'hook_results_title': 'Тест завершён!',
  'hook_score_perfect': 'Идеально! Вы прирождённый гений!',
  'hook_score_great': 'Впечатляюще! Почти идеально!',
  'hook_score_good': 'Отличное начало! Продолжайте!',
  'hook_score_ok': 'Хорошая попытка! Практика — залог успеха',
  'hook_score_low': 'Каждый эксперт когда-то был новичком',
  'hook_continue': 'Продолжить',
  'hook_skip': 'Пропустить',
  'hook_error_network': 'Нет подключения к интернету. Попробуйте снова.',
  'hook_error_generation': 'Не удалось создать вопросы. Попробуйте другую тему.',
  'hook_studies_prefix': '{name} изучает',

  // ============================================================
  // ROADMAPS - Study roadmaps feature
  // ============================================================
  'roadmaps': 'Карты',
  'search_roadmaps': 'Поиск карт...',
  'no_results': 'Ничего не найдено',
  'sections': 'Разделы',
  'topics': 'Темы',
  'study': 'Учить',
  'preparedness_explanation':
      'Ваша готовность основана на практике и точности. Больше правильных ответов — выше готовность.',
  'got_it': 'Понятно',
  'started': 'Начатые',
  'explore': 'Обзор',
  'no_started_roadmaps': 'Пока нет начатых курсов. Исследуйте и начните учиться!',
  'use_topics': 'Использовать темы',

  // ============================================================
  // ROADMAP CONTENT - Names, descriptions, and categories
  // ============================================================
  // Categories
  'category_social_sciences': 'Социальные науки',
  'category_science': 'Наука',
  'category_mathematics': 'Математика',
  'category_technology': 'Технологии',
  'category_humanities': 'Гуманитарные науки',
  'category_business': 'Бизнес',
  'category_languages': 'Языки',
  'category_exams': 'Экзамены',

  // Roadmap: Psychology 101
  // Roadmap: Introduction to Biology
  // Roadmap: Calculus I
  // Roadmap: Microeconomics
  // Roadmap: Intro to Computer Science

  // ============================================================
  // AUTH & SYNC
  // ============================================================
  'auth_error_generic': 'Произошла ошибка. Попробуйте ещё раз.',

  // Social
  'notifications': 'Уведомления',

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
  'level_short': 'Ур.',
  'error_share_failed': 'Не удалось поделиться',

  // ============================================================
  // SHAREABLE CARD LABELS - Share card images
  // ============================================================

  // ============================================================
  // NOTIFICATIONS - Push notification titles and bodies
  // ============================================================
  'notif_exam_7_days_title': 'Экзамен через 7 дней',
  'notif_exam_7_days_body': '{name} приближается! Пора начать повторение.',
  'notif_exam_3_days_title': 'Экзамен через 3 дня',
  'notif_exam_3_days_body': '{name} уже скоро! Сосредоточься на слабых местах.',
  'notif_exam_tomorrow_title': 'Экзамен завтра!',
  'notif_exam_tomorrow_body': '{name} завтра. Финальное повторение!',
  'notif_streak_title': 'Не теряй свою серию!',
  'notif_streak_body': 'Ты ещё не занимался сегодня. Не прерывай серию!',
  'notif_streak_title_2': 'Твоя серия ждёт!',
  'notif_streak_body_2': 'Нужна всего пара минут. Не сбавляй темп!',
  'notif_streak_title_3': 'Не останавливайся!',
  'notif_streak_body_3': 'У тебя отлично получается. Открой приложение и продолжи серию!',
  'notif_streak_title_4': 'Хватит 5 минут',
  'notif_streak_body_4': 'Сохрани серию — сделай небольшой урок сегодня.',
  'notif_streak_title_5': 'Ещё есть время позаниматься!',
  'notif_streak_body_5': 'Твоя серия на кону. Успей до конца дня!',
  'notif_challenge_title': 'Новые ежедневные задания!',
  'notif_challenge_body': 'Новые задания ждут. Сможешь выполнить все?',
  'notif_challenge_title_2': 'Задания на сегодня готовы!',
  'notif_challenge_body_2': 'Новые вопросы ждут тебя. Попробуй!',
  'notif_challenge_title_3': 'Готов проверить себя?',
  'notif_challenge_body_3': 'Ежедневные задания обновились. Вперёд!',
  'notif_challenge_title_4': 'Испытай себя сегодня!',
  'notif_challenge_body_4': 'Узнай, сколько ты уже выучил. Новые задания ждут!',
  'notif_challenge_title_5': 'Время расти!',
  'notif_challenge_body_5': 'Новые задания уже здесь. Зарабатывай XP и прокачивай знания!',
  'notif_review_title': 'Карточки ждут повторения!',
  'notif_review_body': 'У тебя есть карточки на повторение. Быстрый обзор сохранит знания!',
  'notif_review_title_2': 'Время повторить!',
  'notif_review_body_2': 'Укрепи память — карточки для повторения ждут.',
  'notif_review_title_3': 'Не забудь повторить!',
  'notif_review_body_3': 'Интервальное повторение работает лучше всего, когда ты повторяешь вовремя.',

  // ============================================================
  // ERROR MESSAGES - User-facing API and service errors
  // ============================================================
  'error_quota_exceeded': 'Лимит API превышен. Попробуйте позже.',
  'error_network': 'Ошибка сети. Проверьте подключение.',
  'error_timeout': 'Время ожидания истекло. Попробуйте снова.',
  'error_service_unavailable': 'Сервис временно недоступен. Попробуйте снова.',
  'error_ai_no_content': 'ИИ не смог сгенерировать контент. Попробуйте другую тему.',
  'error_content_blocked': 'Этот контент недоступен в нашем приложении. Пожалуйста, выберите учебную тему.',
  'error_safety_filter': 'Тема ограничена фильтрами безопасности. Попробуйте другую тему.',
  'error_recitation': 'Контент слишком похож на существующие источники. Перефразируйте запрос.',
  'error_empty_response': 'Ответ ИИ пуст. Попробуйте снова.',
  'error_invalid_format': 'ИИ вернул пустой или неверный формат.',
  'error_invalid_structure': 'ИИ вернул неверный формат (несоответствие структуры).',
  'error_no_internet': 'Нет подключения к интернету. Проверьте сеть и попробуйте снова.',
  'error_exam_no_subtopics': 'У экзамена нет подтем',

  // ============================================================
  // MISSING TRANSLATIONS - Previously hardcoded strings
  // ============================================================
  // Solution view
  'solution_ai_subtitle': 'Объяснение с помощью ИИ',
  'solution_generating': 'Генерация объяснения...',
  // Error fallbacks
  'error_unknown': 'Неизвестная ошибка',
  // Rate limiter
  'error_rate_limit_wait': 'Пожалуйста, подождите немного перед следующим запросом.',
  'error_rate_limit_minute': 'Лимит запросов достигнут. Подождите минуту.',
  'error_rate_limit_hour': 'Часовой лимит достигнут. Попробуйте позже.',
  'error_rate_limit_day': 'Дневной лимит достигнут. Попробуйте завтра.',
  'error_session_limit': 'Лимит сессии достигнут. Подождите перед началом новой сессии.',
  'error_max_questions': 'Максимум вопросов для этой сессии. Начните новую сессию.',
  // Daily question limit
  'daily_limit_reached': 'Вы достигли дневного лимита вопросов. Возвращайтесь завтра или обновитесь!',
  // Auth errors
  'error_auth_failed': 'Ошибка аутентификации',
  // Exam file
  'error_pdf_encrypted': 'Этот PDF защищён паролем и не может быть обработан.',
  'error_file_too_large': 'Файл слишком большой. Максимальный размер — 10 МБ.',
  'error_too_many_pages': 'В PDF слишком много страниц. Максимум — 25.',
  // Attachments
  'attachments': 'Вложения',
  'add_attachment': 'Добавить файл',
  'max_attachments': 'Максимум {count} файлов на экзамен',
  'camera': 'Камера',
  'gallery': 'Галерея',
  'file': 'Файл',
  'analyzing_attachments': 'Анализ содержимого вложений...',
  'extraction_retry_success': 'Вложение успешно повторно проанализировано',
  'extraction_retry_failed': 'Не удалось повторно проанализировать вложение',
  // AI topic generation
  'ai_generate_topics': 'AI Темы',
  'error_generate_topics': 'Не удалось сгенерировать темы',
  'error_name_required_for_ai': 'Сначала введите название экзамена',
  // Profile hints
  'hint_first_name': 'Имя',
  'hint_last_name': 'Фамилия',
  // XP Level titles
  'xp_level_newcomer': 'Новичок',
  'xp_level_student': 'Студент',
  'xp_level_learner': 'Ученик',
  'xp_level_apprentice': 'Подмастерье',
  'xp_level_scholar': 'Знаток',
  'xp_level_achiever': 'Достигатель',
  'xp_level_expert': 'Эксперт',
  'xp_level_master': 'Мастер',
  'xp_level_grandmaster': 'Грандмастер',
  'xp_level_legend': 'Легенда',
  'xp_level_mythic': 'Мифический',
  'xp_level_transcendent': 'Трансцендент',
  'xp_level_enlightened': 'Просветлённый',
  'xp_level_sage': 'Мудрец',
  'xp_level_oracle': 'Оракул',
  'xp_level_visionary': 'Визионер',
  'xp_level_luminary': 'Светило',
  'xp_level_paragon': 'Образец',
  'xp_level_titan': 'Титан',
  'xp_level_apex': 'Вершина',
  'xp_level_apex_n': 'Вершина {n}',

  // Onboarding agreement (COPPA / Apple Nov 2025)
  'agreement_accept': 'Принять и Продолжить',
};

/// Localized subject examples for Russian
const localizedSubjectsRu = [
  'Квантовая механика',
  'Всемирная история',
  'Органическая химия',
  'Микроэкономика',
  'Матанализ',
  'Психология',
  'История искусств',
  'Информатика',
  'Молекулярная биология',
  'Философия',
  'Литература',
  'Астрономия',
  'Социология',
  'Теория музыки',
  'Политология',
  'Лингвистика',
  'Машинное обучение',
  'Анатомия человека',
  'Конституционное право',
  'Статистика',
  'Экология',
  'Графический дизайн',
  'Нейронаука',
  'Древний Рим',
  'Предпринимательство',
  'Испанская грамматика',
];
