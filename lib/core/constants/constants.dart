class AppConstants {
  AppConstants._();

  static const String geminiModel = 'gemini-3.1-flash-lite';

  /// Fallback when primary is overloaded or slower than [primaryModelTimeout].
  static const String geminiBackupModel = 'gemini-2.5-flash-lite';

  static const int defaultQuestionCount = 3;
  static const int initialQuestionCount = 3;

  /// Schema enforcement can inflate output for complex type mixes
  /// (MA+Order+Match). 6144 provides safe headroom.
  static const int maxQuestionOutputTokens = 6144;

  static const int hookMaxOutputTokens = 2048;

  /// Gemini 3 series requires temp 1.0: lower values degrade instruction
  /// following and increase latency (validated 9/9 @ 1.0 vs 8/9 @ 0.4).
  static const double hookTemperature = 1.0;

  static const Duration hookGenerationTimeout = Duration(seconds: 60);

  static const int maxTopicsPerSession = 10;
  static const int maxExcludedQuestions = 30;

  /// 100 supports 60+ days of history for monthly comparisons.
  static const int maxRecentSessions = 100;

  static const int streakUpThreshold = 4;
  static const int streakDownThreshold = 2;
  static const int accuracyWindowSize = 10;

  static const double masterThreshold = 0.75;
  static const double struggleThreshold = 0.40;
  static const double weakAreaThreshold = 0.5;
  static const int minQuestionsForDifficultyAdjustment = 5;
  static const int responseTimeBaselineMs = 10000;
  static const int maxResponseTimeMs = 300000;

  static const double boredThreshold = 0.92;
  static const double frustratedThreshold = 0.45;

  /// Minimum streak before combo shield halves instead of resetting.
  static const int comboShieldThreshold = 5;
  static const int comebackLength = 3;

  static const int flowWindowSize = 8;
  static const double flowAccuracyMin = 0.70;
  static const double flowAccuracyMax = 0.95;
  static const double boredAccuracyThreshold = 0.95;
  static const double strugglingAccuracyThreshold = 0.50;

  static const double bingeMultiplierStep = 0.1;
  static const double maxBingeMultiplier = 2.0;

  static const int milestoneBonusSmall = 10;
  static const int milestoneBonusMedium = 20;
  static const int milestoneBonusLarge = 50;

  static const Duration hintTypingDelay = Duration(milliseconds: 100);
  static const Duration hintEraseDelay = Duration(milliseconds: 50);
  static const Duration hintPauseDelay = Duration(seconds: 2);
  static const Duration hintBetweenDelay = Duration(milliseconds: 500);
  static const Duration tipRotationInterval = Duration(seconds: 10);
  static const Duration confettiDuration = Duration(seconds: 5);
  static const Duration gradientAnimationDuration = Duration(seconds: 3);
  static const Duration animatedSwitcherDuration = Duration(milliseconds: 400);
  static const Duration xpNotificationDuration = Duration(milliseconds: 2500);

  static const double reviewInterleavingRatio = 0.25;
  static const int reviewWarmupNewQuestions = 2;
  static const int maxConsecutiveReviewQuestions = 2;
  static const int maxConsecutiveNewQuestions = 4;

  static const int prefetchThreshold = 2;

  static const int maxRetries = 2;
  static const Duration retryBaseDelay = Duration(milliseconds: 500);

  static const Duration singleRequestTimeout = Duration(seconds: 60);

  /// Cancels primary and tries backup if exceeded.
  static const Duration primaryModelTimeout = Duration(seconds: 15);
  static const Duration thinkingModelTimeout = Duration(seconds: 15);
  static const Duration totalApiTimeout = Duration(seconds: 90);

  /// Must be > [totalApiTimeout] for graceful error handling.
  static const Duration uiGenerationTimeout = Duration(seconds: 100);

  static const double textScaleMin = 0.8;
  static const double textScaleMax = 1.2;

  static const double defaultSoundVolume = 0.6;

  static const int maxSRSCards = 2000;
  static const double sm2DefaultEaseFactor = 2.5;
  static const double sm2MinimumEaseFactor = 1.3;

  /// Cap at 1 year to prevent interval explosion.
  static const int sm2MaxInterval = 365;

  static const int maxFileUploadSizeBytes = 10 * 1024 * 1024;
  static const int maxFileUploadSizeBytesForVision = 10 * 1024 * 1024;
  static const int maxPdfPages = 25;
  static const Duration extractionTotalTimeout = Duration(seconds: 120);
  static const int maxAttachmentsPerExam = 3;

  static const List<String> studyTipKeys = [
    'tip_be_precise',
    'tip_combine_topics',
    'tip_use_subfields',
    'tip_practice_varied',
    'tip_review_solutions',
    'tip_explain_answers',
    'tip_focus_weak',
  ];

  /// Sorted by anticipated popularity.
  static const List<String> categoryOrder = [
    'Exams',
    'Technology',
    'Science',
    'Business',
    'Mathematics',
    'Languages',
    'Social Sciences',
    'Humanities',
  ];

  /// Popularity rank within each category (lower = more popular).
  static const Map<String, int> roadmapPopularityOrder = {
    'toefl-prep': 0,
    'ielts-prep': 1,
    'sat-prep': 2,
    'gre-prep': 3,
    'mcat-prep': 4,
    'intro-to-computer-science': 0,
    'web-development-fundamentals': 1,
    'data-science-fundamentals': 2,
    'cybersecurity-fundamentals': 3,
    'introduction-to-biology': 0,
    'general-chemistry': 1,
    'introduction-to-physics': 2,
    'environmental-science': 3,
    'digital-marketing': 0,
    'microeconomics': 1,
    'personal-finance': 2,
    'entrepreneurship-fundamentals': 3,
    'introduction-to-statistics': 0,
    'calculus-i': 1,
    'linear-algebra': 2,
    'discrete-mathematics': 3,
    'spanish-for-beginners': 0,
    'french-for-beginners': 1,
    'japanese-for-beginners': 2,
    'german-for-beginners': 3,
    'psychology-101': 0,
    'sociology-101': 1,
    'political-science-101': 2,
    'cultural-anthropology': 3,
    'world-history': 0,
    'philosophy-101': 1,
    'art-history': 2,
    'music-theory': 3,
  };
}
