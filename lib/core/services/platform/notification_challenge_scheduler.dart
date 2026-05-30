import '../../localization/translations.dart';
import 'logger_service.dart';
import 'notification_service.dart';

/// Internal scheduler for daily challenge reminder notifications.
///
/// Handles scheduling a repeating notification at the user's preferred morning hour
/// to remind them about the daily challenge.
/// This is an implementation detail of [NotificationService] — not a service itself.
class NotificationChallengeScheduler {
  // Notification channel configuration
  static const String _channelId = 'daily_challenges';
  static const String _channelName = 'Daily Challenges';
  static const String _channelDesc = 'New daily challenge notifications';

  // Notification ID
  static const int _challengeId = 3000;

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

  NotificationChallengeScheduler({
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

  /// Schedule daily challenge notification at configured morning hour
  Future<void> scheduleReminder() async {
    if (!_getPreferences().dailyChallengeReminders) return;

    await cancelReminder();

    await _scheduleDailyNotification(
      id: _challengeId,
      title: _tVariant('notif_challenge_title'),
      body: _tVariant('notif_challenge_body'),
      hour: _getPreferences().dailyChallengeHour,
      minute: 0,
      channelId: _channelId,
      channelName: _channelName,
      channelDesc: _channelDesc,
      payload: 'challenge',
    );

    logger.info(
      'Scheduled daily challenge reminder at ${_getPreferences().dailyChallengeHour}:00',
      tag: 'NotificationService',
    );
  }

  /// Cancel the daily challenge reminder
  Future<void> cancelReminder() async {
    await _cancelNotification(_challengeId);
  }
}
