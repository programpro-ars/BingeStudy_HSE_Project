import '../../localization/translations.dart';
import 'logger_service.dart';
import 'notification_service.dart';

/// Internal scheduler for SRS review card reminder notifications.
///
/// Handles scheduling a repeating notification at the user's preferred hour
/// to remind them about due review cards.
/// This is an implementation detail of [NotificationService] — not a service itself.
class NotificationReviewScheduler {
  // Notification channel configuration
  static const String _channelId = 'review_reminders';
  static const String _channelName = 'Review Reminders';
  static const String _channelDesc = 'Reminders when review cards are due';

  // Notification ID
  static const int _reviewId = 5000;

  // Number of copy variants available
  static const int _variantCount = 3;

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

  NotificationReviewScheduler({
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

  /// Schedule daily review reminder at configured hour
  Future<void> scheduleReminder() async {
    if (!_getPreferences().reviewReminders) return;

    await cancelReminder();

    await _scheduleDailyNotification(
      id: _reviewId,
      title: _tVariant('notif_review_title'),
      body: _tVariant('notif_review_body'),
      hour: _getPreferences().reviewReminderHour,
      minute: 0,
      channelId: _channelId,
      channelName: _channelName,
      channelDesc: _channelDesc,
      payload: 'review',
    );

    logger.info(
      'Scheduled review reminder at ${_getPreferences().reviewReminderHour}:00',
      tag: 'NotificationService',
    );
  }

  /// Cancel the review reminder
  Future<void> cancelReminder() async {
    await _cancelNotification(_reviewId);
  }
}
