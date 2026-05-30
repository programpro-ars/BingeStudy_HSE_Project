import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../services/progress/statistics_service.dart';
import '../services/progress/xp_service.dart';
import 'bridge_providers.dart';

part 'progress_provider.freezed.dart';

/// Riverpod-managed progress state.
///
/// Exposes reactive streak, XP, and level data. Pages use
/// `ref.watch(progressProvider)` for reactive rebuilds instead of
/// direct `StatisticsService.instance` / `XPService.instance` access.
final progressProvider = NotifierProvider<ProgressNotifier, ProgressState>(
  ProgressNotifier.new,
);

/// Immutable progress state exposed by [progressProvider].
@freezed
abstract class ProgressState with _$ProgressState {
  const factory ProgressState({
    @Default(0) int currentStreak,
    @Default(0) int longestStreak,
    @Default(0) int totalSessions,
    @Default(0) int totalQuestions,
    @Default(0) int totalCorrect,
    @Default(0.0) double overallAccuracy,
    @Default(0) int totalXP,
    @Default(1) int currentLevel,
    @Default('') String currentLevelTitle,
    @Default(0.0) double progressToNextLevel,
    @Default(0) int xpForNextLevel,
  }) = _ProgressState;
}

class ProgressNotifier extends Notifier<ProgressState> {
  late final IStatisticsService _statsService;
  late final IXPService _xpService;

  @override
  ProgressState build() {
    _statsService = ref.watch(statisticsServiceProvider);
    _xpService = ref.watch(xpServiceProvider);
    return _snapshot();
  }

  ProgressState _snapshot() {
    final stats = _statsService.stats;

    return ProgressState(
      currentStreak: stats.currentStreak,
      longestStreak: stats.longestStreak,
      totalSessions: stats.totalSessions,
      totalQuestions: stats.totalQuestions,
      totalCorrect: stats.totalCorrect,
      overallAccuracy: stats.overallAccuracy,
      totalXP: _xpService.totalXP,
      currentLevel: _xpService.currentLevel,
      currentLevelTitle: _xpService.currentLevelTitle,
      progressToNextLevel: _xpService.progressToNextLevel,
      xpForNextLevel: _xpService.xpForNextLevel,
    );
  }

  /// Refresh state after a study session or sync.
  void refresh() {
    state = _snapshot();
  }
}
