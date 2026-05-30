import 'package:flutter/foundation.dart' show kReleaseMode;
import 'package:flutter_riverpod/misc.dart' show ProviderListenable;

import '../domain/usecases/generate_study_session_usecase.dart';
import 'config/secure_config.dart';
import 'providers/bridge_providers.dart';
import 'services/platform/logger_service.dart';

typedef ProviderRead = T Function<T>(ProviderListenable<T>);

Future<void> safeInit(String name, Future<void> Function() init) async {
  try {
    await init();
  } catch (e, stackTrace) {
    logger.error(
      'Failed to initialize $name',
      tag: 'Init',
      error: e,
      stackTrace: stackTrace,
    );
  }
}

/// Phase 1: Essential init — only what's needed to show UI.
Future<void> initializeEssential(ProviderRead read) async {
  if (kReleaseMode) {
    logger.setMinLogLevel(LogLevel.warning);
  }

  final configWarnings = SecureConfig.validateConfiguration();
  for (final warning in configWarnings) {
    logger.warning(warning, tag: 'SecureConfig');
  }

  await Future.wait([
    safeInit('OnboardingService', () => read(onboardingServiceProvider).init()),
    safeInit('SettingsService', () => read(settingsServiceProvider).init()),
    safeInit('ProfileService', () => read(profileServiceProvider).init()),
    safeInit('StatisticsService', () => read(statisticsServiceProvider).init()),
    safeInit('XPService', () => read(xpServiceProvider).init()),
    safeInit('DailyChallengeService', () => read(dailyChallengeServiceProvider).init()),
    safeInit('PlatformFacade', () => read(platformFacadeProvider).init()),
  ]);
}

Future<void> initializeNotifications(ProviderRead read) async {
  final settingsLanguage = read(settingsServiceProvider).language;

  final notification = read(notificationServiceProvider);
  await notification.scheduleStreakReminder();
  await notification.scheduleDailyChallengeReminder();

  await safeInit('PushNotificationService', () async {
    final push = read(pushNotificationServiceProvider);
    await push.init();
    await push.subscribeToTopics(settingsLanguage);
  });
}

/// Phase 2: Deferred init — runs in background after UI is visible.
Future<void> initializeDeferred({
  required ProviderRead read,
  required GenerateStudySessionUseCase generateUseCase,
  bool skipNotifications = false,
}) async {
  final settingsLanguage = read(settingsServiceProvider).language;

  await safeInit('SecureClock',
      () => read(secureClockProvider).init(null));

  await Future.wait([
    safeInit('ExamFacade',
        () => read(examFacadeProvider).init(language: settingsLanguage)),
    safeInit('ExamAttachmentService',
        () => read(examAttachmentServiceProvider).init()),
    safeInit('SRSService', () => read(srsServiceProvider).init()),
    safeInit('QuestionHistoryService', () => read(questionHistoryServiceProvider).init()),
    safeInit('GeminiCacheService', () => read(geminiCacheServiceProvider).init()),
  ]);

  await safeInit('ConnectivityService', () async => read(connectivityServiceProvider).startMonitoring());

  if (!skipNotifications) {
    await initializeNotifications(read);
  }
}
