import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/app_theme.dart';
import '../../core/providers/bridge_providers.dart';
import '../../core/providers/nav_providers.dart';
import '../../core/providers/settings_provider.dart';
import '../../core/services/platform/logger_service.dart';
import '../../core/utils/date_utils.dart';
import '../utils/safe_state_mixin.dart';
import '../widgets/liquid_glass_nav_bar_widget.dart';
import '../widgets/sheets/streak_celebration_sheet.dart';
import 'exams_page.dart';
import 'learn_page.dart';
import 'maps_page.dart';
import 'trophies_page.dart';


class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> with SafeStateMixin, WidgetsBindingObserver {
  SettingsStateNotifier get _sn => ref.read(settingsProvider.notifier);
  late PageController _pageController;
  late final _notificationService = ref.read(notificationServiceProvider);
  late final _pushNotificationService = ref.read(pushNotificationServiceProvider);
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _pageController = PageController(initialPage: _selectedIndex);

    _setupNotificationHandling();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      try {
        await _checkStreakCelebration();
      } catch (e, stackTrace) {
        logger.warning(
          'Error in post-frame initialization',
          tag: 'HomePage',
          error: e,
          stackTrace: stackTrace,
        );
      }
    });
  }

  void _setupNotificationHandling() {
    // Check for pending payload (cold start from notification)
    final pending = _notificationService.consumePendingPayload();
    if (pending != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _handleNotificationPayload(pending);
      });
    }

    // Listen for future taps (app already running)
    _notificationService.onNotificationTapped = _handleNotificationPayload;

    // Push notifications (FCM)
    final pendingPush = _pushNotificationService.consumePendingPayload();
    if (pendingPush != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _handleNotificationPayload(pendingPush);
      });
    }
    _pushNotificationService.setOnMessageOpenedHandler(_handleNotificationPayload);
  }

  void _handleNotificationPayload(String payload) {
    if (!mounted) return;
    if (payload.startsWith('exam:')) {
      _onNavTap(1); // Exams tab
    } else if (payload == 'streak' || payload == 'challenge') {
      _onNavTap(0); // Learn tab
    } else if (payload.startsWith('announcement')) {
      _onNavTap(0); // Learn tab (default home)
    }
  }

  Future<void> _checkStreakCelebration() async {
    if (!mounted) return;
    final stats = ref.read(statisticsServiceProvider).stats;
    final streak = stats.currentStreak;
    final lastSession = stats.lastSessionDate;

    // Streak must be alive (studied today or yesterday)
    if (lastSession == null) return;
    final daysSince = AppDateUtils.daysBetween(lastSession, DateTime.now());
    if (daysSince > 1) return;

    // Check celebration schedule: days 2-7, then every 5 from 10
    if (!((streak >= 2 && streak <= 7) ||
        (streak >= 10 && streak % 5 == 0))) {
      return;
    }

    // Check not already celebrated for this streak value
    final settings = ref.read(settingsServiceProvider);
    int lastCelebrated = settings.lastCelebratedStreak;
    if (streak < lastCelebrated) lastCelebrated = 0; // streak was reset
    if (streak <= lastCelebrated) return;

    // Persist before showing to prevent double-show on crash
    await settings.setLastCelebratedStreak(streak);
    if (!mounted) return;
    await StreakCelebrationSheet.show(
      context,
      ref,
      streak: streak,
      language: _sn.language,
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _notificationService.onNotificationTapped = null;
    _pushNotificationService.setOnMessageOpenedHandler(null);
    _pageController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // When app resumes, recover navbar visibility only if the active page
    // isn't intentionally hiding it (e.g. an active quiz on LearnPage).
    // This fixes the bug where navbar would appear over quiz after backgrounding.
    if (state == AppLifecycleState.resumed && !ref.read(navBarVisibleProvider)) {
      // Only force-show if the Learn tab isn't actively managing navbar
      final learnIsActive = _selectedIndex == 0;
      if (!learnIsActive) {
        ref.read(navBarVisibleProvider.notifier).set(true);
      }
    }
  }

  void _onNavTap(int index) {
    if (_selectedIndex != index) {
      FocusScope.of(context).unfocus();
      setState(() {
        _selectedIndex = index;
      });
      ref.read(navBarVisibleProvider.notifier).set(true);
      _pageController.animateToPage(
        index,
        duration: AppTheme.animationNormal,
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // Subscribe to language and theme changes so all children rebuild
    ref.watch(settingsProvider.select((s) => (s.language, s.themeMode)));

    final isNavBarVisible = ref.watch(navBarVisibleProvider);
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: Stack(
        children: [
          PageView(
            controller: _pageController,
            physics: const NeverScrollableScrollPhysics(),
            children: const [
              LearnPage(
                managesNavBar: true,
              ),
              ExamsPage(),
              MapsPage(),
              TrophiesPage(),
            ],
          ),
          // Gradient shadow above navbar
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: IgnorePointer(
              child: AnimatedOpacity(
                duration: const Duration(milliseconds: 200),
                opacity: isNavBarVisible ? 1.0 : 0.0,
                child: Container(
                  height: 100,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: [
                        AppTheme.background.withValues(alpha: AppTheme.isDark ? 1.0 : 0.6),
                        AppTheme.background.withValues(alpha: AppTheme.isDark ? 0.8 : 0.3),
                        Colors.transparent,
                      ],
                      stops: const [0.0, 0.4, 1.0],
                    ),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: AnimatedSlide(
              duration: AppTheme.animationNormal,
              curve: Curves.easeOutCubic,
              offset: isNavBarVisible ? Offset.zero : const Offset(0, 1),
              child: AnimatedOpacity(
                duration: const Duration(milliseconds: 200),
                opacity: isNavBarVisible ? 1.0 : 0.0,
                child: IgnorePointer(
                  ignoring: !isNavBarVisible,
                  child: LiquidGlassNavBar(
                    currentIndex: _selectedIndex,
                    onTap: _onNavTap,
                    t: _sn.t,
                    pageController: _pageController,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
