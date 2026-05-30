import '../../../domain/entities/exam.dart';
import '../../localization/translations.dart';
import 'logger_service.dart';
import 'notification_service.dart';

/// Internal scheduler for exam reminder notifications.
///
/// Handles scheduling/cancelling reminders at 7, 3, and 1 day before an exam.
/// This is an implementation detail of [NotificationService] — not a service itself.
class NotificationExamScheduler {
  // Notification channel configuration
  static const String _channelId = 'exam_reminders';
  static const String _channelName = 'Exam Reminders';
  static const String _channelDesc = 'Reminders before your exams';

  // Notification ID range
  static const int _baseId = 1000;

  final NotificationPreferences Function() _getPreferences;
  final Future<void> Function({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledDate,
    required String channelId,
    required String channelName,
    required String channelDesc,
    String? payload,
  }) _scheduleNotification;
  final Future<void> Function(int id) _cancelNotification;

  // Track scheduled exam notification IDs for targeted cancellation
  final Set<int> scheduledNotificationIds = {};

  NotificationExamScheduler({
    required NotificationPreferences Function() getPreferences,
    required Future<void> Function({
      required int id,
      required String title,
      required String body,
      required DateTime scheduledDate,
      required String channelId,
      required String channelName,
      required String channelDesc,
      String? payload,
    }) scheduleNotification,
    required Future<void> Function(int id) cancelNotification,
  })  : _getPreferences = getPreferences,
        _scheduleNotification = scheduleNotification,
        _cancelNotification = cancelNotification;

  /// Helper to get translated notification text
  String _t(String key) => Translations.get(key, _getPreferences().language);

  /// Schedule reminders for an exam at 7 days, 3 days, and 1 day before
  Future<void> scheduleReminders(Exam exam) async {
    if (!_getPreferences().examReminders) return;
    if (exam.examDate == null) return;

    // Cancel existing reminders first
    await cancelReminders(exam.id);

    final now = DateTime.now();
    final examDate = exam.examDate!;

    // Schedule 7-day reminder
    final sevenDays = examDate.subtract(const Duration(days: 7));
    if (sevenDays.isAfter(now)) {
      final id = _getNotificationId(exam.id, 7);
      scheduledNotificationIds.add(id);
      await _scheduleNotification(
        id: id,
        title: _t('notif_exam_7_days_title'),
        body: _t('notif_exam_7_days_body').replaceAll('{name}', exam.name),
        scheduledDate: _setTimeToMorning(sevenDays),
        channelId: _channelId,
        channelName: _channelName,
        channelDesc: _channelDesc,
        payload: 'exam:${exam.id}',
      );
    }

    // Schedule 3-day reminder
    final threeDays = examDate.subtract(const Duration(days: 3));
    if (threeDays.isAfter(now)) {
      final id = _getNotificationId(exam.id, 3);
      scheduledNotificationIds.add(id);
      await _scheduleNotification(
        id: id,
        title: _t('notif_exam_3_days_title'),
        body: _t('notif_exam_3_days_body').replaceAll('{name}', exam.name),
        scheduledDate: _setTimeToMorning(threeDays),
        channelId: _channelId,
        channelName: _channelName,
        channelDesc: _channelDesc,
        payload: 'exam:${exam.id}',
      );
    }

    // Schedule 1-day reminder
    final oneDay = examDate.subtract(const Duration(days: 1));
    if (oneDay.isAfter(now)) {
      final id = _getNotificationId(exam.id, 1);
      scheduledNotificationIds.add(id);
      await _scheduleNotification(
        id: id,
        title: _t('notif_exam_tomorrow_title'),
        body: _t('notif_exam_tomorrow_body').replaceAll('{name}', exam.name),
        scheduledDate: _setTimeToMorning(oneDay),
        channelId: _channelId,
        channelName: _channelName,
        channelDesc: _channelDesc,
        payload: 'exam:${exam.id}',
      );
    }

    logger.info(
      'Scheduled exam reminders for ${exam.name}',
      tag: 'NotificationService',
    );
  }

  /// Cancel all reminders for an exam
  Future<void> cancelReminders(String examId) async {
    for (final days in [7, 3, 1]) {
      final id = _getNotificationId(examId, days);
      scheduledNotificationIds.remove(id);
      await _cancelNotification(id);
    }
  }

  /// Reschedule reminders for all exams (call when re-enabling exam reminders)
  Future<void> rescheduleAll(List<Exam> exams) async {
    if (!_getPreferences().examReminders) return;

    for (final exam in exams) {
      if (!exam.isPast) {
        await scheduleReminders(exam);
      }
    }
  }

  /// Cancel all tracked exam notifications
  Future<void> cancelAll() async {
    for (final id in scheduledNotificationIds.toList()) {
      await _cancelNotification(id);
    }
    scheduledNotificationIds.clear();
  }

  int _getNotificationId(String examId, int daysBefore) {
    // Generate unique ID based on exam ID hash and days before
    // Use bitwise AND with 0x7FFFFFFF to ensure positive value (avoids overflow with Int.minValue)
    // Use larger range (100000) to reduce collision probability with many exams
    final safeHash = examId.hashCode & 0x7FFFFFFF;
    return _baseId + (safeHash % 100000) + (daysBefore * 100000);
  }

  DateTime _setTimeToMorning(DateTime date) {
    return DateTime(date.year, date.month, date.day, 9, 0);
  }
}
