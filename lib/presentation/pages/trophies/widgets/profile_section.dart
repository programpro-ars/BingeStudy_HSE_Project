import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/app_theme.dart';
import '../../../../core/localization/translations.dart';
import '../../../../core/providers/bridge_providers.dart';
import '../../../../core/services/progress/xp_service.dart';
import '../../../widgets/shared/avatar_widget.dart';

/// Profile section widget at top of trophies page
class ProfileSection extends ConsumerWidget {
  final VoidCallback onEditTap;

  const ProfileSection({
    super.key,
    required this.onEditTap,
  });

  String _translateLevelTitle(IXPService xpService, String lang) {
    final raw = Translations.get(xpService.currentLevelTitle, lang);
    if (xpService.currentLevel > XPService.levelTitles.length) {
      final n = xpService.currentLevel - XPService.levelTitles.length + 1;
      return raw.replaceAll('{n}', '$n');
    }
    return raw;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.read(profileServiceProvider).profile;
    final xpService = ref.read(xpServiceProvider);
    final lang = ref.read(settingsServiceProvider).language;

    return GestureDetector(
      onTap: () {
        ref.read(hapticServiceProvider).buttonTap();
        onEditTap();
      },
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppTheme.withOpacity(AppTheme.textPrimary, 0.05),
          borderRadius: AppTheme.borderRadiusLarge,
          border: Border.all(
            color: AppTheme.overlay.withValues(alpha: 0.08),
          ),
        ),
        child: Row(
          children: [
            // Avatar
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: AvatarWidget(
                avatarId: profile.avatarId,
                size: 48,
                borderRadius: 14,
                fallbackName: profile.displayName,
              ),
            ),
            const SizedBox(width: 14),
            // Name and title
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    profile.displayName,
                    style: TextStyle(
                      color: AppTheme.textPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    _translateLevelTitle(xpService, lang),
                    style: TextStyle(
                      color: AppTheme.textTertiary,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            // Edit button
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: AppTheme.withOpacity(AppTheme.textPrimary, 0.06),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                CupertinoIcons.pencil,
                size: 18,
                color: AppTheme.textTertiary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
