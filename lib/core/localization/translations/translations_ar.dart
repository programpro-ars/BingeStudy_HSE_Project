/// Arabic translations for Binge Study
library;

const translationsAr = {
  // ============================================================
  // COMMON - Shared across multiple features
  // ============================================================
  'cancel': 'إلغاء',
  'change': 'تغيير',
  'save': 'حفظ',
  'delete': 'حذف',
  'back': 'رجوع',
  'finish': 'إنهاء',
  'error': 'خطأ: ',
  'error_loading_question': 'خطأ في تحميل السؤال',
  'choose_avatar': 'اختر صورة رمزية',
  'tap_below': 'انقر أدناه',
  'true_option': 'صحيح',
  'false_option': 'خطأ',
  'no_topics_provided': 'لم يتم تقديم مواضيع',
  'past': 'سابق',
  // Loading tips
  'tip_be_precise': 'نصيحة: كن دقيقاً للحصول على أسئلة ذات صلة',
  'tip_combine_topics': 'نصيحة: اجمع بين المواضيع لروابط فريدة',
  'tip_use_subfields': 'نصيحة: استخدم تخصصات محددة مثل "الكيمياء العضوية"',
  'tip_practice_varied': 'نصيحة: تدرّب بمستويات صعوبة متنوعة بانتظام',
  'tip_review_solutions': 'نصيحة: راجع الحلول لتتعلم من الأخطاء',
  'tip_explain_answers': 'نصيحة: اشرح الإجابات لنفسك أولاً',
  'tip_focus_weak': 'نصيحة: ركّز على نقاط الضعف تحديداً',

  // ============================================================
  // NAVIGATION - Bottom navigation and routing
  // ============================================================
  'nav_learn': 'تعلّم',
  'nav_exams': 'الامتحانات',
  'nav_maps': 'الخرائط',
  'nav_trophies': 'الجوائز',

  // ============================================================
  // LEARN - Study session and quiz features
  // ============================================================
  'hint': 'أدخل موضوعاً...',
  'question': 'سؤال',
  'score': 'نتيجتك: ',
  'try_again': 'القائمة الرئيسية',
  'Warmup': 'إحماء',
  'Beginner': 'مبتدئ',
  'Intermediate': 'متوسط',
  'Advanced': 'متقدم',
  'Adult': 'متوسط',
  'Expert': 'خبير',
  'swipe': 'اسحب',
  'solution': 'الحل',
  'outstanding': 'ممتاز!',
  'good_job': 'أحسنت!',
  'keep_practicing': 'واصل التدريب!',
  'add_topic': '+ إضافة موضوع آخر',
  'topic_limit': 'تم بلوغ حد المواضيع',
  'answer_first': 'أجب أولاً',
  'correct_answer': 'الإجابة الصحيحة',
  'type_answer': 'أدخل إجابتك...',
  'submit_answer': 'إرسال',
  'model_answer': 'الإجابة الصحيحة',
  'select_answers': 'اختر جميع الإجابات الصحيحة',
  'hold_drag_reorder': 'اضغط مع السحب لإعادة الترتيب',
  'confirm_selection': 'تأكيد',
  'finish_quiz_title': 'إنهاء الاختبار؟',
  'finish_quiz_message':
      'هل أنت متأكد من الإنهاء؟ سيتم حفظ تقدمك وستظهر نتائجك.',
  // From File feature
  'from_file': 'من ملف',
  'from_file_title': 'استيراد من ملف',
  'from_file_desc':
      'ارفع امتحاناً أو منهجاً أو مادة دراسية لاستخراج المواضيع تلقائياً',
  'from_file_formats': 'المدعوم: PDF، PNG، JPG، WEBP',
  'from_file_select': 'اختر ملفاً',
  'from_file_analyzing': 'جارٍ تحليل مستندك...',
  'from_file_extracting': 'استخراج المواضيع بالذكاء الاصطناعي',
  'from_file_extracting_text': 'جارٍ استخراج النص من المستند...',
  'from_file_processing_chunk': 'جارٍ تحليل القسم {current} من {total}...',
  'from_file_merging_results': 'جارٍ دمج النتائج...',
  'from_file_success': 'تم استخراج المواضيع',
  'from_file_topics': 'المواضيع المكتشفة',
  'from_file_create_exam': 'إنشاء امتحان والدراسة',
  'from_file_error': 'فشل تحليل الملف',
  'retry': 'إعادة المحاولة',
  // Camera feature
  'take_photo': 'التقاط صورة',
  'from_gallery': 'اختيار من المعرض',

  // ============================================================
  // EXAMS - Exam tracking and preparation
  // ============================================================
  'create_exam': 'إنشاء امتحان',
  'add_exam': 'إضافة امتحان',
  'exam_singular': 'امتحان',
  'exam_plural': 'امتحانات',
  'edit_exam': 'تعديل الامتحان',
  'exam_name': 'اسم الامتحان',
  'exam_name_hint': 'مثلاً امتحان الفيزياء النصفي',
  'no_date': 'لم يتم تحديد تاريخ',
  'subtopics': 'المواضيع الفرعية',
  'subtopics_hint': 'مثلاً ميكانيكا الكم',
  'max_subtopics': 'الحد الأقصى 5 مواضيع فرعية',
  'preparedness': 'الاستعداد',
  'no_exams': 'لا توجد امتحانات بعد',
  'no_exams_desc': 'أنشئ أول امتحان لتتبع تقدم تحضيرك',
  'days_until': 'أيام حتى',
  'today': 'اليوم!',
  'tomorrow': 'غداً',
  'delete_exam': 'حذف الامتحان',
  'delete_exam_confirm': 'هل أنت متأكد من حذف هذا الامتحان؟',
  // Exam Detail Page
  'questions': 'أسئلة',
  // Preparedness tiers
  // Exam form
  'create_exam_desc': 'أضف امتحاناً لتتبع تحضيرك',
  'edit_exam_desc': 'حدّث تفاصيل امتحانك',
  'error_exam_name_required': 'يرجى إدخال اسم الامتحان',
  'error_subtopic_required': 'يرجى إضافة موضوع فرعي واحد على الأقل',
  'error_save_exam': 'فشل حفظ الامتحان. يرجى المحاولة مرة أخرى.',
  'error_delete_exam': 'فشل حذف الامتحان. يرجى المحاولة مرة أخرى.',

  // ============================================================
  // STATS - Statistics and analytics
  // ============================================================
  'accuracy': 'الدقة',
  'correct_short': 'صحيح',
  'wrong_short': 'خطأ',
  'total_short': 'إجمالي',
  'analyzing': 'جارٍ التحليل...',
  'generating': 'جارٍ التوليد...',
  // XP and Level
  'xp': 'XP',
  'xp_to_level': 'للمستوى',
  'sessions': 'الجلسات',
  // Daily Challenges
  'daily_challenges': 'التحديات اليومية',
  'no_challenges_today': 'لا تحديات اليوم',
  // Challenge titles
  'challenge_warm_up': 'إحماء',
  'challenge_quick_win': 'فوز سريع',
  'challenge_get_going': 'انطلق',
  'challenge_keep_rolling': 'واصل',
  'challenge_sharp_mind': 'عقل حاد',
  'challenge_double_up': 'ضاعف',
  'challenge_power_hour': 'ساعة القوة',
  'challenge_ace_it': 'تفوّق',
  'challenge_flawless': 'بلا أخطاء',
  // Challenge descriptions
  'challenge_answer_n': 'أجب عن {n} أسئلة',
  'challenge_get_n_right': 'أجب {n} إجابات صحيحة',
  'challenge_start_session': 'ابدأ جلسة',
  'challenge_complete_n_sessions': 'أكمل {n} جلسات',
  'challenge_perfect_session': 'احصل على 100% في جلسة',
  // Daily Goal
  'theme_title': 'اختر المظهر',
  'theme_subtitle': 'اختر الشكل الذي يناسبك',
  'theme_dark': 'داكن',
  'theme_dark_desc': 'مريح للعيون، مثالي للدراسة الليلية',
  'theme_light': 'فاتح',
  'theme_light_desc': 'نظيف ومشرق للتركيز النهاري',
  'theme_auto': 'تلقائي',
  'theme_auto_desc': 'يتوافق مع مظهر جهازك الحالي',
  'theme_mode': 'المظهر',
  'goal_title': 'حدد هدفك اليومي',
  'goal_casual': 'عادي',
  'goal_casual_desc': 'مراجعة يومية خفيفة',
  'goal_regular': 'منتظم',
  'goal_regular_desc': 'تدريب يومي ثابت',
  'goal_serious': 'جاد',
  'goal_serious_desc': 'متعلم ملتزم',
  'goal_intense': 'مكثف',
  'goal_intense_desc': 'أقصى النتائج',
  'goal_questions_per_day': '{n} أسئلة/يوم',
  'daily_goal': 'الهدف اليومي',
  'questions_short': 'أسئلة',
  'goal_reached': 'تم تحقيق الهدف!',
  'goal_progress_title': 'التقدم اليومي',
  // Trend card
  // SRS Health card
  // Stats card

  // ============================================================
  // ACHIEVEMENTS - Trophies and achievements
  // ============================================================
  'achievements': 'الإنجازات',
  // Profile section
  'streak': 'السلسلة',
  'day_streak': 'يوم',
  'days_streak': 'أيام',
  'unlocked': 'مفتوح',
  'earned': 'مكتسب',
  'locked': 'مقفل',
  'progress_complete': 'مكتمل',
  'achievement_unlocked': 'تم فتح إنجاز!',
  'completed': 'مكتمل',
  'progress': 'التقدم',
  'category_mastery': 'الإتقان',
  'category_dedication': 'التفاني',
  'category_consistency': 'الاستمرارية',
  'category_perfection': 'الكمال',
  'category_explorer': 'المستكشف',
  // Mastery achievements
  'ach_first_spark': 'الشرارة الأولى',
  'ach_correct_5_desc': 'أجب عن 5 أسئلة بشكل صحيح',
  'ach_rising_star': 'نجم صاعد',
  'ach_correct_25_desc': 'أجب عن 25 سؤالاً بشكل صحيح',
  'ach_centurion': 'المئوي',
  'ach_correct_100_desc': 'أجب عن 100 سؤال بشكل صحيح',
  'ach_sage': 'الحكيم',
  'ach_correct_500_desc': 'أجب عن 500 سؤال بشكل صحيح',
  'ach_enlightened': 'المتنوّر',
  'ach_correct_2000_desc': 'أجب عن 2000 سؤال بشكل صحيح',
  // Dedication achievements
  'ach_first_step': 'الخطوة الأولى',
  'ach_sessions_1_desc': 'أكمل جلستك الأولى',
  'ach_committed': 'ملتزم',
  'ach_sessions_10_desc': 'أكمل 10 جلسات دراسية',
  'ach_devoted': 'مخلص',
  'ach_sessions_50_desc': 'أكمل 50 جلسة دراسية',
  'ach_scholar': 'عالِم',
  'ach_sessions_200_desc': 'أكمل 200 جلسة دراسية',
  'ach_grandmaster': 'أستاذ كبير',
  'ach_sessions_1000_desc': 'أكمل 1000 جلسة دراسية',
  // Consistency achievements
  'ach_double_down': 'مضاعفة',
  'ach_streak_2_desc': 'حافظ على سلسلة يومين',
  'ach_week_warrior': 'محارب الأسبوع',
  'ach_streak_7_desc': 'حافظ على سلسلة 7 أيام',
  'ach_monthly_master': 'سيد الشهر',
  'ach_streak_30_desc': 'حافظ على سلسلة 30 يوماً',
  'ach_unstoppable': 'لا يُوقف',
  'ach_streak_100_desc': 'حافظ على سلسلة 100 يوم',
  'ach_eternal_flame': 'الشعلة الأبدية',
  'ach_streak_365_desc': 'حافظ على سلسلة 365 يوماً',
  // Perfection achievements
  'ach_flawless': 'بلا عيوب',
  'ach_perfect_1_desc': 'أكمل جلسة مثالية واحدة',
  'ach_precision': 'الدقة',
  'ach_perfect_5_desc': 'أكمل 5 جلسات مثالية',
  'ach_perfectionist': 'الكمالي',
  'ach_perfect_25_desc': 'أكمل 25 جلسة مثالية',
  'ach_immaculate': 'منقطع النظير',
  'ach_perfect_100_desc': 'أكمل 100 جلسة مثالية',
  'ach_transcendent': 'المتسامي',
  'ach_perfect_500_desc': 'أكمل 500 جلسة مثالية',
  // Explorer achievements
  'ach_curious': 'فضولي',
  'ach_questions_10_desc': 'أجب عن 10 أسئلة',
  'ach_inquisitive': 'باحث',
  'ach_questions_50_desc': 'أجب عن 50 سؤالاً',
  'ach_adventurer': 'مغامر',
  'ach_questions_250_desc': 'أجب عن 250 سؤالاً',
  'ach_voyager': 'رحّالة',
  'ach_questions_1000_desc': 'أجب عن 1000 سؤال',
  'ach_infinite_mind': 'العقل اللامتناهي',
  'ach_questions_5000_desc': 'أجب عن 5000 سؤال',

  // ============================================================
  // PREMIUM - Subscription and paywall
  // ============================================================
  'continue': 'متابعة',
  'purchase_failed': 'فشل الشراء. يرجى المحاولة مرة أخرى.',
  'restore_failed': 'لا توجد مشتريات للاستعادة.',
  // New premium dialog
  // Document upload (Premium feature)
  // Premium carousel slides
  // Premium active state
  // Congratulations screen

  // ============================================================
  // STREAK CELEBRATION - Full-screen streak overlay
  // ============================================================
  'streak_celebrate_building': 'أنت تبني عادة!',
  'streak_celebrate_rolling': 'أنت في قمة الأداء!',
  'streak_celebrate_week': 'أسبوع كامل تقريباً!',
  'streak_celebrate_dedicated': 'تفانٍ لا يُصدّق!',
  'streak_celebrate_month': 'لا يُوقف! واصل!',
  'streak_celebrate_legend': 'التزام أسطوري!',
  'streak_celebrate_year': 'سنة كاملة! أنت أستاذ!',
  'streak_celebrate_continue': 'متابعة',

  // ============================================================
  // REFERRAL - Referral system
  // ============================================================

  // ============================================================
  // RATE APP - In-app review prompt
  // ============================================================

  // ============================================================
  // SETTINGS - App settings and preferences
  // ============================================================
  'settings': 'الإعدادات',
  'app_section': 'التطبيق',
  'sound': 'الصوت',
  'haptics': 'الاهتزاز',
  'text_scale': 'حجم النص',
  'language': 'اللغة',
  // Notifications
  'reminders': 'التذكيرات',
  'notification_time': 'وقت التذكير',
  'notifications_off_system': 'الإشعارات معطلة في إعدادات النظام',
  'clear_cache': 'مسح التخزين المؤقت',
  'cache_cleared': 'تم مسح التخزين المؤقت',
  'clear': 'مسح',
  'cached_questions_count': '{n} عناصر',
  'clear_cache_confirm':
      'سيؤدي هذا إلى حذف جميع الأسئلة والحلول المخزنة مؤقتاً. هل تريد المتابعة؟',
  // Subscription management

  // ============================================================
  // SRS - Spaced Repetition System
  // ============================================================
  'no_reviews_due': 'لا مراجعات مستحقة. واصل الدراسة لبناء مجموعتك.',
  'start_review': 'بدء المراجعة',
  'review_complete': 'اكتملت المراجعة!',
  'reviewed': 'تمت المراجعة',
  'done': 'تم',
  'exit_review': 'الخروج من المراجعة؟',
  'exit_review_message': 'تم حفظ تقدمك.',
  'remaining': 'متبقي',
  'exit': 'خروج',
  // Quick quiz from review cards
  'cards_to_review': 'بطاقات للمراجعة',
  'due_now': 'مستحقة',

  // ============================================================
  // ONBOARDING
  // ============================================================
  'onboarding_choose_language': 'اختر لغتك',
  'onboarding_profile_title': 'دعنا نتعرف عليك',
  'onboarding_profile_subtitle':
      'سيظهر اسمك على الإنجازات والنتائج المشاركة',
  'onboarding_first_name': 'الاسم الأول',
  'onboarding_last_name': 'اسم العائلة',
  'onboarding_add_avatar': 'إضافة صورة',
  'onboarding_tap_to_change': 'اضغط للتغيير',
  'onboarding_continue': 'متابعة',
  // Premium onboarding page
  // Premium feature highlights
  // Subscription required screen
  'onboarding_enter_first_name': 'يرجى إدخال اسمك الأول للمتابعة',
  'onboarding_hello': 'مرحباً',
  'onboarding_welcome_tagline': 'لنبدأ التعلم',
  // Hook Mini App
  'hook_title': 'ماذا تدرس؟',
  'hook_subtitle': 'أدخل أي موضوع وجرّب اختباراً سريعاً',
  'hook_generate': 'إنشاء الاختبار',
  'hook_loading': 'جارٍ إنشاء اختبارك...',
  'hook_loading_tip': 'الذكاء الاصطناعي يُعدّ أسئلة مخصصة لك',
  'hook_results_title': 'اكتمل الاختبار!',
  'hook_score_perfect': 'ممتاز! أنت موهبة طبيعية!',
  'hook_score_great': 'رائع! شبه مثالي!',
  'hook_score_good': 'بداية جيدة! استمر!',
  'hook_score_ok': 'محاولة جيدة! الممارسة تصنع الإتقان',
  'hook_score_low': 'كل خبير كان مبتدئاً يوماً ما',
  'hook_continue': 'متابعة',
  'hook_skip': 'تخطي',
  'hook_error_network': 'لا يوجد اتصال بالإنترنت. يرجى المحاولة مرة أخرى.',
  'hook_error_generation': 'تعذّر إنشاء الأسئلة. جرّب موضوعاً آخر.',
  'hook_studies_prefix': '{name} يدرس',

  // ============================================================
  // ROADMAPS - Study roadmaps feature
  // ============================================================
  'roadmaps': 'خرائط الدراسة',
  'search_roadmaps': 'البحث في الخرائط...',
  'no_results': 'لا توجد نتائج',
  'sections': 'الأقسام',
  'topics': 'المواضيع',
  'study': 'ادرس',
  'preparedness_explanation':
      'يعتمد مستوى استعدادك على الممارسة والدقة. المزيد من الإجابات الصحيحة يؤدي لاستعداد أعلى.',
  'got_it': 'فهمت',
  'started': 'بدأت',
  'explore': 'استكشف',
  'no_started_roadmaps': 'لم تبدأ أي خريطة بعد. استكشف وابدأ التعلم!',
  'use_topics': 'استخدم المواضيع',

  // ============================================================
  // ROADMAP CONTENT - Names, descriptions, and categories
  // ============================================================
  // Categories
  'category_social_sciences': 'العلوم الاجتماعية',
  'category_science': 'العلوم',
  'category_mathematics': 'الرياضيات',
  'category_technology': 'التكنولوجيا',
  'category_humanities': 'العلوم الإنسانية',
  'category_business': 'الأعمال',
  'category_languages': 'اللغات',
  'category_exams': 'الامتحانات',

  // Roadmap: Psychology 101
  // Roadmap: Introduction to Biology
  // Roadmap: Calculus I
  // Roadmap: Microeconomics
  // Roadmap: Intro to Computer Science

  // ============================================================
  // AUTH & SYNC
  // ============================================================
  'auth_error_generic': 'حدث خطأ ما. يرجى المحاولة مرة أخرى.',

  // Social
  'notifications': 'الإشعارات',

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
  'level_short': 'مست.',
  'error_share_failed': 'فشلت المشاركة',

  // ============================================================
  // SHAREABLE CARD LABELS - Share card images
  // ============================================================

  // ============================================================
  // NOTIFICATIONS - Push notification titles and bodies
  // ============================================================
  'notif_exam_7_days_title': 'الامتحان بعد 7 أيام',
  'notif_exam_7_days_body': '{name} قريب! حان وقت المراجعة.',
  'notif_exam_3_days_title': 'الامتحان بعد 3 أيام',
  'notif_exam_3_days_body': '{name} وشيك! ركّز على نقاط الضعف.',
  'notif_exam_tomorrow_title': 'الامتحان غداً!',
  'notif_exam_tomorrow_body': '{name} غداً. وقت المراجعة النهائية!',
  'notif_streak_title': 'حافظ على سلسلتك!',
  'notif_streak_body': 'لم تدرس اليوم بعد. لا تكسر سلسلتك!',
  'notif_streak_title_2': 'سلسلتك بانتظارك!',
  'notif_streak_body_2': 'بضع دقائق تكفي. حافظ على الزخم!',
  'notif_streak_title_3': 'لا تتوقف الآن!',
  'notif_streak_body_3': 'أداؤك رائع. افتح التطبيق وواصل سلسلتك!',
  'notif_streak_title_4': '5 دقائق فقط تكفي',
  'notif_streak_body_4': 'احمِ سلسلتك بجلسة دراسية سريعة اليوم.',
  'notif_streak_title_5': 'لا يزال هناك وقت للدراسة!',
  'notif_streak_body_5': 'سلسلتك على المحك. ادرس قبل نهاية اليوم!',
  'notif_challenge_title': 'تحديات يومية جديدة!',
  'notif_challenge_body': 'تحديات جديدة بانتظارك. هل تستطيع إكمالها كلها؟',
  'notif_challenge_title_2': 'تحديات اليوم جاهزة!',
  'notif_challenge_body_2': 'أسئلة جديدة بانتظارك. جرّبها!',
  'notif_challenge_title_3': 'مستعد لاختبار نفسك؟',
  'notif_challenge_body_3': 'تحدياتك اليومية تحدّثت. هيا بنا!',
  'notif_challenge_title_4': 'تحدَّ نفسك اليوم!',
  'notif_challenge_body_4': 'اكتشف كم تعلمت. تحديات جديدة متاحة الآن!',
  'notif_challenge_title_5': 'حان وقت الارتقاء!',
  'notif_challenge_body_5': 'تحديات اليوم هنا. اكسب نقاط خبرة وطوّر مهاراتك!',
  'notif_review_title': 'البطاقات جاهزة للمراجعة!',
  'notif_review_body': 'لديك بطاقات مستحقة. مراجعة سريعة تحافظ على المعرفة!',
  'notif_review_title_2': 'حان وقت المراجعة!',
  'notif_review_body_2': 'عزّز ذاكرتك — بطاقات المراجعة بانتظارك.',
  'notif_review_title_3': 'لا تنسَ المراجعة!',
  'notif_review_body_3': 'التكرار المتباعد يعمل أفضل عندما تراجع في الوقت المناسب.',

  // ============================================================
  // ERROR MESSAGES - User-facing API and service errors
  // ============================================================
  'error_quota_exceeded': 'تم تجاوز حصة API. يرجى المحاولة لاحقاً.',
  'error_network': 'خطأ في الشبكة. يرجى التحقق من اتصالك.',
  'error_timeout': 'انتهت مهلة الطلب. يرجى المحاولة مرة أخرى.',
  'error_service_unavailable': 'الخدمة غير متاحة مؤقتاً. يرجى المحاولة مرة أخرى.',
  'error_ai_no_content': 'تعذر على AI إنشاء المحتوى. يرجى تجربة موضوع آخر.',
  'error_content_blocked': 'هذا المحتوى غير متاح في تطبيقنا. يرجى اختيار موضوع تعليمي.',
  'error_safety_filter': 'الموضوع مقيد بفلاتر الأمان. يرجى تجربة موضوع آخر.',
  'error_recitation': 'المحتوى مشابه جداً لمصادر موجودة. يرجى إعادة صياغة طلبك.',
  'error_empty_response': 'كانت استجابة AI فارغة. يرجى المحاولة مرة أخرى.',
  'error_invalid_format': 'أرجع AI تنسيقاً فارغاً أو غير صالح.',
  'error_invalid_structure': 'أرجع AI تنسيقاً غير صالح (عدم تطابق البنية).',
  'error_no_internet': 'لا يوجد اتصال بالإنترنت. يرجى التحقق من الشبكة والمحاولة مرة أخرى.',
  'error_exam_no_subtopics': 'الامتحان لا يحتوي على مواضيع فرعية',

  // ============================================================
  // MISSING TRANSLATIONS - Previously hardcoded strings
  // ============================================================
  // Solution view
  'solution_ai_subtitle': 'شرح بالذكاء الاصطناعي',
  'solution_generating': 'جارٍ إنشاء الشرح...',
  // Error fallbacks
  'error_unknown': 'خطأ غير معروف',
  // Rate limiter
  'error_rate_limit_wait': 'يرجى الانتظار لحظة قبل إرسال طلب آخر.',
  'error_rate_limit_minute': 'تم بلوغ حد المعدل. يرجى الانتظار دقيقة.',
  'error_rate_limit_hour': 'تم بلوغ الحد بالساعة. يرجى المحاولة لاحقاً.',
  'error_rate_limit_day': 'تم بلوغ الحد اليومي. يرجى المحاولة غداً.',
  'error_session_limit': 'تم بلوغ حد الجلسات. يرجى الانتظار قبل بدء جلسة جديدة.',
  'error_max_questions': 'تم بلوغ الحد الأقصى للأسئلة في هذه الجلسة. يرجى بدء جلسة جديدة.',
  // Daily question limit
  'daily_limit_reached': 'لقد وصلت إلى الحد اليومي للأسئلة. عد غداً أو قم بالترقية!',
  // Auth errors
  'error_auth_failed': 'فشل المصادقة',
  // Exam file
  'error_pdf_encrypted': 'ملف PDF محمي بكلمة مرور ولا يمكن معالجته.',
  'error_file_too_large': 'الملف كبير جداً. الحد الأقصى 10 ميجابايت.',
  'error_too_many_pages': 'يحتوي PDF على صفحات كثيرة جداً. الحد الأقصى 25 صفحة.',
  // Attachments
  'attachments': 'المرفقات',
  'add_attachment': 'إضافة ملف',
  'max_attachments': 'الحد الأقصى {count} ملفات لكل امتحان',
  'camera': 'الكاميرا',
  'gallery': 'المعرض',
  'file': 'ملف',
  'analyzing_attachments': 'جارٍ تحليل محتوى المرفق...',
  'extraction_retry_success': 'تمت إعادة تحليل المرفق بنجاح',
  'extraction_retry_failed': 'فشل في إعادة تحليل المرفق',
  // AI topic generation
  'ai_generate_topics': 'مواضيع AI',
  'error_generate_topics': 'تعذر إنشاء المواضيع',
  'error_name_required_for_ai': 'أدخل اسم الامتحان أولاً',
  // Profile hints
  'hint_first_name': 'الاسم الأول',
  'hint_last_name': 'اسم العائلة',
  // XP Level titles
  'xp_level_newcomer': 'وافد جديد',
  'xp_level_student': 'طالب',
  'xp_level_learner': 'متعلم',
  'xp_level_apprentice': 'مبتدئ',
  'xp_level_scholar': 'عالِم',
  'xp_level_achiever': 'مُنجز',
  'xp_level_expert': 'خبير',
  'xp_level_master': 'ماهر',
  'xp_level_grandmaster': 'أستاذ كبير',
  'xp_level_legend': 'أسطورة',
  'xp_level_mythic': 'خرافي',
  'xp_level_transcendent': 'متسامٍ',
  'xp_level_enlightened': 'متنوّر',
  'xp_level_sage': 'حكيم',
  'xp_level_oracle': 'عرّاف',
  'xp_level_visionary': 'صاحب رؤية',
  'xp_level_luminary': 'مُنير',
  'xp_level_paragon': 'نموذج',
  'xp_level_titan': 'عملاق',
  'xp_level_apex': 'القمة',
  'xp_level_apex_n': 'القمة {n}',

  // Onboarding agreement (COPPA / Apple Nov 2025)
  'agreement_accept': 'موافق ومتابعة',
};

/// Localized subject examples for Arabic
const localizedSubjectsAr = [
  'ميكانيكا الكم',
  'التاريخ العالمي',
  'الكيمياء العضوية',
  'الاقتصاد الجزئي',
  'التفاضل والتكامل',
  'علم النفس',
  'تاريخ الفن',
  'علوم الحاسوب',
  'الأحياء الجزيئية',
  'الفلسفة',
  'الأدب الإنجليزي',
  'علم الفلك',
  'علم الاجتماع',
  'نظرية الموسيقى',
  'العلوم السياسية',
  'اللسانيات',
  'التعلم الآلي',
  'تشريح الإنسان',
  'القانون الدستوري',
  'الإحصاء',
  'العلوم البيئية',
  'التصميم الجرافيكي',
  'علم الأعصاب',
  'روما القديمة',
  'ريادة الأعمال',
  'القواعد الإسبانية',
];
