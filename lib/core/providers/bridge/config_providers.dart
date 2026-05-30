import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../services/config/onboarding_service.dart';
import '../../services/config/profile_service.dart';
import '../../services/config/settings_service.dart';
import 'platform_providers.dart';

// ═══════════════════════════════════════════════════════════════════
// Config — onboarding, settings, profile
// ═══════════════════════════════════════════════════════════════════

final onboardingServiceProvider =
    Provider<IOnboardingService>((ref) => OnboardingService());

final Provider<IProfileService> profileServiceProvider =
    Provider<IProfileService>((ref) => ProfileService());

final settingsServiceProvider =
    Provider<ISettingsService>((ref) => SettingsService(
          notificationService: ref.read(notificationServiceProvider),
          pushNotificationService: ref.read(pushNotificationServiceProvider),
        ));
