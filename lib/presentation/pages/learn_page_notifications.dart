part of 'learn_page.dart';

extension _LearnPageNotifications on _LearnPageState {
  void _showXPNotification(XPGainResult xpResult) {
    if (!mounted) return;
    if (xpOverlayEntry?.mounted ?? false) {
      xpOverlayEntry!.remove();
    }
    xpOverlayEntry = LearnNotifications.showXP(
      context,
      xpResult: xpResult,
      language: sn.language,
    );
  }

  void _showAchievementNotifications(List<Achievement> achievements) {
    if (!mounted || achievements.isEmpty) return;
    LearnNotifications.showAchievements(
      context,
      achievements: achievements,
      t: sn.t,
      hapticsEnabled: sn.hapticsEnabled,
      soundEnabled: sn.soundEnabled,
    );
  }
}
