import 'dart:convert';
import 'dart:io';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:path_provider/path_provider.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import '../../../domain/entities/exam.dart';
import '../../utils/security_utils.dart';
import 'logger_service.dart';
import 'notification_challenge_scheduler.dart';
import 'notification_exam_scheduler.dart';
import 'notification_preferences.dart';
import 'notification_review_scheduler.dart';
import 'notification_streak_scheduler.dart';

export 'notification_preferences.dart';

/// Abstract interface for notification management.
abstract class INotificationService {
  NotificationPreferences get preferences;
  String? consumePendingPayload();
  void Function(String payload)? get onNotificationTapped;
  set onNotificationTapped(void Function(String payload)? callback);
  Future<void> setLanguage(String languageCode);
  Future<bool> requestPermissions();
  Future<bool> hasPermissions();
  Future<void> scheduleExamReminders(Exam exam);
  Future<void> cancelExamReminders(String examId);
  Future<void> rescheduleAllExamReminders(List<Exam> exams);
  Future<void> scheduleStreakReminder();
  Future<void> cancelStreakReminder();
  Future<void> markStudiedToday();
  Future<void> scheduleDailyChallengeReminder();
  Future<void> cancelDailyChallengeReminder();
  Future<void> scheduleReviewReminder();
  Future<void> cancelReviewReminder();
  Future<void> setExamRemindersEnabled(bool enabled);
  Future<void> setStreakRemindersEnabled(bool enabled);
  Future<void> setDailyChallengeRemindersEnabled(bool enabled);
  Future<void> setReviewRemindersEnabled(bool enabled);
  Future<void> setStreakReminderHour(int hour);
  Future<void> setDailyChallengeHour(int hour);
  Future<void> setReviewReminderHour(int hour);
  Future<void> reset();

  // Lifecycle
  Future<void> init();
}

class NotificationService implements INotificationService {
  static const String _fileName = 'binge_study_notifications.json';
  NotificationPreferences? _preferences;
  bool _initialized = false;

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  // Schedulers (created lazily after init)
  late final NotificationExamScheduler _examScheduler;
  late final NotificationStreakScheduler _streakScheduler;
  late final NotificationChallengeScheduler _challengeScheduler;
  late final NotificationReviewScheduler _reviewScheduler;

  /// Callback invoked when a notification is tapped.
  @override
  void Function(String payload)? onNotificationTapped;

  /// Pending payload from a notification tap before a listener was registered.
  String? _pendingPayload;

  NotificationService();

  @override
  NotificationPreferences get preferences {
    if (!_initialized) {
      _preferences = NotificationPreferences();
    }
    return _preferences!;
  }

  /// Consume and return the pending payload, if any.
  @override
  String? consumePendingPayload() {
    final p = _pendingPayload;
    _pendingPayload = null;
    return p;
  }

  /// Update the language used for notification text
  @override
  Future<void> setLanguage(String languageCode) async {
    if (!_initialized) await init();
    _preferences!.language = languageCode;
    await _savePreferences();
    // Reschedule active notifications with new language text
    if (preferences.streakReminders) {
      await scheduleStreakReminder();
    }
    if (preferences.dailyChallengeReminders) {
      await scheduleDailyChallengeReminder();
    }
    if (preferences.reviewReminders) {
      await scheduleReviewReminder();
    }
  }

  @override
  Future<void> init() async {
    if (_initialized) return;

    try {
      // Initialize timezone
      tz.initializeTimeZones();

      // Load preferences
      _preferences = await _loadPreferences();

      // Initialize the plugin
      await _initializePlugin();

      // Create schedulers
      _initSchedulers();

      _initialized = true;
      logger.info('NotificationService initialized',
          tag: 'NotificationService');
    } catch (e, stackTrace) {
      logger.error(
        'Failed to initialize NotificationService',
        tag: 'NotificationService',
        error: e,
        stackTrace: stackTrace,
      );
      // Still mark as initialized to prevent blocking app startup
      _preferences = NotificationPreferences();
      _initSchedulers();
      _initialized = true;
    }
  }

  void _initSchedulers() {
    _examScheduler = NotificationExamScheduler(
      getPreferences: () => preferences,
      scheduleNotification: _scheduleNotification,
      cancelNotification: _cancelNotification,
    );
    _streakScheduler = NotificationStreakScheduler(
      getPreferences: () => preferences,
      scheduleDailyNotification: _scheduleDailyNotification,
      cancelNotification: _cancelNotification,
    );
    _challengeScheduler = NotificationChallengeScheduler(
      getPreferences: () => preferences,
      scheduleDailyNotification: _scheduleDailyNotification,
      cancelNotification: _cancelNotification,
    );
    _reviewScheduler = NotificationReviewScheduler(
      getPreferences: () => preferences,
      scheduleDailyNotification: _scheduleDailyNotification,
      cancelNotification: _cancelNotification,
    );
  }

  Future<void> _initializePlugin() async {
    // Android settings
    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    // iOS settings
    const darwinSettings = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );

    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: darwinSettings,
    );

    await _plugin.initialize(
      settings: initSettings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );
  }

  void _onNotificationTapped(NotificationResponse response) {
    final payload = response.payload;
    logger.info(
      'Notification tapped: $payload',
      tag: 'NotificationService',
    );
    if (payload == null || payload.isEmpty) return;

    if (onNotificationTapped != null) {
      onNotificationTapped!(payload);
    } else {
      _pendingPayload = payload;
    }
  }

  @override
  Future<bool> requestPermissions() async {
    try {
      if (Platform.isIOS) {
        final result = await _plugin
            .resolvePlatformSpecificImplementation<
                IOSFlutterLocalNotificationsPlugin>()
            ?.requestPermissions(
              alert: true,
              badge: true,
              sound: true,
            );
        return result ?? false;
      } else if (Platform.isAndroid) {
        final result = await _plugin
            .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin>()
            ?.requestNotificationsPermission();
        return result ?? false;
      }
      return false;
    } catch (e, stackTrace) {
      logger.error(
        'Failed to request notification permissions',
        tag: 'NotificationService',
        error: e,
        stackTrace: stackTrace,
      );
      return false;
    }
  }

  @override
  Future<bool> hasPermissions() async {
    try {
      if (Platform.isAndroid) {
        final result = await _plugin
            .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin>()
            ?.areNotificationsEnabled();
        return result ?? false;
      }
      // iOS doesn't have a reliable way to check without triggering prompt
      return true;
    } catch (e) {
      return false;
    }
  }

  @override
  Future<void> scheduleExamReminders(Exam exam) async {
    if (!_initialized) await init();
    await _examScheduler.scheduleReminders(exam);
  }

  @override
  Future<void> cancelExamReminders(String examId) async {
    await _examScheduler.cancelReminders(examId);
  }

  @override
  Future<void> rescheduleAllExamReminders(List<Exam> exams) async {
    if (!_initialized) await init();
    await _examScheduler.rescheduleAll(exams);
  }

  @override
  Future<void> scheduleStreakReminder() async {
    if (!_initialized) await init();
    await _streakScheduler.scheduleReminder();
  }

  @override
  Future<void> cancelStreakReminder() async {
    await _streakScheduler.cancelReminder();
  }

  @override
  Future<void> markStudiedToday() async {
    if (!_initialized) await init();
    await _streakScheduler.markStudiedToday();
  }

  @override
  Future<void> scheduleDailyChallengeReminder() async {
    if (!_initialized) await init();
    await _challengeScheduler.scheduleReminder();
  }

  @override
  Future<void> cancelDailyChallengeReminder() async {
    await _challengeScheduler.cancelReminder();
  }

  @override
  Future<void> scheduleReviewReminder() async {
    if (!_initialized) await init();
    await _reviewScheduler.scheduleReminder();
  }

  @override
  Future<void> cancelReviewReminder() async {
    await _reviewScheduler.cancelReminder();
  }

  @override
  Future<void> setExamRemindersEnabled(bool enabled) async {
    if (!_initialized) await init();

    // Request permissions when enabling any notification type
    if (enabled) {
      await requestPermissions();
    }

    _preferences!.examReminders = enabled;
    await _savePreferences();

    if (!enabled) {
      await _examScheduler.cancelAll();
    }

    logger.info('Exam reminders ${enabled ? 'enabled' : 'disabled'}',
        tag: 'NotificationService');
  }

  @override
  Future<void> setStreakRemindersEnabled(bool enabled) async {
    if (!_initialized) await init();

    // Request permissions when enabling any notification type
    if (enabled) {
      await requestPermissions();
    }

    _preferences!.streakReminders = enabled;
    await _savePreferences();

    if (enabled) {
      await scheduleStreakReminder();
    } else {
      await cancelStreakReminder();
    }

    logger.info('Streak reminders ${enabled ? 'enabled' : 'disabled'}',
        tag: 'NotificationService');
  }

  @override
  Future<void> setReviewRemindersEnabled(bool enabled) async {
    if (!_initialized) await init();

    // Request permissions when enabling any notification type
    if (enabled) {
      await requestPermissions();
    }

    _preferences!.reviewReminders = enabled;
    await _savePreferences();

    if (enabled) {
      await scheduleReviewReminder();
    } else {
      await cancelReviewReminder();
    }

    logger.info('Review reminders ${enabled ? 'enabled' : 'disabled'}',
        tag: 'NotificationService');
  }

  @override
  Future<void> setDailyChallengeRemindersEnabled(bool enabled) async {
    if (!_initialized) await init();

    // Request permissions when enabling any notification type
    if (enabled) {
      await requestPermissions();
    }

    _preferences!.dailyChallengeReminders = enabled;
    await _savePreferences();

    if (enabled) {
      await scheduleDailyChallengeReminder();
    } else {
      await cancelDailyChallengeReminder();
    }

    logger.info('Daily challenge reminders ${enabled ? 'enabled' : 'disabled'}',
        tag: 'NotificationService');
  }

  @override
  Future<void> setStreakReminderHour(int hour) async {
    if (!_initialized) await init();
    _preferences!.streakReminderHour = hour;
    await _savePreferences();
    if (preferences.streakReminders) {
      await scheduleStreakReminder();
    }
  }

  @override
  Future<void> setDailyChallengeHour(int hour) async {
    if (!_initialized) await init();
    _preferences!.dailyChallengeHour = hour;
    await _savePreferences();
    if (preferences.dailyChallengeReminders) {
      await scheduleDailyChallengeReminder();
    }
  }

  @override
  Future<void> setReviewReminderHour(int hour) async {
    if (!_initialized) await init();
    _preferences!.reviewReminderHour = hour;
    await _savePreferences();
    if (preferences.reviewReminders) {
      await scheduleReviewReminder();
    }
  }

  Future<void> _scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledDate,
    required String channelId,
    required String channelName,
    required String channelDesc,
    String? payload,
  }) async {
    try {
      final androidDetails = AndroidNotificationDetails(
        channelId,
        channelName,
        channelDescription: channelDesc,
        importance: Importance.high,
        priority: Priority.high,
      );

      const darwinDetails = DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      );

      final details = NotificationDetails(
        android: androidDetails,
        iOS: darwinDetails,
      );

      await _plugin.zonedSchedule(
        id: id,
        title: title,
        body: body,
        scheduledDate: tz.TZDateTime.from(scheduledDate, tz.local),
        notificationDetails: details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        payload: payload,
      );
    } catch (e, stackTrace) {
      logger.error(
        'Failed to schedule notification',
        tag: 'NotificationService',
        error: e,
        stackTrace: stackTrace,
      );
    }
  }

  Future<void> _scheduleDailyNotification({
    required int id,
    required String title,
    required String body,
    required int hour,
    required int minute,
    required String channelId,
    required String channelName,
    required String channelDesc,
    String? payload,
  }) async {
    try {
      final androidDetails = AndroidNotificationDetails(
        channelId,
        channelName,
        channelDescription: channelDesc,
        importance: Importance.high,
        priority: Priority.high,
      );

      const darwinDetails = DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      );

      final details = NotificationDetails(
        android: androidDetails,
        iOS: darwinDetails,
      );

      // Calculate next occurrence of the specified time
      final now = DateTime.now();
      var scheduledDate = DateTime(now.year, now.month, now.day, hour, minute);

      // If the time has passed today, schedule for tomorrow
      if (scheduledDate.isBefore(now)) {
        scheduledDate = scheduledDate.add(const Duration(days: 1));
      }

      await _plugin.zonedSchedule(
        id: id,
        title: title,
        body: body,
        scheduledDate: tz.TZDateTime.from(scheduledDate, tz.local),
        notificationDetails: details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time, // Repeat daily
        payload: payload,
      );
    } catch (e, stackTrace) {
      logger.error(
        'Failed to schedule daily notification',
        tag: 'NotificationService',
        error: e,
        stackTrace: stackTrace,
      );
    }
  }

  Future<void> _cancelNotification(int id) async {
    try {
      await _plugin.cancel(id: id);
    } catch (e) {
      // Ignore cancellation errors
    }
  }

  Future<File> _getPreferencesFile() async {
    final directory = await getApplicationDocumentsDirectory();
    return File('${directory.path}/$_fileName');
  }

  Future<NotificationPreferences> _loadPreferences() async {
    try {
      final file = await _getPreferencesFile();
      if (await file.exists()) {
        final contents = await file.readAsString();
        final json = jsonDecode(contents);
        return NotificationPreferences.fromJson(json);
      }
    } catch (e, stackTrace) {
      logger.warning(
        'Failed to load notification preferences',
        tag: 'NotificationService',
        error: e,
        stackTrace: stackTrace,
      );
    }
    return NotificationPreferences();
  }

  Future<void> _savePreferences() async {
    if (_preferences == null) return;
    try {
      final file = await _getPreferencesFile();
      await SecurityUtils.atomicWriteFile(
          file, jsonEncode(_preferences!.toJson()));
    } catch (e, stackTrace) {
      logger.error(
        'Failed to save notification preferences',
        tag: 'NotificationService',
        error: e,
        stackTrace: stackTrace,
      );
    }
  }

  /// Cancel all notifications and reset preferences (used during account deletion).
  @override
  Future<void> reset() async {
    // Cancel all scheduled notifications
    await _examScheduler.cancelAll();
    await cancelStreakReminder();
    await cancelDailyChallengeReminder();
    await cancelReviewReminder();

    // Reset preferences to defaults
    _preferences = NotificationPreferences();
    await _savePreferences();
  }
}
