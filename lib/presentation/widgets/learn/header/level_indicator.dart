import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/app_theme.dart';
import '../../../../core/providers/bridge_providers.dart';

/// Compact level & XP indicator.
/// Reads live data from XPService on every rebuild so the level and XP
/// stay accurate after sessions award XP.
class LevelIndicator extends ConsumerStatefulWidget {
  final VoidCallback? onTap;
  final String xpLabel;

  const LevelIndicator({
    super.key,
    this.onTap,
    required this.xpLabel,
  });

  @override
  ConsumerState<LevelIndicator> createState() => _LevelIndicatorState();
}

class _LevelIndicatorState extends ConsumerState<LevelIndicator> {
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    _ensureInitialized();
  }

  Future<void> _ensureInitialized() async {
    await ref.read(xpServiceProvider).init();
    if (mounted) setState(() => _ready = true);
  }

  String _formatXP(int xp) {
    if (xp >= 1000000) return '${(xp / 1000000).toStringAsFixed(1)}M';
    if (xp >= 1000) return '${(xp / 1000).toStringAsFixed(1)}K';
    return '$xp';
  }

  @override
  Widget build(BuildContext context) {
    // Read live values from service on every rebuild
    final service = ref.read(xpServiceProvider);
    final totalXP = _ready ? service.totalXP : 0;

    return GestureDetector(
      onTap: widget.onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        height: 48,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: AppTheme.withOpacity(AppTheme.textPrimary, 0.06),
          borderRadius: AppTheme.borderRadiusMedium,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.bolt_rounded,
              color: AppTheme.primaryYellow,
              size: 18,
            ),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                _formatXP(totalXP),
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
                style: TextStyle(
                  color: AppTheme.textPrimary,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
