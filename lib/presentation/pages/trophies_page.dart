import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/app_theme.dart';
import '../../core/providers/bridge_providers.dart';
import '../../core/providers/settings_provider.dart';
import '../../core/services/progress/achievement_service.dart';
import '../../core/services/progress/statistics_service.dart';
import '../../core/utils/responsive_utils.dart';
import '../utils/safe_state_mixin.dart';
import 'trophies/widgets/widgets.dart';

class TrophiesPage extends ConsumerStatefulWidget {
  const TrophiesPage({
    super.key,
  });

  @override
  ConsumerState<TrophiesPage> createState() => _TrophiesPageState();
}

class _TrophiesPageState extends ConsumerState<TrophiesPage>
    with
        SingleTickerProviderStateMixin,
        WidgetsBindingObserver,
        SafeStateMixin {
  SettingsStateNotifier get _sn => ref.read(settingsProvider.notifier);
  late AnimationController _animationController;
  bool _completedExpanded = false;
  final Map<AchievementCategory, bool> _categoryExpanded = {};
  bool _isLoading = true;
  bool _hasPlayedAnimation = false;

  static const List<Achievement> _allAchievements =
      AchievementService.allAchievements;

  /// Compute achievement lists from current stats.
  /// No caching — filtering 25 items is negligible.
  ({List<Achievement> completed, Map<AchievementCategory, List<Achievement>> uncompletedByCategory})
      _computeAchievements(UserStatistics stats) {
    final completed = _allAchievements
        .where((a) => AchievementService.isUnlocked(a, stats))
        .toList()
      ..sort((a, b) => b.tier.compareTo(a.tier));
    final uncompleted = _allAchievements
        .where((a) => !AchievementService.isUnlocked(a, stats))
        .toList();

    final uncompletedByCategory = <AchievementCategory, List<Achievement>>{};
    for (final category in AchievementCategory.values) {
      final categoryAchievements =
          uncompleted.where((a) => a.category == category).toList();
      if (categoryAchievements.isNotEmpty) {
        uncompletedByCategory[category] = categoryAchievements;
      }
    }

    return (completed: completed, uncompletedByCategory: uncompletedByCategory);
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _initializeStats();
  }

  void _initializeStats() {
    if (mounted) {
      setState(() => _isLoading = false);
      _playAnimationIfNeeded();
    }
  }

  void _playAnimationIfNeeded() {
    if (!_hasPlayedAnimation) {
      _hasPlayedAnimation = true;
      _animationController.forward();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _animationController.dispose();
    super.dispose();
  }

  IconData _getCategoryIcon(AchievementCategory category) => switch (category) {
        AchievementCategory.mastery => CupertinoIcons.checkmark_circle_fill,
        AchievementCategory.dedication => Icons.school_rounded,
        AchievementCategory.consistency => CupertinoIcons.flame_fill,
        AchievementCategory.perfection => Icons.diamond_rounded,
        AchievementCategory.explorer => CupertinoIcons.compass,
      };

  String _getCategoryName(AchievementCategory category) => switch (category) {
        AchievementCategory.mastery => _sn.t('category_mastery'),
        AchievementCategory.dedication => _sn.t('category_dedication'),
        AchievementCategory.consistency => _sn.t('category_consistency'),
        AchievementCategory.perfection => _sn.t('category_perfection'),
        AchievementCategory.explorer => _sn.t('category_explorer'),
      };

  @override
  Widget build(BuildContext context) {
    ref.watch(settingsProvider.select((s) => s.language)); // Rebuild on language change only
    if (_isLoading) {
      return Scaffold(
        backgroundColor: Colors.transparent,
        body: Center(
          child: CircularProgressIndicator(color: AppTheme.primaryAmber),
        ),
      );
    }

    final stats = ref.read(statisticsServiceProvider).stats;
    final (:completed, :uncompletedByCategory) = _computeAchievements(stats);

    final topPadding = MediaQuery.of(context).padding.top;
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            // Profile section
            SliverPadding(
              padding: EdgeInsets.fromLTRB(
                ResponsiveUtils.horizontalPadding(context),
                topPadding + 20,
                ResponsiveUtils.horizontalPadding(context),
                0,
              ),
              sliver: SliverToBoxAdapter(
                child: ProfileSection(
                  onEditTap: () => EditProfileSheet.show(
                    context,
                    _sn.t,
                    safeSetState,
                  ),
                ),
              ),
            ),
            // Separator
            SliverPadding(
              padding: EdgeInsets.fromLTRB(
                ResponsiveUtils.horizontalPadding(context),
                20,
                ResponsiveUtils.horizontalPadding(context),
                0,
              ),
              sliver: SliverToBoxAdapter(
                child: Container(
                  height: 1,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.transparent,
                        AppTheme.textDisabled.withValues(alpha: 0.3),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),
            ),
            // Header
            SliverPadding(
              padding: EdgeInsets.fromLTRB(
                ResponsiveUtils.horizontalPadding(context),
                20,
                ResponsiveUtils.horizontalPadding(context),
                0,
              ),
              sliver: SliverToBoxAdapter(
                child: _buildHeader(completed.length),
              ),
            ),
            // Progress overview
            SliverPadding(
              padding: EdgeInsets.fromLTRB(
                ResponsiveUtils.horizontalPadding(context),
                20,
                ResponsiveUtils.horizontalPadding(context),
                0,
              ),
              sliver: SliverToBoxAdapter(
                child: ProgressOverview(
                  completedCount: completed.length,
                  totalCount: _allAchievements.length,
                  animation: _animationController,
                  t: _sn.t,
                ),
              ),
            ),
            // Completed achievements
            if (completed.isNotEmpty) ...[
              SliverPadding(
                padding: EdgeInsets.fromLTRB(
                  ResponsiveUtils.horizontalPadding(context),
                  28,
                  ResponsiveUtils.horizontalPadding(context),
                  12,
                ),
                sliver: SliverToBoxAdapter(
                  child: CollapsibleHeader(
                    title: _sn.t('completed'),
                    icon: Icons.emoji_events_rounded,
                    color: AppTheme.primaryAmber,
                    count: completed.length,
                    isExpanded: _completedExpanded,
                    onTap: () => setState(
                        () => _completedExpanded = !_completedExpanded),
                    achievements: completed,
                  ),
                ),
              ),
              if (_completedExpanded)
                SliverPadding(
                  padding: EdgeInsets.symmetric(
                    horizontal: ResponsiveUtils.horizontalPadding(context),
                  ),
                  sliver: SliverGrid(
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount:
                          ResponsiveUtils.gridCrossAxisCount(context),
                      mainAxisSpacing: ResponsiveUtils.gridSpacing(context),
                      crossAxisSpacing: ResponsiveUtils.gridSpacing(context),
                      childAspectRatio:
                          ResponsiveUtils.gridAspectRatio(context),
                    ),
                    delegate: SliverChildBuilderDelegate(
                      (context, index) =>
                          _buildAchievementCard(completed[index], stats, true),
                      childCount: completed.length,
                    ),
                  ),
                ),
            ],
            // Uncompleted achievements by category
            ...uncompletedByCategory.entries.expand((entry) {
              final isExpanded = _categoryExpanded[entry.key] ?? true;
              return [
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(
                    ResponsiveUtils.horizontalPadding(context),
                    28,
                    ResponsiveUtils.horizontalPadding(context),
                    12,
                  ),
                  sliver: SliverToBoxAdapter(
                    child: CollapsibleHeader(
                      title: _getCategoryName(entry.key),
                      icon: _getCategoryIcon(entry.key),
                      color: AchievementService.getCategoryColor(entry.key),
                      count: entry.value.length,
                      isExpanded: isExpanded,
                      onTap: () => setState(
                          () => _categoryExpanded[entry.key] = !isExpanded),
                      achievements: entry.value,
                      showCount: false,
                      grayscalePreviews: true,
                    ),
                  ),
                ),
                if (isExpanded)
                  SliverPadding(
                    padding: EdgeInsets.symmetric(
                      horizontal: ResponsiveUtils.horizontalPadding(context),
                    ),
                    sliver: SliverGrid(
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount:
                            ResponsiveUtils.gridCrossAxisCount(context),
                        mainAxisSpacing: ResponsiveUtils.gridSpacing(context),
                        crossAxisSpacing: ResponsiveUtils.gridSpacing(context),
                        childAspectRatio:
                            ResponsiveUtils.gridAspectRatio(context),
                      ),
                      delegate: SliverChildBuilderDelegate(
                        (context, index) => _buildAchievementCard(
                            entry.value[index], stats, false),
                        childCount: entry.value.length,
                      ),
                    ),
                  ),
              ];
            }),
            const SliverPadding(padding: EdgeInsets.only(bottom: 140)),
          ],
        ),
    );
  }

  Widget _buildHeader(int completedCount) {
    return Row(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: AppTheme.primaryAmber
                .withValues(alpha: AppTheme.opacityVeryLow),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: AppTheme.primaryAmber.withValues(alpha: 0.3),
            ),
          ),
          child: ClipRRect(
            borderRadius: AppTheme.borderRadiusMedium,
            child: Image.asset(
              'assets/headers/trophies_header.png',
              fit: BoxFit.cover,
              cacheWidth: 144,
              cacheHeight: 144,
              errorBuilder: (context, error, stackTrace) => Padding(
                padding: const EdgeInsets.all(10),
                child: Icon(
                  Icons.emoji_events_rounded,
                  color: AppTheme.primaryAmber,
                  size: 24,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(_sn.t('achievements'), style: AppTheme.headingLarge),
              Text(
                '$completedCount / ${_allAchievements.length} ${_sn.t('unlocked')}',
                style:
                    TextStyle(color: AppTheme.textTertiary, fontSize: 14),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAchievementCard(
      Achievement achievement, UserStatistics stats, bool isUnlocked) {
    final progress =
        AchievementService.getProgressForAchievement(achievement, stats);

    return AchievementCard(
      achievement: achievement,
      progress: progress,
      isUnlocked: isUnlocked,
      animation: _animationController,
      t: _sn.t,
      onTap: () => AchievementDetailSheet.show(
        context: context,
        achievement: achievement,
        progress: progress,
        isUnlocked: isUnlocked,
        t: _sn.t,
      ),
    );
  }
}
