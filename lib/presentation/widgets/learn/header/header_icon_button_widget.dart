import 'package:flutter/material.dart';
import '../../../../core/app_theme.dart';

/// Minimal icon button for header actions
class HeaderIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const HeaderIconButton({
    super.key,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: AppTheme.withOpacity(AppTheme.textPrimary, 0.06),
          borderRadius: AppTheme.borderRadiusMedium,
        ),
        child: Icon(
          icon,
          color: AppTheme.textTertiary,
          size: 20,
        ),
      ),
    );
  }
}
