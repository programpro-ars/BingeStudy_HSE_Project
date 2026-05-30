import 'package:flutter/material.dart';
import '../../../../core/app_theme.dart';
import '../../../widgets/liquid_loading_indicator_widget.dart';

/// Full-screen loading card shown in the feed while the next batch generates.
/// Displays the brain animation (LiquidLoadingIndicator) with "Generating..." text.
class FeedLoadingCard extends StatelessWidget {
  final String Function(String) t;

  const FeedLoadingCard({super.key, required this.t});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const LiquidLoadingIndicator(),
          const SizedBox(height: 24),
          Text(
            t('generating'),
            style: TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
