import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/bridge_providers.dart';
import '../shared/app_bottom_sheet.dart';
import 'header/widgets.dart';

class LearnPageHeader extends ConsumerWidget {
  final VoidCallback onSettingsTap;
  final String Function(String) t;

  const LearnPageHeader({
    super.key,
    required this.onSettingsTap,
    required this.t,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final haptics = ref.read(hapticServiceProvider);

    return Row(
      children: [
        HeaderIconButton(
          icon: Icons.tune_rounded,
          onTap: onSettingsTap,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: LevelIndicator(
            onTap: () => _showLevelSheet(context, haptics),
            xpLabel: t('xp'),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: DailyGoalIndicator(
            onTap: () => _showGoalSheet(context, haptics),
          ),
        ),
      ],
    );
  }

  void _showLevelSheet(BuildContext context, dynamic haptics) {
    haptics.buttonTap();
    showAppBottomSheet(
      context: context,
      builder: (context) => LevelDetailSheet(t: t),
    );
  }

  void _showGoalSheet(BuildContext context, dynamic haptics) {
    haptics.buttonTap();
    showAppBottomSheet(
      context: context,
      builder: (context) => DailyGoalSheet(t: t),
    );
  }
}
