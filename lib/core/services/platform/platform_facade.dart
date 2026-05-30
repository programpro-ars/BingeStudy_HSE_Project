import 'dart:async';

import 'analytics_service.dart';
import 'connectivity_service.dart';
import 'haptic_service.dart';
import 'logger_service.dart';
import 'notification_service.dart';
import 'sound_service.dart';

export 'analytics_service.dart';
export 'connectivity_service.dart';
export 'haptic_service.dart';
// Re-export services and data classes for backwards compatibility
export 'notification_service.dart';
export 'sound_service.dart';

/// Abstract interface for platform services.
abstract class IPlatformFacade {
  // Direct Service Access
  INotificationService get notifications;
  IConnectivityService get connectivity;
  ISoundService get sound;
  IHapticService get haptics;
  IAnalyticsService get analytics;

  // Connectivity
  Stream<bool> get connectivityStream;
  Future<bool> hasInternetConnection();
  // Feedback (Sound + Haptics)
  bool get hapticsEnabled;
  bool get soundEnabled;
  void setHapticsEnabled(bool enabled);
  void setSoundEnabled(bool enabled);
  Future<void> feedbackCorrect({int streak = 0});
  Future<void> feedbackAchievement({int tier = 1});
  Future<void> feedbackSessionComplete({bool isPerfect = false});
  // Analytics
  void trackStudySessionCompleted({
    required String topic,
    required String difficulty,
    required int totalQuestions,
    required int correctAnswers,
    required double accuracy,
  });

  // Notifications
  Future<void> scheduleExamReminders(dynamic exam);
  Future<void> cancelExamReminders(String examId);
  Future<void> scheduleStreakReminder();
  Future<void> markStudiedToday();

  // Cleanup
  // Lifecycle
  Future<void> init();
}

/// Facade for platform services.
/// Coordinates notifications, connectivity, sound, haptics, and analytics.
class PlatformFacade implements IPlatformFacade {
  final INotificationService _notifications;
  final IConnectivityService _connectivity;
  final ISoundService _sound;
  final IHapticService _haptics;
  final IAnalyticsService _analytics;

  bool _initialized = false;

  PlatformFacade({
    required INotificationService notifications,
    required IConnectivityService connectivity,
    required ISoundService sound,
    required IHapticService haptics,
    required IAnalyticsService analytics,
  })  : _notifications = notifications,
        _connectivity = connectivity,
        _sound = sound,
        _haptics = haptics,
        _analytics = analytics;

  /// Initialize all platform services.
  @override
  Future<void> init() async {
    if (_initialized) return;

    try {
      // Initialize services in parallel
      await Future.wait([
        _notifications.init(),
        _analytics.init(),
        _sound.init(),
      ]);

      _initialized = true;
      logger.info('PlatformFacade initialized', tag: 'Platform');
    } catch (e, stackTrace) {
      logger.error(
        'Failed to initialize PlatformFacade',
        tag: 'Platform',
        error: e,
        stackTrace: stackTrace,
      );
      _initialized = true; // Allow continued use with degraded functionality
    }
  }

  /// Access to notification service for advanced configuration.
  @override
  INotificationService get notifications => _notifications;

  /// Access to connectivity service for advanced use.
  @override
  IConnectivityService get connectivity => _connectivity;

  /// Access to sound service for advanced use.
  @override
  ISoundService get sound => _sound;

  /// Access to haptic service for advanced use.
  @override
  IHapticService get haptics => _haptics;

  /// Access to analytics service for advanced use.
  @override
  IAnalyticsService get analytics => _analytics;

  /// Stream of connectivity status changes.
  @override
  Stream<bool> get connectivityStream => _connectivity.connectivityStream;

  /// Check if device has internet connection.
  @override
  Future<bool> hasInternetConnection() => _connectivity.hasInternetConnection();

  /// Enable or disable haptic feedback.
  @override
  void setHapticsEnabled(bool enabled) => _haptics.setEnabled(enabled);

  /// Check if haptics are enabled.
  @override
  bool get hapticsEnabled => _haptics.isEnabled;

  /// Enable or disable sound feedback.
  @override
  void setSoundEnabled(bool enabled) => _sound.setEnabled(enabled);

  /// Check if sound is enabled.
  @override
  bool get soundEnabled => _sound.isEnabled;

  /// Play correct answer feedback (sound + haptics).
  @override
  Future<void> feedbackCorrect({int streak = 0}) async {
    await Future.wait([
      _sound.correctAnswerWithStreak(streak),
      _haptics.correctAnswerWithStreak(streak),
    ]);
  }

  /// Play achievement feedback.
  @override
  Future<void> feedbackAchievement({int tier = 1}) async {
    await _sound.achievementUnlocked(tier);
    await _haptics.achievementUnlocked(tier);
  }

  /// Play session complete feedback.
  @override
  Future<void> feedbackSessionComplete({bool isPerfect = false}) async {
    if (isPerfect) {
      await _sound.sessionComplete();
      await _haptics.perfectSession();
    } else {
      await _sound.sessionComplete();
      _haptics.sessionComplete();
    }
  }

  /// Track study session completed.
  @override
  void trackStudySessionCompleted({
    required String topic,
    required String difficulty,
    required int totalQuestions,
    required int correctAnswers,
    required double accuracy,
  }) {
    _analytics.trackStudySessionCompleted(
      topic: topic,
      difficulty: difficulty,
      totalQuestions: totalQuestions,
      correctAnswers: correctAnswers,
      accuracy: accuracy,
    );
  }

  /// Schedule exam reminder notifications.
  @override
  Future<void> scheduleExamReminders(dynamic exam) =>
      _notifications.scheduleExamReminders(exam);

  /// Cancel exam reminder notifications.
  @override
  Future<void> cancelExamReminders(String examId) =>
      _notifications.cancelExamReminders(examId);

  /// Schedule streak reminder.
  @override
  Future<void> scheduleStreakReminder() =>
      _notifications.scheduleStreakReminder();

  /// Mark that user studied today (cancels streak reminder).
  @override
  Future<void> markStudiedToday() => _notifications.markStudiedToday();

  /// Dispose all resources.
  void dispose() {
    _connectivity.dispose();
  }
}

