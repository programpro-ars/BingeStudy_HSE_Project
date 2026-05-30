import 'package:flutter/material.dart';

import '../app_theme.dart';

/// Centralized snackbar utility for consistent toast/snackbar display.
class SnackBarHelper {
  SnackBarHelper._();

  /// Show a success toast with a green check icon.
  static void showSuccess(BuildContext context, String message) {
    _show(context, message, color: AppTheme.success, icon: Icons.check_rounded);
  }

  /// Show an error toast with a red error icon.
  static void showError(BuildContext context, String message) {
    _show(context, message, color: AppTheme.error, icon: Icons.error_outline_rounded);
  }

  /// Show an info/warning toast with an orange info icon.
  static void showInfo(BuildContext context, String message) {
    _show(context, message, color: AppTheme.warning, icon: Icons.info_outline_rounded);
  }

  static void _show(
    BuildContext context,
    String message, {
    required Color color,
    required IconData icon,
  }) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.2),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 16),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: const Color(0xFF1A1A1A),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
          side: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }
}
