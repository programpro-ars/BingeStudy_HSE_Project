import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../../../../core/app_theme.dart';

/// Goal tier definition
class _GoalTier {
  final int questions;
  final String titleKey;
  final String descKey;
  final IconData icon;
  final Color color;

  const _GoalTier({
    required this.questions,
    required this.titleKey,
    required this.descKey,
    required this.icon,
    required this.color,
  });
}

final _goalTiers = [
  _GoalTier(
    questions: 10,
    titleKey: 'goal_casual',
    descKey: 'goal_casual_desc',
    icon: CupertinoIcons.leaf_arrow_circlepath,
    color: AppTheme.primaryGreen,
  ),
  _GoalTier(
    questions: 20,
    titleKey: 'goal_regular',
    descKey: 'goal_regular_desc',
    icon: CupertinoIcons.book,
    color: AppTheme.primaryCyan,
  ),
  _GoalTier(
    questions: 30,
    titleKey: 'goal_serious',
    descKey: 'goal_serious_desc',
    icon: CupertinoIcons.flame,
    color: AppTheme.primaryOrange,
  ),
  _GoalTier(
    questions: 50,
    titleKey: 'goal_intense',
    descKey: 'goal_intense_desc',
    icon: CupertinoIcons.bolt,
    color: AppTheme.primaryPurple,
  ),
];

/// Goal picker page shown during onboarding
class GoalPickerPage extends StatelessWidget {
  final int selectedGoal;
  final ValueChanged<int> onGoalChanged;
  final String Function(String) t;

  const GoalPickerPage({
    super.key,
    required this.selectedGoal,
    required this.onGoalChanged,
    required this.t,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final available = constraints.maxHeight;
        // Compact mode for small screens (< 500px available)
        final compact = available < 500;

        final headingStyle = compact
            ? AppTheme.headingMedium
            : AppTheme.headingLarge;
        final cardPadding = compact ? 10.0 : 16.0;
        final cardSpacing = compact ? 6.0 : 10.0;
        final iconSize = compact ? 36.0 : 44.0;
        final iconSymbolSize = compact ? 18.0 : 22.0;
        final checkSize = compact ? 20.0 : 24.0;
        final checkIconSize = compact ? 14.0 : 16.0;
        final headerGap = compact ? 16.0 : 28.0;

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(height: 12),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  t('goal_title'),
                  style: headingStyle,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                ),
              ),
              if (!compact)
                const SizedBox(height: 8),
              SizedBox(height: headerGap),
              // Goal cards
              ...List.generate(_goalTiers.length, (index) {
                final tier = _goalTiers[index];
                final isSelected = selectedGoal == tier.questions;
                return Padding(
                  padding: EdgeInsets.only(bottom: cardSpacing),
                  child: _GoalOptionCard(
                    tier: tier,
                    isSelected: isSelected,
                    onTap: () => onGoalChanged(tier.questions),
                    questionsLabel: t('goal_questions_per_day')
                        .replaceAll('{n}', tier.questions.toString()),
                    titleLabel: t(tier.titleKey),
                    descLabel: t(tier.descKey),
                    compact: compact,
                    cardPadding: cardPadding,
                    iconSize: iconSize,
                    iconSymbolSize: iconSymbolSize,
                    checkSize: checkSize,
                    checkIconSize: checkIconSize,
                  ),
                );
              }),
              const SizedBox(height: 12),
            ],
          ),
        );
      },
    );
  }
}

class _GoalOptionCard extends StatelessWidget {
  final _GoalTier tier;
  final bool isSelected;
  final VoidCallback onTap;
  final String questionsLabel;
  final String titleLabel;
  final String descLabel;
  final bool compact;
  final double cardPadding;
  final double iconSize;
  final double iconSymbolSize;
  final double checkSize;
  final double checkIconSize;

  const _GoalOptionCard({
    required this.tier,
    required this.isSelected,
    required this.onTap,
    required this.questionsLabel,
    required this.titleLabel,
    required this.descLabel,
    required this.compact,
    required this.cardPadding,
    required this.iconSize,
    required this.iconSymbolSize,
    required this.checkSize,
    required this.checkIconSize,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedScale(
        scale: isSelected ? 1.02 : 1.0,
        duration: AppTheme.animationNormal,
        curve: Curves.easeOutCubic,
        child: AnimatedContainer(
          duration: AppTheme.animationNormal,
          curve: Curves.easeOutCubic,
          padding: EdgeInsets.all(cardPadding),
          decoration: BoxDecoration(
            color: isSelected
                ? tier.color.withValues(alpha: 0.12)
                : AppTheme.overlay.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
            border: Border.all(
              color: isSelected
                  ? tier.color.withValues(alpha: 0.4)
                  : AppTheme.overlay.withValues(alpha: 0.1),
              width: isSelected ? 1.5 : 1,
            ),
          ),
          child: Row(
            children: [
              // Icon container
              AnimatedContainer(
                duration: AppTheme.animationNormal,
                width: iconSize,
                height: iconSize,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isSelected
                      ? tier.color.withValues(alpha: 0.2)
                      : AppTheme.overlay.withValues(alpha: 0.06),
                ),
                child: Icon(
                  tier.icon,
                  color: isSelected ? tier.color : AppTheme.textTertiary,
                  size: iconSymbolSize,
                ),
              ),
              SizedBox(width: compact ? 10 : 14),
              // Text content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      titleLabel,
                      style: (compact ? AppTheme.bodyMedium : AppTheme.bodyLarge)
                          .copyWith(
                        color: isSelected
                            ? AppTheme.textPrimary
                            : AppTheme.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      questionsLabel,
                      style: (compact ? AppTheme.caption : AppTheme.bodySmall)
                          .copyWith(
                        color: isSelected
                            ? tier.color
                            : AppTheme.textDisabled,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    if (!compact) ...[
                      const SizedBox(height: 2),
                      Text(
                        descLabel,
                        style: AppTheme.bodySmall.copyWith(
                          color: AppTheme.textTertiary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              // Check indicator
              AnimatedContainer(
                duration: AppTheme.animationNormal,
                width: checkSize,
                height: checkSize,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isSelected
                      ? tier.color
                      : Colors.transparent,
                  border: Border.all(
                    color: isSelected
                        ? tier.color
                        : AppTheme.overlay.withValues(alpha: 0.2),
                    width: 2,
                  ),
                ),
                child: isSelected
                    ? Icon(
                        Icons.check_rounded,
                        color: Colors.white,
                        size: checkIconSize,
                      )
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
