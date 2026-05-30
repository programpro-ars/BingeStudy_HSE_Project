import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../../../core/app_theme.dart';
import '../glass_container_widget.dart';

class ErrorView extends StatelessWidget {
  final String errorLabel;
  final String? errorMessage;
  final String unknownErrorLabel;
  final String backLabel;
  final VoidCallback onBack;
  final VoidCallback? onRetry;
  final String retryLabel;

  const ErrorView({
    super.key,
    required this.errorLabel,
    required this.errorMessage,
    this.unknownErrorLabel = 'Unknown error',
    required this.backLabel,
    required this.onBack,
    this.onRetry,
    this.retryLabel = 'Try Again',
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          GlassContainer(
            borderRadius: BorderRadius.circular(20),
            sigma: 10,
            child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      AppTheme.error.withValues(alpha: 0.2),
                      AppTheme.error.withValues(alpha: 0.1),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: AppTheme.error.withValues(alpha: 0.3),
                  ),
                ),
                child: Icon(
                  CupertinoIcons.exclamationmark_circle,
                  color: AppTheme.error,
                  size: 44,
                ),
              ),
            ),
          const SizedBox(height: 20),
          Text(
            errorLabel.replaceAll(': ', ''),
            style: TextStyle(
              color: AppTheme.error,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            errorMessage ?? unknownErrorLabel,
            style: TextStyle(
              color: AppTheme.textPrimary.withValues(alpha: 0.8),
              fontSize: 14,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          if (onRetry != null) ...[
            GestureDetector(
              onTap: onRetry,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  retryLabel,
                  style: const TextStyle(
                    color: Colors.black,
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
          ],
          GestureDetector(
            onTap: onBack,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
              decoration: BoxDecoration(
                color: AppTheme.overlay.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: AppTheme.overlay.withValues(alpha: 0.2),
                ),
              ),
              child: Text(
                backLabel,
                style: TextStyle(
                  color: AppTheme.textPrimary,
                  fontWeight: FontWeight.w600,
                  fontSize: 15,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
