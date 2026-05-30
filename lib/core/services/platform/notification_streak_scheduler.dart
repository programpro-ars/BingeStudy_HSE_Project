import '../../localization/translations.dart';
import 'logger_service.dart';
import 'notification_service.dart';

/// Internal scheduler for daily streak reminder notifications.
///
/// Handles scheduling a repeating notification at the user's preferred evening hour
/// to remind them to study and maintain their streak.
/// This is an implementation detail of [NotificationService] — not a service itself.
class NotificationStreakScheduler {
  // Notification channel configuration
  static const String _channelId = 'streak_reminders';
  static const String _channelName = 'Streak Reminders';
  static const String _channelDesc = 'Daily study streak reminders';

  // Notification ID
  static const int _streakId = 2000;

  // Number of copy variants available
  static const int _variantCount = 5;

  final NotificationPreferences Function() _getPreferences;
  final Future<void> Function({
    required int id,
    required String title,
    required String body,
    required int hour,
    required int minute,
    required String channelId,
    required String channelName,
    required String channelDesc,
    String? payload,
  }) _scheduleDailyNotification;
  final Future<void> Function(int id) _cancelNotification;

  NotificationStreakScheduler({
    required NotificationPreferences Function() getPreferences,
    required Future<void> Function({
      required int id,
      required String title,
      required String body,
      required int hour,
      required int minute,
      required String channelId,
      required String channelName,
      required String channelDesc,
      String? payload,
    }) scheduleDailyNotification,
    required Future<void> Function(int id) cancelNotification,
  })  : _getPreferences = getPreferences,
        _scheduleDailyNotification = scheduleDailyNotification,
        _cancelNotification = cancelNotification;

  /// Helper to get translated notification text with variant rotation
  String _tVariant(String baseKey) {
    final variant = DateTime.now().day % _variantCount;
    final key = variant == 0 ? baseKey : '${baseKey}_${variant + 1}';
    return Translations.get(key, _getPreferences().language);
  }

  /// Schedule daily streak reminder at configured evening hour
  Future<void> scheduleReminder() async {
    if (!_getPreferences().streakReminders) return;

    await cancelReminder();

    await _scheduleDailyNotification(
      id: _streakId,
      title: _tVariant('notif_streak_title'),
      body: _tVariant('notif_streak_body'),
      hour: _getPreferences().streakReminderHour,
      minute: 0,
      channelId: _channelId,
      channelName: _channelName,
      channelDesc: _channelDesc,
      payload: 'streak',
    );

    logger.info(
      'Scheduled streak reminder at ${_getPreferences().streakReminderHour}:00',
      tag: 'NotificationService',
    );
  }

  /// Cancel the streak reminder
  Future<void> cancelReminder() async {
    await _cancelNotification(_streakId);
  }

  /// Cancel today's streak reminder and reschedule for tomorrow.
  /// Called when user completes a study session.
  Future<void> markStudiedToday() async {
    // Cancel the pending streak notification
    await _cancelNotification(_streakId);

    // Re-schedule for tomorrow
    if (_getPreferences().streakReminders) {
      await scheduleReminder();
    }

    logger.info('Marked studied today, rescheduled streak reminder',
        tag: 'NotificationService');
  }
}
