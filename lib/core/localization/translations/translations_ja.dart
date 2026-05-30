/// Japanese translations for Binge Study
library;

const translationsJa = {
  // ============================================================
  // COMMON - Shared across multiple features
  // ============================================================
  'cancel': 'キャンセル',
  'change': '変更',
  'save': '保存',
  'delete': '削除',
  'back': '戻る',
  'finish': '完了',
  'error': 'エラー：',
  'error_loading_question': '問題の読み込みエラー',
  'choose_avatar': 'アバターを選択',
  'tap_below': '下をタップ',
  'true_option': '正しい',
  'false_option': '間違い',
  'no_topics_provided': 'トピックが指定されていません',
  'past': '過去',
  // Loading tips
  'tip_be_precise': 'ヒント：正確に入力するとより適切な問題が生成されます',
  'tip_combine_topics': 'ヒント：トピックを組み合わせてユニークな学習を',
  'tip_use_subfields': "ヒント：「有機化学」のように具体的な分野名を使いましょう",
  'tip_practice_varied': 'ヒント：さまざまな難易度で練習しましょう',
  'tip_review_solutions': 'ヒント：解説を見て間違いから学びましょう',
  'tip_explain_answers': 'ヒント：まず自分で答えを説明してみましょう',
  'tip_focus_weak': 'ヒント：苦手な分野に集中しましょう',

  // ============================================================
  // NAVIGATION - Bottom navigation and routing
  // ============================================================
  'nav_learn': '学習',
  'nav_exams': '試験',
  'nav_maps': 'マップ',
  'nav_trophies': 'トロフィー',

  // ============================================================
  // LEARN - Study session and quiz features
  // ============================================================
  'hint': 'トピックを入力...',
  'question': '問題',
  'score': 'スコア：',
  'try_again': 'メインメニュー',
  'Warmup': 'ウォームアップ',
  'Beginner': '初級',
  'Intermediate': '中級',
  'Advanced': '上級',
  'Adult': '中級',
  'Expert': 'エキスパート',
  'swipe': 'スワイプ',
  'solution': '解答',
  'outstanding': '素晴らしい！',
  'good_job': 'よくできました！',
  'keep_practicing': '練習を続けましょう！',
  'add_topic': '+ トピックを追加',
  'topic_limit': 'トピック数の上限に達しました',
  'answer_first': '先に回答してください',
  'correct_answer': '正解',
  'type_answer': '答えを入力...',
  'submit_answer': '提出',
  'model_answer': '模範解答',
  'select_answers': '該当するものをすべて選んでください',
  'hold_drag_reorder': '長押しでドラッグして並べ替え',
  'confirm_selection': '確認',
  'finish_quiz_title': 'クイズを終了しますか？',
  'finish_quiz_message':
      '本当に終了しますか？進捗は保存され、結果が表示されます。',
  // From File feature
  'from_file': 'ファイルから',
  'from_file_title': 'ファイルからインポート',
  'from_file_desc':
      '試験、シラバス、教材をアップロードしてトピックを自動抽出',
  'from_file_formats': '対応形式：PDF、PNG、JPG、WEBP',
  'from_file_select': 'ファイルを選択',
  'from_file_analyzing': 'ドキュメントを分析中...',
  'from_file_extracting': 'AIでトピックを抽出中',
  'from_file_extracting_text': 'テキストを抽出中...',
  'from_file_processing_chunk': 'セクション {current}/{total} を分析中...',
  'from_file_merging_results': '結果を統合中...',
  'from_file_success': 'トピック抽出完了',
  'from_file_topics': '見つかったトピック',
  'from_file_create_exam': '試験を作成して学習',
  'from_file_error': 'ファイルの分析に失敗しました',
  'retry': 'もう一度試す',
  // Camera feature
  'take_photo': '写真を撮る',
  'from_gallery': 'ギャラリーから選択',

  // ============================================================
  // EXAMS - Exam tracking and preparation
  // ============================================================
  'create_exam': '試験を作成',
  'add_exam': '試験を追加',
  'exam_singular': '試験',
  'exam_plural': '試験',
  'edit_exam': '試験を編集',
  'exam_name': '試験名',
  'exam_name_hint': '例：物理学中間試験',
  'no_date': '日付未設定',
  'subtopics': 'サブトピック',
  'subtopics_hint': '例：量子力学',
  'max_subtopics': 'サブトピックは最大5つまで',
  'preparedness': '準備度',
  'no_exams': '試験がありません',
  'no_exams_desc': '最初の試験を作成して準備状況を追跡しましょう',
  'days_until': '日後',
  'today': '今日！',
  'tomorrow': '明日',
  'delete_exam': '試験を削除',
  'delete_exam_confirm': 'この試験を削除してもよろしいですか？',
  // Exam Detail Page
  'questions': '問題',
  // Preparedness tiers
  // Exam form
  'create_exam_desc': '試験を追加して準備状況を追跡',
  'edit_exam_desc': '試験の詳細を更新',
  'error_exam_name_required': '試験名を入力してください',
  'error_subtopic_required': 'サブトピックを1つ以上追加してください',
  'error_save_exam': '試験の保存に失敗しました。もう一度お試しください。',
  'error_delete_exam': '試験の削除に失敗しました。もう一度お試しください。',

  // ============================================================
  // STATS - Statistics and analytics
  // ============================================================
  'accuracy': '正答率',
  'correct_short': '正解',
  'wrong_short': '不正解',
  'total_short': '合計',
  'analyzing': '分析中...',
  'generating': '生成中...',
  // XP and Level
  'xp': 'XP',
  'xp_to_level': 'レベルアップまで',
  'sessions': 'セッション',
  // Daily Challenges
  'daily_challenges': 'デイリーチャレンジ',
  'no_challenges_today': '今日のチャレンジはありません',
  // Challenge titles
  'challenge_warm_up': 'ウォームアップ',
  'challenge_quick_win': 'クイックウィン',
  'challenge_get_going': 'スタート',
  'challenge_keep_rolling': '続けよう',
  'challenge_sharp_mind': 'シャープマインド',
  'challenge_double_up': 'ダブルアップ',
  'challenge_power_hour': 'パワーアワー',
  'challenge_ace_it': 'エースイット',
  'challenge_flawless': 'パーフェクト',
  // Challenge descriptions
  'challenge_answer_n': '{n}問に回答する',
  'challenge_get_n_right': '{n}問正解する',
  'challenge_start_session': 'セッションを開始する',
  'challenge_complete_n_sessions': '{n}セッション完了する',
  'challenge_perfect_session': 'セッションで100%を達成する',
  // Daily Goal
  'theme_title': 'テーマを選択',
  'theme_subtitle': 'お好みのテーマを選んでください',
  'theme_dark': 'ダーク',
  'theme_dark_desc': '夜間学習に最適な目に優しいテーマ',
  'theme_light': 'ライト',
  'theme_light_desc': '日中の集中に最適な明るいテーマ',
  'theme_auto': '自動',
  'theme_auto_desc': 'デバイスのテーマ設定に合わせます',
  'theme_mode': 'テーマ',
  'goal_title': '毎日の目標を設定',
  'goal_casual': 'カジュアル',
  'goal_casual_desc': '気軽な復習',
  'goal_regular': 'レギュラー',
  'goal_regular_desc': '着実な練習',
  'goal_serious': 'シリアス',
  'goal_serious_desc': '本格的な学習',
  'goal_intense': 'インテンス',
  'goal_intense_desc': '最大限の成果',
  'goal_questions_per_day': '{n}問/日',
  'daily_goal': 'デイリー目標',
  'questions_short': '問',
  'goal_reached': '目標達成！',
  'goal_progress_title': '今日の進捗',
  // Trend card
  // SRS Health card
  // Stats card

  // ============================================================
  // ACHIEVEMENTS - Trophies and achievements
  // ============================================================
  'achievements': '実績',
  // Profile section
  'streak': '連続記録',
  'day_streak': '日',
  'days_streak': '日',
  'unlocked': '解除済み',
  'earned': '獲得',
  'locked': 'ロック中',
  'progress_complete': '完了',
  'achievement_unlocked': '実績を解除！',
  'completed': '完了',
  'progress': '進捗',
  'category_mastery': 'マスタリー',
  'category_dedication': '献身',
  'category_consistency': '継続',
  'category_perfection': '完璧',
  'category_explorer': '探究者',
  // Mastery achievements
  'ach_first_spark': '最初の閃き',
  'ach_correct_5_desc': '5問正解する',
  'ach_rising_star': 'ライジングスター',
  'ach_correct_25_desc': '25問正解する',
  'ach_centurion': 'センチュリオン',
  'ach_correct_100_desc': '100問正解する',
  'ach_sage': '賢者',
  'ach_correct_500_desc': '500問正解する',
  'ach_enlightened': '悟りの境地',
  'ach_correct_2000_desc': '2000問正解する',
  // Dedication achievements
  'ach_first_step': '最初の一歩',
  'ach_sessions_1_desc': '最初のセッションを完了する',
  'ach_committed': 'コミット',
  'ach_sessions_10_desc': '10セッション完了する',
  'ach_devoted': '熱心',
  'ach_sessions_50_desc': '50セッション完了する',
  'ach_scholar': '学者',
  'ach_sessions_200_desc': '200セッション完了する',
  'ach_grandmaster': 'グランドマスター',
  'ach_sessions_1000_desc': '1000セッション完了する',
  // Consistency achievements
  'ach_double_down': 'ダブルダウン',
  'ach_streak_2_desc': '2日連続を達成する',
  'ach_week_warrior': 'ウィークウォリアー',
  'ach_streak_7_desc': '7日連続を達成する',
  'ach_monthly_master': 'マンスリーマスター',
  'ach_streak_30_desc': '30日連続を達成する',
  'ach_unstoppable': 'アンストッパブル',
  'ach_streak_100_desc': '100日連続を達成する',
  'ach_eternal_flame': 'エターナルフレイム',
  'ach_streak_365_desc': '365日連続を達成する',
  // Perfection achievements
  'ach_flawless': 'フローレス',
  'ach_perfect_1_desc': '1回のパーフェクトセッションを達成',
  'ach_precision': 'プレシジョン',
  'ach_perfect_5_desc': '5回のパーフェクトセッションを達成',
  'ach_perfectionist': 'パーフェクショニスト',
  'ach_perfect_25_desc': '25回のパーフェクトセッションを達成',
  'ach_immaculate': 'イマキュレート',
  'ach_perfect_100_desc': '100回のパーフェクトセッションを達成',
  'ach_transcendent': 'トランセンデント',
  'ach_perfect_500_desc': '500回のパーフェクトセッションを達成',
  // Explorer achievements
  'ach_curious': '好奇心',
  'ach_questions_10_desc': '10問に回答する',
  'ach_inquisitive': '探究心',
  'ach_questions_50_desc': '50問に回答する',
  'ach_adventurer': '冒険者',
  'ach_questions_250_desc': '250問に回答する',
  'ach_voyager': 'ボイジャー',
  'ach_questions_1000_desc': '1000問に回答する',
  'ach_infinite_mind': 'インフィニットマインド',
  'ach_questions_5000_desc': '5000問に回答する',

  // ============================================================
  // PREMIUM - Subscription and paywall
  // ============================================================
  'continue': '続ける',
  'purchase_failed': '購入に失敗しました。もう一度お試しください。',
  'restore_failed': '復元する購入がありません。',
  // New premium dialog
  // Document upload (Premium feature)
  // Premium carousel slides
  // Premium active state
  // Congratulations screen

  // ============================================================
  // STREAK CELEBRATION - Full-screen streak overlay
  // ============================================================
  'streak_celebrate_building': '習慣が身についてきました！',
  'streak_celebrate_rolling': '絶好調です！',
  'streak_celebrate_week': 'もうすぐ1週間！',
  'streak_celebrate_dedicated': '素晴らしい継続力！',
  'streak_celebrate_month': '止まらない！続けましょう！',
  'streak_celebrate_legend': '伝説的なコミットメント！',
  'streak_celebrate_year': '1年間達成！あなたはマスターです！',
  'streak_celebrate_continue': '続ける',

  // ============================================================
  // REFERRAL - Referral system
  // ============================================================

  // ============================================================
  // RATE APP - In-app review prompt
  // ============================================================

  // ============================================================
  // SETTINGS - App settings and preferences
  // ============================================================
  'settings': '設定',
  'app_section': 'アプリ',
  'sound': 'サウンド',
  'haptics': '触覚フィードバック',
  'text_scale': 'テキストサイズ',
  'language': '言語',
  // Notifications
  'reminders': 'リマインダー',
  'notification_time': 'リマインダー時間',
  'notifications_off_system': 'システム設定で通知が無効になっています',
  'clear_cache': 'キャッシュを消去',
  'cache_cleared': 'キャッシュを消去しました',
  'clear': '消去',
  'cached_questions_count': '{n} 件',
  'clear_cache_confirm': 'キャッシュされたすべての問題と解答が削除されます。続けますか？',
  // Subscription management

  // ============================================================
  // SRS - Spaced Repetition System
  // ============================================================
  'no_reviews_due': '復習予定はありません。学習を続けてデッキを構築しましょう。',
  'start_review': '復習を開始',
  'review_complete': '復習完了！',
  'reviewed': '復習済み',
  'done': '完了',
  'exit_review': '復習を終了しますか？',
  'exit_review_message': '進捗は保存されました。',
  'remaining': '残り',
  'exit': '終了',
  // Quick quiz from review cards
  'cards_to_review': '枚の復習カード',
  'due_now': '期限',

  // ============================================================
  // ONBOARDING
  // ============================================================
  'onboarding_choose_language': '言語を選択',
  'onboarding_profile_title': 'あなたについて教えてください',
  'onboarding_profile_subtitle':
      '名前は実績や共有結果に表示されます',
  'onboarding_first_name': '名',
  'onboarding_last_name': '姓',
  'onboarding_add_avatar': 'アバターを追加',
  'onboarding_tap_to_change': 'タップして変更',
  'onboarding_continue': '続ける',
  // Premium onboarding page
  // Premium feature highlights
  // Subscription required screen
  'onboarding_enter_first_name': '続けるには名前を入力してください',
  'onboarding_hello': 'こんにちは',
  'onboarding_welcome_tagline': '学習を始めましょう',
  // Hook Mini App
  'hook_title': '何を勉強していますか？',
  'hook_subtitle': 'トピックを入力してクイズに挑戦しよう',
  'hook_generate': 'クイズを作成',
  'hook_loading': 'クイズを作成中...',
  'hook_loading_tip': 'AIがあなた専用の問題を生成しています',
  'hook_results_title': 'クイズ完了！',
  'hook_score_perfect': '完璧！天才ですね！',
  'hook_score_great': '素晴らしい！ほぼ完璧！',
  'hook_score_good': 'いいスタート！この調子で！',
  'hook_score_ok': 'いい挑戦！練習あるのみ',
  'hook_score_low': 'すべての達人もかつては初心者でした',
  'hook_continue': '続ける',
  'hook_skip': 'スキップ',
  'hook_error_network': 'インターネット接続がありません。もう一度お試しください。',
  'hook_error_generation': '問題を生成できませんでした。別のトピックをお試しください。',
  'hook_studies_prefix': '{name}が勉強中',

  // ============================================================
  // ROADMAPS - Study roadmaps feature
  // ============================================================
  'roadmaps': 'ロードマップ',
  'search_roadmaps': 'ロードマップを検索...',
  'no_results': '結果が見つかりません',
  'sections': 'セクション',
  'topics': 'トピック',
  'study': '学習',
  'preparedness_explanation':
      '準備度スコアは練習と正答率に基づいています。正解数が多いほど準備度が上がります。',
  'got_it': 'わかりました',
  'started': '開始済み',
  'explore': '探索',
  'no_started_roadmaps': 'まだロードマップを開始していません。探索して学習を始めましょう！',
  'use_topics': 'トピックを使用',

  // ============================================================
  // ROADMAP CONTENT - Names, descriptions, and categories
  // ============================================================
  // Categories
  'category_social_sciences': '社会科学',
  'category_science': '理科',
  'category_mathematics': '数学',
  'category_technology': 'テクノロジー',
  'category_humanities': '人文科学',
  'category_business': 'ビジネス',
  'category_languages': '語学',
  'category_exams': '試験対策',

  // Roadmap: Psychology 101
  // Roadmap: Introduction to Biology
  // Roadmap: Calculus I
  // Roadmap: Microeconomics
  // Roadmap: Intro to Computer Science

  // ============================================================
  // AUTH & SYNC
  // ============================================================
  'auth_error_generic': '問題が発生しました。もう一度お試しください。',

  // Social
  'notifications': '通知',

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
  'error_share_failed': '共有に失敗しました',

  // ============================================================
  // SHAREABLE CARD LABELS - Share card images
  // ============================================================

  // ============================================================
  // NOTIFICATIONS - Push notification titles and bodies
  // ============================================================
  'notif_exam_7_days_title': '試験まであと7日',
  'notif_exam_7_days_body': '{name}がもうすぐです！復習を始めましょう。',
  'notif_exam_3_days_title': '試験まであと3日',
  'notif_exam_3_days_body': '{name}が迫っています！弱点分野に集中しましょう。',
  'notif_exam_tomorrow_title': '明日が試験です！',
  'notif_exam_tomorrow_body': '{name}は明日です。最終復習の時間です！',
  'notif_streak_title': '連続記録を守りましょう！',
  'notif_streak_body': '今日はまだ学習していません。連続記録を途切れさせないで！',
  'notif_streak_title_2': '連続記録が待っています！',
  'notif_streak_body_2': '数分でOK。学習のペースを保ちましょう！',
  'notif_streak_title_3': 'ここで止まらないで！',
  'notif_streak_body_3': 'とても順調です。アプリを開いて連続記録を続けましょう！',
  'notif_streak_title_4': 'たった5分でOK',
  'notif_streak_body_4': '今日のちょっとした学習で連続記録を守りましょう。',
  'notif_streak_title_5': 'まだ学習する時間があります！',
  'notif_streak_body_5': '連続記録がピンチです。日が終わる前に学習しましょう！',
  'notif_challenge_title': '新しいデイリーチャレンジ！',
  'notif_challenge_body': '新しいチャレンジが待っています。全部クリアできますか？',
  'notif_challenge_title_2': '今日のチャレンジ準備完了！',
  'notif_challenge_body_2': '新しい問題が待っています。挑戦してみましょう！',
  'notif_challenge_title_3': '自分を試す準備はできた？',
  'notif_challenge_body_3': 'デイリーチャレンジが更新されました。さあ始めましょう！',
  'notif_challenge_title_4': '今日は自分に挑戦！',
  'notif_challenge_body_4': 'どれだけ学んだか確認しよう。新しいチャレンジ公開中！',
  'notif_challenge_title_5': 'レベルアップの時間！',
  'notif_challenge_body_5': '今日のチャレンジが届きました。XPを獲得してスキルを磨こう！',
  'notif_review_title': '復習カードの準備ができました！',
  'notif_review_body': '期限のカードがあります。素早い復習で知識をキープ！',
  'notif_review_title_2': '復習の時間です！',
  'notif_review_body_2': '記憶を強化しましょう — 復習カードが待っています。',
  'notif_review_title_3': '復習を忘れずに！',
  'notif_review_body_3': '間隔反復は時間通りに復習すると最も効果的です。',

  // ============================================================
  // ERROR MESSAGES - User-facing API and service errors
  // ============================================================
  'error_quota_exceeded': 'APIクォータを超過しました。しばらくしてからお試しください。',
  'error_network': 'ネットワークエラー。接続を確認してください。',
  'error_timeout': 'リクエストがタイムアウトしました。もう一度お試しください。',
  'error_service_unavailable': 'サービスが一時的に利用できません。もう一度お試しください。',
  'error_ai_no_content': 'AIがコンテンツを生成できませんでした。別のトピックをお試しください。',
  'error_content_blocked': 'このコンテンツはアプリでは利用できません。教育的なトピックを選んでください。',
  'error_safety_filter': 'セーフティフィルターにより制限されたトピックです。別のトピックをお試しください。',
  'error_recitation': '既存のソースに類似しすぎています。リクエストを言い換えてください。',
  'error_empty_response': 'AIの応答が空でした。もう一度お試しください。',
  'error_invalid_format': 'AIが空または無効な形式を返しました。',
  'error_invalid_structure': 'AIが無効な形式を返しました（構造の不一致）。',
  'error_no_internet': 'インターネット接続がありません。ネットワークを確認してもう一度お試しください。',
  'error_exam_no_subtopics': '試験にサブトピックがありません',

  // ============================================================
  // MISSING TRANSLATIONS - Previously hardcoded strings
  // ============================================================
  // Solution view
  'solution_ai_subtitle': 'AIによる解説',
  'solution_generating': '解説を生成中...',
  // Error fallbacks
  'error_unknown': '不明なエラー',
  // Rate limiter
  'error_rate_limit_wait': '次のリクエストまでしばらくお待ちください。',
  'error_rate_limit_minute': 'レート制限に達しました。1分後にもう一度お試しください。',
  'error_rate_limit_hour': '時間制限に達しました。後でもう一度お試しください。',
  'error_rate_limit_day': '1日の制限に達しました。明日もう一度お試しください。',
  'error_session_limit': 'セッション制限に達しました。新しいセッションを開始するまでお待ちください。',
  'error_max_questions': 'このセッションの最大問題数に達しました。新しいセッションを開始してください。',
  // Daily question limit
  'daily_limit_reached': '1日の問題上限に達しました。明日また来るか、アップグレードしてください！',
  // Auth errors
  'error_auth_failed': '認証に失敗しました',
  // Exam file
  'error_pdf_encrypted': 'このPDFはパスワードで保護されており、処理できません。',
  'error_file_too_large': 'ファイルが大きすぎます。最大サイズは10MBです。',
  'error_too_many_pages': 'PDFのページ数が多すぎます。最大25ページまでです。',
  // Attachments
  'attachments': '添付ファイル',
  'add_attachment': 'ファイルを追加',
  'max_attachments': '試験ごとに最大{count}ファイル',
  'camera': 'カメラ',
  'gallery': 'ギャラリー',
  'file': 'ファイル',
  'analyzing_attachments': '添付ファイルの内容を分析中...',
  'extraction_retry_success': '添付ファイルの再分析が完了しました',
  'extraction_retry_failed': '添付ファイルの再分析に失敗しました',
  // AI topic generation
  'ai_generate_topics': 'AIトピック',
  'error_generate_topics': 'トピックを生成できませんでした',
  'error_name_required_for_ai': 'まず試験名を入力してください',
  // Profile hints
  'hint_first_name': '名',
  'hint_last_name': '姓',
  // XP Level titles
  'xp_level_newcomer': 'ニューカマー',
  'xp_level_student': 'スチューデント',
  'xp_level_learner': 'ラーナー',
  'xp_level_apprentice': 'アプレンティス',
  'xp_level_scholar': 'スカラー',
  'xp_level_achiever': 'アチーバー',
  'xp_level_expert': 'エキスパート',
  'xp_level_master': 'マスター',
  'xp_level_grandmaster': 'グランドマスター',
  'xp_level_legend': 'レジェンド',
  'xp_level_mythic': 'ミシック',
  'xp_level_transcendent': 'トランセンデント',
  'xp_level_enlightened': 'エンライテンド',
  'xp_level_sage': 'セージ',
  'xp_level_oracle': 'オラクル',
  'xp_level_visionary': 'ヴィジョナリー',
  'xp_level_luminary': 'ルミナリー',
  'xp_level_paragon': 'パラゴン',
  'xp_level_titan': 'タイタン',
  'xp_level_apex': 'エイペックス',
  'xp_level_apex_n': 'エイペックス {n}',

  // Onboarding agreement (COPPA / Apple Nov 2025)
  'agreement_accept': '同意して続ける',
};

/// Localized subject examples for Japanese
const localizedSubjectsJa = [
  '量子力学',
  '世界史',
  '有機化学',
  'ミクロ経済学',
  '微積分',
  '心理学',
  '美術史',
  'コンピュータサイエンス',
  '分子生物学',
  '哲学',
  '英文学',
  '天文学',
  '社会学',
  '音楽理論',
  '政治学',
  '言語学',
  '機械学習',
  '人体解剖学',
  '憲法',
  '統計学',
  '環境科学',
  'グラフィックデザイン',
  '神経科学',
  '古代ローマ',
  '起業論',
  'スペイン語文法',
];
