import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'navigation_bar.dart';
import '../features/today/presentation/today_screen.dart';
import '../features/scan/presentation/scan_screen.dart';
import '../features/coach/presentation/coach_screen.dart';
import '../features/progress/presentation/progress_screen.dart';
import '../features/me/presentation/me_screen.dart';

final router = GoRouter(
  initialLocation: '/today',
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) {
        return Scaffold(
          body: navigationShell,
          bottomNavigationBar: AppNavigationBar(
            currentIndex: navigationShell.currentIndex,
          ),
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
              path: '/coach',
              builder: (context, state) => const CoachScreen(),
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
            GoRoute(path: '/me', builder: (context, state) => const MeScreen()),
          ],
        ),
      ],
    ),
  ],
);
