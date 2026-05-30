import 'package:flutter/services.dart';

/// Abstract interface for haptic feedback.
abstract class IHapticService {
  bool get isEnabled;
  void setEnabled(bool enabled);
  void optionSelect();
  void correctAnswer();
  void wrongAnswer();
  Future<void> correctAnswerWithStreak(int currentStreak);
  Future<void> perfectSession();
  Future<void> levelUp();
  Future<void> achievementUnlocked(int tier);
  Future<void> streakMilestone(int milestone);
  void sessionComplete();
  void navTap();
  void toggle();
  void cardTap();
  void buttonTap();
  void swipe();
  void error();
  void success();
}

/// Centralized haptic feedback service with addictive patterns.
///
/// Psychology-driven haptics: anticipation on selection, immediate reward
/// on correct, escalating intensity for streaks, memorable celebrations.
class HapticService implements IHapticService {
  HapticService();

  bool _enabled = true;

  @override
  void setEnabled(bool enabled) => _enabled = enabled;
  @override
  bool get isEnabled => _enabled;

  // === QUIZ INTERACTIONS ===

  /// Option selection - light anticipation tap before knowing result
  @override
  void optionSelect() {
    if (!_enabled) return;
    HapticFeedback.selectionClick();
  }

  /// Standard correct answer - satisfying confirmation
  @override
  void correctAnswer() {
    if (!_enabled) return;
    HapticFeedback.mediumImpact();
  }

  /// Wrong answer - distinct thud feeling
  @override
  void wrongAnswer() {
    if (!_enabled) return;
    HapticFeedback.heavyImpact();
  }

  /// Streak-aware correct answer with escalating intensity.
  /// Creates variable reward schedule - key to addictive feedback loops.
  @override
  Future<void> correctAnswerWithStreak(int currentStreak) async {
    if (!_enabled) return;

    if (currentStreak >= 10) {
      // Triple pulse for 10+ streak - "on fire!"
      HapticFeedback.mediumImpact();
      await Future.delayed(const Duration(milliseconds: 80));
      HapticFeedback.mediumImpact();
      await Future.delayed(const Duration(milliseconds: 80));
      HapticFeedback.lightImpact();
    } else if (currentStreak >= 5) {
      // Double pulse for 5+ streak - building momentum
      HapticFeedback.mediumImpact();
      await Future.delayed(const Duration(milliseconds: 100));
      HapticFeedback.lightImpact();
    } else if (currentStreak >= 3) {
      // Slightly stronger for 3+ streak
      HapticFeedback.mediumImpact();
    } else {
      // Standard correct (1-2 streak)
      HapticFeedback.lightImpact();
    }
  }

  // === CELEBRATIONS ===

  /// Perfect session - triumphant ascending pattern
  @override
  Future<void> perfectSession() async {
    if (!_enabled) return;
    // Drumroll effect: light → medium → heavy
    HapticFeedback.lightImpact();
    await Future.delayed(const Duration(milliseconds: 100));
    HapticFeedback.mediumImpact();
    await Future.delayed(const Duration(milliseconds: 100));
    HapticFeedback.heavyImpact();
  }

  /// Level up - ascending celebration with finale
  @override
  Future<void> levelUp() async {
    if (!_enabled) return;
    HapticFeedback.lightImpact();
    await Future.delayed(const Duration(milliseconds: 120));
    HapticFeedback.mediumImpact();
    await Future.delayed(const Duration(milliseconds: 120));
    HapticFeedback.heavyImpact();
    await Future.delayed(const Duration(milliseconds: 80));
    HapticFeedback.heavyImpact();
  }

  /// Achievement unlocked - intensity scales with tier (1-5)
  @override
  Future<void> achievementUnlocked(int tier) async {
    if (!_enabled) return;

    if (tier >= 5) {
      // Grand celebration for max tier
      HapticFeedback.heavyImpact();
      await Future.delayed(const Duration(milliseconds: 100));
      HapticFeedback.heavyImpact();
      await Future.delayed(const Duration(milliseconds: 100));
      HapticFeedback.heavyImpact();
      await Future.delayed(const Duration(milliseconds: 150));
      HapticFeedback.lightImpact();
    } else if (tier >= 3) {
      // Descending pattern for mid-tier
      HapticFeedback.heavyImpact();
      await Future.delayed(const Duration(milliseconds: 100));
      HapticFeedback.mediumImpact();
      await Future.delayed(const Duration(milliseconds: 100));
      HapticFeedback.lightImpact();
    } else {
      // Simple double tap for lower tiers
      HapticFeedback.heavyImpact();
      await Future.delayed(const Duration(milliseconds: 100));
      HapticFeedback.mediumImpact();
    }
  }

  /// Streak milestone reached (7, 14, 30, 50, 100, 200, 365 days)
  @override
  Future<void> streakMilestone(int milestone) async {
    if (!_enabled) return;

    final pulseCount = switch (milestone) {
      7 => 2,
      14 => 3,
      30 => 4,
      50 => 5,
      100 => 6,
      200 => 7,
      365 => 8,
      _ => 2,
    };

    for (int i = 0; i < pulseCount; i++) {
      HapticFeedback.heavyImpact();
      if (i < pulseCount - 1) {
        await Future.delayed(const Duration(milliseconds: 100));
      }
    }
  }

  /// Session/quiz completed
  @override
  void sessionComplete() {
    if (!_enabled) return;
    HapticFeedback.mediumImpact();
  }

  // === UI INTERACTIONS ===

  @override
  void navTap() {
    if (!_enabled) return;
    HapticFeedback.lightImpact();
  }

  @override
  void toggle() {
    if (!_enabled) return;
    HapticFeedback.selectionClick();
  }

  @override
  void cardTap() {
    if (!_enabled) return;
    HapticFeedback.selectionClick();
  }

  @override
  void buttonTap() {
    if (!_enabled) return;
    HapticFeedback.lightImpact();
  }

  // === MODAL & NAVIGATION ===

  /// Swipe gesture completed
  @override
  void swipe() {
    if (!_enabled) return;
    HapticFeedback.selectionClick();
  }

  // === FEEDBACK STATES ===

  /// Error/warning state - strong feedback
  @override
  void error() {
    if (!_enabled) return;
    HapticFeedback.heavyImpact();
  }

  /// Success confirmation - lighter than achievement
  @override
  void success() {
    if (!_enabled) return;
    HapticFeedback.lightImpact();
  }
}
