import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'navigation_bar.dart';
import '../features/coach/application/coach_routes.dart';
import '../features/coach/presentation/coach_screen.dart';
import '../features/coach_memory/presentation/coach_memory_screen.dart';
import '../features/commercial/application/commercial_routes.dart';
import '../features/commercial/presentation/premium_preview_screen.dart';
import '../features/community/application/community_routes.dart';
import '../features/community/presentation/community_screen.dart';
import '../features/me/presentation/me_screen.dart';
import '../features/onboarding/application/onboarding_done_provider.dart';
import '../features/onboarding/presentation/onboarding_screen.dart';
import '../features/progress/application/progress_routes.dart';
import '../features/progress/presentation/photo_timeline_screen.dart';
import '../features/progress/presentation/progress_screen.dart';
import '../features/progress/presentation/skin_routine_screen.dart';
import '../features/scan/application/scan_routes.dart';
import '../features/scan/presentation/saved_scan_screen.dart';
import '../features/scan/presentation/scan_capture_screen.dart';
import '../features/scan/presentation/scan_screen.dart';
import '../features/today/presentation/today_screen.dart';
import '../features/wellbeing/application/wellbeing_routes.dart';
import '../features/wellbeing/presentation/wellbeing_screen.dart';
import '../l10n/app_localizations.dart';

const String onboardingPath = '/onboarding';

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier<int>(0);
  ref.listen(onboardingDoneProvider, (previous, next) => refresh.value++);

  final router = GoRouter(
    initialLocation: '/today',
    refreshListenable: refresh,
    errorBuilder: (context, state) => Scaffold(
      appBar: AppBar(title: Text(AppLocalizations.of(context).pageMissing)),
      body: Center(
        child: TextButton(
          onPressed: () => context.go('/today'),
          child: Text(AppLocalizations.of(context).today),
        ),
      ),
    ),
    redirect: (context, state) {
      final status = ref.read(onboardingDoneProvider).valueOrNull;
      if (status == null) return null;
      final done = status == OnboardingAccess.complete;
      final onOnboarding = state.matchedLocation == onboardingPath;
      if (!done && !onOnboarding) return onboardingPath;
      if (done && onOnboarding) return '/today';
      return null;
    },
    routes: [
      GoRoute(
        path: onboardingPath,
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: faceCapturePath,
        builder: (context, state) => const ScanCaptureScreen(),
      ),
      GoRoute(
        path: coachPath,
        builder: (context, state) => const CoachScreen(),
      ),
      GoRoute(
        path: communityPath,
        builder: (context, state) => const CommunityScreen(),
      ),
      GoRoute(
        path: premiumPreviewPath,
        builder: (context, state) => const PremiumPreviewScreen(),
      ),
      GoRoute(
        path: photoTimelinePath,
        builder: (context, state) => const PhotoTimelineScreen(),
      ),
      GoRoute(
        path: skinRoutinePath,
        builder: (context, state) => const SkinRoutineScreen(),
      ),
      GoRoute(
        path: wellbeingPath,
        builder: (context, state) => const WellbeingScreen(),
      ),
      GoRoute(
        path: faceScanPath,
        name: faceScanRouteName,
        builder: (context, state) => SavedScanScreen(
          key: ValueKey(state.pathParameters[faceScanIdParameter]),
          id: state.pathParameters[faceScanIdParameter]!,
        ),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return Scaffold(
            body: navigationShell,
            bottomNavigationBar: MediaQuery.viewInsetsOf(context).bottom == 0
                ? AppNavigationBar(shell: navigationShell)
                : null,
          );
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/today',
                builder: (context, state) => const TodayScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/scan',
                builder: (context, state) => const ScanScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/progress',
                builder: (context, state) => const ProgressScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/me',
                builder: (context, state) => MeScreen(
                  onOpenMemories: () => context.push('/me/memories'),
                ),
                routes: [
                  GoRoute(
                    path: 'memories',
                    builder: (context, state) => const CoachMemoryScreen(),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  );

  ref.onDispose(() {
    router.dispose();
    refresh.dispose();
  });
  return router;
});
