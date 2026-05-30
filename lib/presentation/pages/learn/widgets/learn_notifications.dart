import 'package:flutter/material.dart';

import '../../../../core/services/progress/achievement_service.dart';
import '../../../../core/services/progress/xp_service.dart';
import '../../../widgets/achievement_notification_widget.dart';
import '../../../widgets/learn/xp_notification_widget.dart';

/// Helpers for showing XP and achievement overlay notifications.
class LearnNotifications {
  LearnNotifications._();

  /// Show an XP gain notification overlay. Returns the [OverlayEntry] for
  /// cleanup (caller should remove the previous entry before inserting).
  static OverlayEntry showXP(
    BuildContext context, {
    required XPGainResult xpResult,
    required String language,
  }) {
    final overlay = Overlay.of(context);
    OverlayEntry? entry;
    bool isRemoved = false;

    void safeRemove() {
      if (!isRemoved && entry != null && entry.mounted) {
        isRemoved = true;
        entry.remove();
      }
    }

    entry = OverlayEntry(
      builder: (context) => XPNotificationWidget(
        xpResult: xpResult,
        onDismiss: safeRemove,
        language: language,
      ),
    );

    overlay.insert(entry);

    return entry;
  }

  /// Show a sequence of achievement unlock notifications.
  static void showAchievements(
    BuildContext context, {
    required List<Achievement> achievements,
    required String Function(String) t,
    required bool hapticsEnabled,
    required bool soundEnabled,
  }) {
    if (achievements.isEmpty) return;

    final unlockedLabel = t('achievement_unlocked');
    final notifications = achievements.map((achievement) {
      return AchievementNotificationData(
        id: achievement.id,
        title: t(achievement.titleKey),
        description: t(achievement.descriptionKey),
        imagePath: 'assets/trophies/${achievement.imagePlaceholder}.png',
        categoryColor:
            AchievementService.getCategoryColor(achievement.category),
        unlockedLabel: unlockedLabel,
        tier: achievement.tier,
      );
    }).toList();

    AchievementNotificationOverlay.showMultiple(
      context,
      notifications,
      hapticsEnabled: hapticsEnabled,
      soundEnabled: soundEnabled,
    );
  }
}
