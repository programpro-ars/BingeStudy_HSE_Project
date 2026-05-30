import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../services/platform/platform_facade.dart';
import '../../services/platform/push_notification_service.dart';
import '../../services/platform/secure_clock.dart';
import 'config_providers.dart';

// ═══════════════════════════════════════════════════════════════════
// Platform — haptics, sound, analytics, connectivity, notifications
// ═══════════════════════════════════════════════════════════════════

final secureClockProvider =
    Provider<ISecureClock>((ref) => SecureClock());

final hapticServiceProvider =
    Provider<IHapticService>((ref) => HapticService());

final connectivityServiceProvider =
    Provider<IConnectivityService>((ref) => ConnectivityService());

final notificationServiceProvider =
    Provider<INotificationService>((ref) => NotificationService());

final pushNotificationServiceProvider =
    Provider<IPushNotificationService>((ref) => PushNotificationService());

final soundServiceProvider =
    Provider<ISoundService>((ref) => SoundService(
          settingsService: ref.read(settingsServiceProvider),
        ));

final analyticsServiceProvider =
    Provider<IAnalyticsService>((ref) => AnalyticsService());

final platformFacadeProvider =
    Provider<IPlatformFacade>((ref) => PlatformFacade(
          notifications: ref.read(notificationServiceProvider),
          connectivity: ref.read(connectivityServiceProvider),
          sound: ref.read(soundServiceProvider),
          haptics: ref.read(hapticServiceProvider),
          analytics: ref.read(analyticsServiceProvider),
        ));
