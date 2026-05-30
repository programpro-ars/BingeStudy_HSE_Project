import 'package:flutter/cupertino.dart';

import '../../../core/app_theme.dart';
import '../../../core/avatar_data.dart';

/// Reusable avatar display widget used across the entire app.
///
/// Shows the pre-generated avatar image if [avatarId] is set,
/// otherwise falls back to the first letter of [fallbackName] or a person icon.
class AvatarWidget extends StatelessWidget {
  final String? avatarId;
  final double size;
  final String? fallbackName;
  final double? borderRadius;

  const AvatarWidget({
    super.key,
    this.avatarId,
    required this.size,
    this.fallbackName,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    if (!size.isFinite) {
      return LayoutBuilder(
        builder: (context, constraints) {
          final resolved = constraints.biggest.shortestSide;
          return _buildAvatar(resolved.isFinite ? resolved : 48);
        },
      );
    }
    return _buildAvatar(size);
  }

  Widget _buildAvatar(double resolvedSize) {
    final radius = borderRadius ?? (resolvedSize * 0.3);

    if (avatarId != null && avatarId!.isNotEmpty) {
      return Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: AvatarData.getColor(avatarId!),
          borderRadius: BorderRadius.circular(radius),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(radius),
          child: Image.asset(
            AvatarData.getAssetPath(avatarId!),
            width: size,
            height: size,
            fit: BoxFit.cover,
          ),
        ),
      );
    }

    // Fallback: first letter of name
    if (fallbackName != null && fallbackName!.isNotEmpty) {
      return Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: AppTheme.overlay.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(radius),
        ),
        child: Center(
          child: Text(
            fallbackName![0].toUpperCase(),
            style: TextStyle(
              color: AppTheme.textPrimary.withValues(alpha: 0.5),
              fontSize: resolvedSize * 0.4,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      );
    }

    // Last resort: person icon
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppTheme.withOpacity(AppTheme.textPrimary, 0.1),
        borderRadius: BorderRadius.circular(radius),
      ),
      child: Icon(
        CupertinoIcons.person_fill,
        color: AppTheme.textTertiary,
        size: resolvedSize * 0.5,
      ),
    );
  }
}
