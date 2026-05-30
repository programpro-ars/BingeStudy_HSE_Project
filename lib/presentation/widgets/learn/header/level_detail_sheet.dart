import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/app_theme.dart';
import '../../../../core/providers/bridge_providers.dart';
import '../../../../core/services/progress/statistics_service.dart';
import '../../../../core/services/progress/xp_service.dart';
import '../../glass_container_widget.dart';

/// Bottom sheet showing level and XP details
class LevelDetailSheet extends ConsumerStatefulWidget {
  final String Function(String) t;

  const LevelDetailSheet({super.key, required this.t});

  @override
  ConsumerState<LevelDetailSheet> createState() => _LevelDetailSheetState();
}

class _LevelDetailSheetState extends ConsumerState<LevelDetailSheet>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _progressAnimation;
  bool _isLoaded = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _progressAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
    );
    _loadData();
  }

  Future<void> _loadData() async {
    await ref.read(xpServiceProvider).init();
    await ref.read(statisticsServiceProvider).init();
    if (mounted) {
      setState(() => _isLoaded = true);
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final xpService = ref.read(xpServiceProvider);
    final stats = ref.read(statisticsServiceProvider).stats;

    return GlassContainer(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      sigma: 20,
      child: Container(
          decoration: BoxDecoration(
            color: AppTheme.sheetBackground.withValues(alpha: 0.95),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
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
                  const SizedBox(height: 24),
                  if (_isLoaded) ...[
                    // Level circle with animation
                    _buildLevelCircle(xpService),
                    const SizedBox(height: 20),
                    // Level title
                    Text(
                      _getLevelTitle(xpService),
                      style: TextStyle(
                        color: AppTheme.textPrimary,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 6),
                    // XP count
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.bolt_rounded,
                          color: AppTheme.primaryYellow,
                          size: 18,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${xpService.totalXP} ${widget.t('xp')}',
                          style: TextStyle(
                            color: AppTheme.textPrimary.withValues(alpha: 0.7),
                            fontSize: 15,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    // Progress bar
                    _buildProgressBar(xpService),
                    const SizedBox(height: 24),
                    // Stats row
                    _buildStatsRow(stats),
                  ] else
                    const SizedBox(
                      height: 200,
                      child: Center(
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Color(0xFF8B5CF6),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
    );
  }

  String _getLevelTitle(IXPService xpService) {
    final rawTitle = widget.t(xpService.currentLevelTitle);
    if (xpService.currentLevel > XPService.levelTitles.length) {
      final n = xpService.currentLevel - XPService.levelTitles.length + 1;
      return rawTitle.replaceAll('{n}', '$n');
    }
    return rawTitle;
  }

  Widget _buildLevelCircle(IXPService xpService) {
    return AnimatedBuilder(
      animation: _progressAnimation,
      builder: (context, child) {
        return Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF6366F1).withValues(
                  alpha: 0.4 * _progressAnimation.value,
                ),
                blurRadius: 20,
                spreadRadius: 2,
              ),
            ],
          ),
          child: Center(
            child: Text(
              '${xpService.currentLevel}',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 32,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildProgressBar(IXPService xpService) {
    final progress = xpService.progressToNextLevel;
    final xpNeeded = xpService.xpForNextLevel - xpService.totalXP;

    return Column(
      children: [
        Text(
          '$xpNeeded ${widget.t('xp')} ${widget.t('xp_to_level')} ${xpService.currentLevel + 1}',
          style: TextStyle(
            color: AppTheme.textPrimary.withValues(alpha: 0.5),
            fontSize: 13,
          ),
        ),
        const SizedBox(height: 8),
        AnimatedBuilder(
          animation: _progressAnimation,
          builder: (context, child) {
            return ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: progress * _progressAnimation.value,
                minHeight: 10,
                backgroundColor: AppTheme.overlay.withValues(alpha: 0.08),
                valueColor: const AlwaysStoppedAnimation<Color>(
                  Color(0xFF8B5CF6),
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildStatsRow(UserStatistics stats) {
    return Row(
      children: [
        Expanded(
          child: _StatItem(
            icon: Icons.local_fire_department_rounded,
            iconColor: const Color(0xFFFF6B35),
            value: '${stats.currentStreak}',
            label: widget.t('streak'),
          ),
        ),
        Container(
          width: 1,
          height: 40,
          color: AppTheme.overlay.withValues(alpha: 0.1),
        ),
        Expanded(
          child: _StatItem(
            icon: Icons.check_circle_rounded,
            iconColor: const Color(0xFF4ADE80),
            value: '${stats.totalSessions}',
            label: widget.t('sessions'),
          ),
        ),
        Container(
          width: 1,
          height: 40,
          color: AppTheme.overlay.withValues(alpha: 0.1),
        ),
        Expanded(
          child: _StatItem(
            icon: Icons.star_rounded,
            iconColor: const Color(0xFFFBBF24),
            value: '${(stats.overallAccuracy * 100).round()}%',
            label: widget.t('accuracy'),
          ),
        ),
      ],
    );
  }
}

class _StatItem extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String value;
  final String label;

  const _StatItem({
    required this.icon,
    required this.iconColor,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: iconColor, size: 20),
        const SizedBox(height: 6),
        Text(
          value,
          style: TextStyle(
            color: AppTheme.textPrimary,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            color: AppTheme.textPrimary.withValues(alpha: 0.5),
            fontSize: 11,
          ),
        ),
      ],
    );
  }
}
