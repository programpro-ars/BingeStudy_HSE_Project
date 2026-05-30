import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../../../../core/app_theme.dart';

/// Continue button for onboarding
class ContinueButton extends StatelessWidget {
  final VoidCallback onPressed;
  final Color accentColor;
  final String label;

  const ContinueButton({
    super.key,
    required this.onPressed,
    required this.accentColor,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: accentColor,
          borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              label,
              style: AppTheme.bodyLarge.copyWith(
                color: AppTheme.isDark ? Colors.black : Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(width: 8),
            Icon(
              CupertinoIcons.arrow_right,
              color: AppTheme.isDark ? Colors.black : Colors.white,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}

/// Get started button for profile page
class GetStartedButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final bool isSaving;
  final bool enabled;
  final String label;

  const GetStartedButton({
    super.key,
    required this.onPressed,
    required this.isSaving,
    required this.enabled,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: (isSaving || !enabled) ? null : onPressed,
      child: AnimatedContainer(
        duration: AppTheme.animationNormal,
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: enabled
              ? AppTheme.primaryCyan
              : AppTheme.primaryCyan.withValues(alpha: 0.4),
          borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
        ),
        child: Center(
          child: isSaving
              ? SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation(
                      AppTheme.isDark ? Colors.black : Colors.white,
                    ),
                  ),
                )
              : Text(
                  label,
                  style: AppTheme.bodyLarge.copyWith(
                    color: AppTheme.isDark ? Colors.black : Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
        ),
      ),
    );
  }
}
