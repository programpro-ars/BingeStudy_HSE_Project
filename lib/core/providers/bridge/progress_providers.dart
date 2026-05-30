import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../services/progress/daily_challenge_service.dart';
import '../../services/progress/statistics_service.dart';
import '../../services/progress/xp_service.dart';
import 'platform_providers.dart';

// ═══════════════════════════════════════════════════════════════════
// Progress — statistics, XP, daily challenges
// ═══════════════════════════════════════════════════════════════════

final xpServiceProvider =
    Provider<IXPService>((ref) => XPService(
          clock: ref.read(secureClockProvider),
        ));

final dailyChallengeServiceProvider =
    Provider<IDailyChallengeService>((ref) => DailyChallengeService(
          clock: ref.read(secureClockProvider),
        ));

final statisticsServiceProvider =
    Provider<IStatisticsService>((ref) => StatisticsService(
          notificationService: ref.read(notificationServiceProvider),
          analyticsService: ref.read(analyticsServiceProvider),
          clock: ref.read(secureClockProvider),
        ));
