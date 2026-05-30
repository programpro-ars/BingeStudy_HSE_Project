import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../../../../core/app_theme.dart';

/// Empty state shown when no reviews are due
class SessionEmptyState extends StatelessWidget {
  final String noReviewsLabel;
  final VoidCallback onBack;

  const SessionEmptyState({
    super.key,
    required this.noReviewsLabel,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(8),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: IconButton(
                  tooltip: 'Back',
                  icon: Icon(CupertinoIcons.arrow_left,
                      color: AppTheme.textTertiary),
                  onPressed: onBack,
                ),
              ),
            ),
            Expanded(
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        color: AppTheme.success.withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        CupertinoIcons.checkmark,
                        color: AppTheme.success,
                        size: 32,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      noReviewsLabel,
                      style: TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 15,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
