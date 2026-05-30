import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../domain/entities/exam.dart';
import '../domain/entities/roadmap.dart';
import '../presentation/pages/category_page.dart';
import '../presentation/pages/exam_form/exam_form_page.dart';
import '../presentation/pages/home_page.dart';
import '../presentation/pages/learn_page.dart';
import '../presentation/pages/onboarding_page.dart';
import '../presentation/pages/review_session_page.dart';
import '../presentation/pages/roadmap_detail_page.dart';
import '../presentation/pages/settings/settings_page.dart';
import '../presentation/pages/splash_page.dart';
import 'app_theme.dart';
import 'providers/app_state_provider.dart';
import 'services/platform/logger_service.dart';

/// Route paths used throughout the app.
abstract final class AppRoutes {
  static const splash = '/splash';
  static const onboarding = '/onboarding';
  static const home = '/';
  static const study = '/study';
  static const review = '/review';
  static const roadmap = '/roadmap';
  static const category = '/category/:name';
  static const settings = '/settings';
  static const examForm = '/exam-form';

  /// Build category path with name substituted.
  static String categoryPath(String name) => '/category/$name';
}

/// Extra data for the /study route.
class StudyRouteExtra {
  final Exam? examContext;
  final RoadmapStudyContext? roadmapContext;

  const StudyRouteExtra({this.examContext, this.roadmapContext});
}

/// Extra data for the /review route.
class ReviewRouteExtra {
  final String? examId;

  const ReviewRouteExtra({this.examId});
}

/// Notifies GoRouter to re-evaluate redirects when [appInitPhaseProvider] changes.
/// Using refreshListenable avoids recreating the GoRouter on every state change.
class _RouterRefreshNotifier extends ChangeNotifier {
  _RouterRefreshNotifier(Ref ref) {
    ref.listen(appInitPhaseProvider, (_, _) => notifyListeners());
  }
}

/// Creates the app's [GoRouter] instance.
///
/// The router is provided via [routerProvider] so that [MaterialApp.router]
/// can consume it and Riverpod-managed state drives redirects.
final routerProvider = Provider<GoRouter>((ref) {
  final refreshNotifier = _RouterRefreshNotifier(ref);

  return GoRouter(
    initialLocation: AppRoutes.splash,
    refreshListenable: refreshNotifier,
    redirect: (context, state) {
      final initPhase = ref.read(appInitPhaseProvider);
      final path = state.uri.path;
      switch (initPhase) {
        case AppInitPhase.splash:
          if (path != AppRoutes.splash) {
            // Store deep link for replay after init completes.
            // Skip system routes — only store real app destinations.
            if (path != AppRoutes.onboarding) {
              ref.read(deferredDeepLinkProvider.notifier).set(path);
            }
            return AppRoutes.splash;
          }
          return null;
        case AppInitPhase.onboarding:
          if (path != AppRoutes.onboarding) {
            // Store deep link for replay after onboarding completes.
            // Skip system routes — only store real app destinations.
            if (path != AppRoutes.splash) {
              ref.read(deferredDeepLinkProvider.notifier).set(path);
            }
            return AppRoutes.onboarding;
          }
          return null;
        case AppInitPhase.ready:
          if (path == AppRoutes.splash || path == AppRoutes.onboarding) {
            // Replay deferred deep link if one was stored
            final deferred = ref.read(deferredDeepLinkProvider.notifier).consume();
            return deferred ?? AppRoutes.home;
          }
          return null;
      }
    },
    errorBuilder: (context, state) => Scaffold(
      backgroundColor: AppTheme.background,
      body: const Center(
        child: Text('Page not found', style: TextStyle(color: Colors.white)),
      ),
    ),
    routes: [
      // -- Entry flow -------------------------------------------------------
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) {
          final container = ProviderScope.containerOf(context);
          // Lazy-read: callback may not be set yet during first frame.
          return SplashPage(onComplete: () {
            container.read(splashCompleteCallbackProvider)?.call();
          });
        },
      ),
      GoRoute(
        path: AppRoutes.onboarding,
        builder: (context, state) {
          final container = ProviderScope.containerOf(context);
          final language = container.read(onboardingLanguageProvider);
          return OnboardingPage(
            language: language,
            onComplete: () {
              container.read(onboardingCompleteCallbackProvider)?.call();
              // Watchdog: if AppInitPhase is still not ready after 10 seconds,
              // force the transition. Catches edge cases where the callback's
              // Future silently fails or hangs (e.g., lock contention after
              // Apple sign-in triggers concurrent CloudSync writes).
              Future.delayed(const Duration(seconds: 10), () {
                final phase = container.read(appInitPhaseProvider);
                if (phase != AppInitPhase.ready) {
                  logger.warning(
                    'Onboarding watchdog fired — forcing AppInitPhase.ready',
                    tag: 'Router',
                  );
                  container.read(appInitPhaseProvider.notifier).set(
                      AppInitPhase.ready);
                }
              });
            },
            onLanguageChanged: (lang) {
              container.read(onboardingLanguageCallbackProvider)?.call(lang);
            },
          );
        },
      ),

      // -- Main app ---------------------------------------------------------
      GoRoute(
        path: AppRoutes.home,
        builder: (_, _) => const HomePage(),
      ),

      // -- Study session (exam or roadmap context) --------------------------
      GoRoute(
        path: AppRoutes.study,
        builder: (context, state) {
          final extra = state.extra is StudyRouteExtra ? state.extra as StudyRouteExtra : null;
          return LearnPage(
            examContext: extra?.examContext,
            roadmapContext: extra?.roadmapContext,
          );
        },
      ),

      // -- SRS Review -------------------------------------------------------
      GoRoute(
        path: AppRoutes.review,
        builder: (context, state) {
          final extra = state.extra is ReviewRouteExtra ? state.extra as ReviewRouteExtra : null;
          return ReviewSessionPage(examId: extra?.examId);
        },
      ),

      // -- Roadmap detail ---------------------------------------------------
      GoRoute(
        path: AppRoutes.roadmap,
        pageBuilder: (context, state) {
          final roadmap = state.extra;
          if (roadmap is! Roadmap) {
            return const CustomTransitionPage(
              child: Scaffold(body: Center(child: Text('Invalid roadmap data'))),
              transitionsBuilder: _fadeTransition,
              transitionDuration: AppTheme.animationNormal,
              reverseTransitionDuration: AppTheme.animationNormal,
            );
          }
          return CustomTransitionPage(
            child: RoadmapDetailPage(roadmap: roadmap),
            transitionsBuilder: _fadeTransition,
            transitionDuration: AppTheme.animationNormal,
            reverseTransitionDuration: AppTheme.animationNormal,
          );
        },
      ),

      // -- Category roadmaps -----------------------------------------------
      GoRoute(
        path: AppRoutes.category,
        pageBuilder: (context, state) {
          final name = state.pathParameters['name'] ?? '';
          return CustomTransitionPage(
            child: CategoryPage(category: name),
            transitionsBuilder: _fadeTransition,
            transitionDuration: AppTheme.animationNormal,
            reverseTransitionDuration: AppTheme.animationNormal,
          );
        },
      ),

      // -- Exam form (full-screen create/edit) --------------------------------
      GoRoute(
        path: AppRoutes.examForm,
        pageBuilder: (context, state) {
          final exam = state.extra is Exam ? state.extra as Exam : null;
          return CustomTransitionPage(
            child: ExamFormPage(existingExam: exam),
            transitionsBuilder: _fadeTransition,
            transitionDuration: AppTheme.animationNormal,
            reverseTransitionDuration: AppTheme.animationNormal,
          );
        },
      ),

      // -- Settings (fade) ---------------------------------------------------
      GoRoute(
        path: AppRoutes.settings,
        pageBuilder: (context, state) {
          return CustomTransitionPage(
            child: const SettingsPage(),
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              return FadeTransition(opacity: animation, child: child);
            },
            transitionDuration: AppTheme.animationFast,
            reverseTransitionDuration: AppTheme.animationFast,
          );
        },
      ),
    ],
  );
});

// -- Custom transitions ---------------------------------------------------

Widget _fadeTransition(
  BuildContext context,
  Animation<double> animation,
  Animation<double> secondaryAnimation,
  Widget child,
) {
  return FadeTransition(
    opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
    child: child,
  );
}
