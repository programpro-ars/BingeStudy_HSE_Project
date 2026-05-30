import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../../../core/app_theme.dart';
import '../glass_container_widget.dart';

/// Goal tier for the picker
class _GoalOption {
  final int questions;
  final String titleKey;
  final IconData icon;
  final Color color;

  const _GoalOption({
    required this.questions,
    required this.titleKey,
    required this.icon,
    required this.color,
  });
}

final _options = [
  _GoalOption(
    questions: 10,
    titleKey: 'goal_casual',
    icon: CupertinoIcons.leaf_arrow_circlepath,
    color: AppTheme.primaryGreen,
  ),
  _GoalOption(
    questions: 20,
    titleKey: 'goal_regular',
    icon: CupertinoIcons.book,
    color: AppTheme.primaryCyan,
  ),
  _GoalOption(
    questions: 30,
    titleKey: 'goal_serious',
    icon: CupertinoIcons.flame,
    color: AppTheme.primaryOrange,
  ),
  _GoalOption(
    questions: 50,
    titleKey: 'goal_intense',
    icon: CupertinoIcons.bolt,
    color: AppTheme.primaryPurple,
  ),
];

/// Bottom sheet for picking daily questions goal from settings.
/// Returns the selected goal value or null if dismissed.
class GoalPickerSheet extends StatefulWidget {
  final int currentGoal;
  final String Function(String) t;

  const GoalPickerSheet({
    super.key,
    required this.currentGoal,
    required this.t,
  });

  @override
  State<GoalPickerSheet> createState() => _GoalPickerSheetState();
}

class _GoalPickerSheetState extends State<GoalPickerSheet> {
  late int _selected;

  @override
  void initState() {
    super.initState();
    _selected = widget.currentGoal;
  }

  @override
  Widget build(BuildContext context) {
    return GlassContainer(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      sigma: 20,
      child: Container(
          decoration: BoxDecoration(
            color: AppTheme.sheetBackground.withValues(alpha: 0.95),
            borderRadius:
                const BorderRadius.vertical(top: Radius.circular(24)),
            border: Border.all(
              color: AppTheme.overlay.withValues(alpha: 0.08),
            ),
          ),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Handle
                  Container(
                    width: 36,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppTheme.overlay.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    widget.t('daily_goal'),
                    style: TextStyle(
                      color: AppTheme.textPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  ...List.generate(_options.length, (index) {
                    final opt = _options[index];
                    final isSelected = _selected == opt.questions;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: GestureDetector(
                        onTap: () {
                          setState(() => _selected = opt.questions);
                          Navigator.of(context).pop(opt.questions);
                        },
                        child: AnimatedContainer(
                          duration: AppTheme.animationNormal,
                          curve: Curves.easeOutCubic,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 14),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? opt.color.withValues(alpha: 0.12)
                                : AppTheme.overlay.withValues(alpha: 0.04),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: isSelected
                                  ? opt.color.withValues(alpha: 0.4)
                                  : AppTheme.overlay.withValues(alpha: 0.08),
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                opt.icon,
                                color: isSelected
                                    ? opt.color
                                    : AppTheme.textTertiary,
                                size: 22,
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Text(
                                  widget.t(opt.titleKey),
                                  style: TextStyle(
                                    color: isSelected
                                        ? AppTheme.textPrimary
                                        : AppTheme.textSecondary,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              Text(
                                widget.t('goal_questions_per_day').replaceAll(
                                    '{n}', opt.questions.toString()),
                                style: TextStyle(
                                  color: isSelected
                                      ? opt.color
                                      : AppTheme.textDisabled,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(width: 10),
                              AnimatedContainer(
                                duration: AppTheme.animationNormal,
                                width: 22,
                                height: 22,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: isSelected
                                      ? opt.color
                                      : Colors.transparent,
                                  border: Border.all(
                                    color: isSelected
                                        ? opt.color
                                        : AppTheme.overlay.withValues(alpha: 0.2),
                                    width: 2,
                                  ),
                                ),
                                child: isSelected
                                    ? const Icon(
                                        Icons.check_rounded,
                                        color: Colors.black,
                                        size: 14,
                                      )
                                    : null,
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),
        ),
    );
  }
}