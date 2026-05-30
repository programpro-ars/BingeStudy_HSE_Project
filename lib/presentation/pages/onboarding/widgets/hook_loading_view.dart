import 'package:flutter/cupertino.dart';

import '../../../../core/app_theme.dart';
import '../../../../core/services/platform/sound_service.dart';
import '../../../widgets/liquid_loading_indicator_widget.dart';

/// Loading view shown while generating hook quiz questions.
/// Uses the same LiquidLoadingIndicator and loading sound loop
/// as the regular study session generation.
class HookLoadingView extends StatefulWidget {
  final String Function(String) t;
  final ISoundService sound;

  const HookLoadingView({
    super.key,
    required this.t,
    required this.sound,
  });

  @override
  State<HookLoadingView> createState() => _HookLoadingViewState();
}

class _HookLoadingViewState extends State<HookLoadingView> {
  @override
  void initState() {
    super.initState();
    try {
      widget.sound.startLoadingLoop();
    } catch (_) {}
  }

  @override
  void dispose() {
    try {
      widget.sound.stopLoadingLoop();
    } catch (_) {}
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox.expand(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const LiquidLoadingIndicator(),
          const SizedBox(height: 24),
          Text(
            widget.t('hook_loading'),
            style: AppTheme.headingSmall.copyWith(
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            widget.t('hook_loading_tip'),
            style: AppTheme.bodySmall.copyWith(
              color: AppTheme.textTertiary,
              letterSpacing: 0.5,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 120),
        ],
      ),
    );
  }
}
