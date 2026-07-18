// lib/router/app_router.dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../screens/home_screen.dart';
import '../screens/job_detail_screen.dart';
import '../screens/profile_screen.dart';
import '../features/job_applications/screens/applications_screen.dart'; // Part 6 — placeholder path, adjust once that screen exists
import '../widgets/scaffold_with_nav_bar.dart';

final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>();
final GlobalKey<NavigatorState> _jobsBranchNavigatorKey =
    GlobalKey<NavigatorState>();
final GlobalKey<NavigatorState> _applicationsBranchNavigatorKey =
    GlobalKey<NavigatorState>();
final GlobalKey<NavigatorState> _profileBranchNavigatorKey =
    GlobalKey<NavigatorState>();

final GoRouter appRouter = GoRouter(
  navigatorKey: _rootNavigatorKey,
  initialLocation: '/jobs',
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) {
        return ScaffoldWithNavBar(navigationShell: navigationShell);
      },
      branches: [
        // Branch 0 — Jobs tab. Unchanged.
        StatefulShellBranch(
          navigatorKey: _jobsBranchNavigatorKey,
          routes: [
            GoRoute(
              path: '/jobs',
              builder: (context, state) => const HomeScreen(),
              routes: [
                GoRoute(
                  path: ':jobId',
                  builder: (context, state) {
                    final id = state.pathParameters['jobId']!;
                    return JobDetailScreen(jobId: id);
                  },
                ),
              ],
            ),
          ],
        ),
        // Branch 1 — Applications tab (new). Its own navigator key, per
        // 5.2's requirement that switching tabs must not lose the state
        // of other tabs — each branch keeps an independent nav stack.
        StatefulShellBranch(
          navigatorKey: _applicationsBranchNavigatorKey,
          routes: [
            GoRoute(
              path: '/applications',
              builder: (context, state) => const ApplicationsScreen(),
            ),
          ],
        ),
        // Branch 2 — Profile tab. Unchanged except index shift.
        StatefulShellBranch(
          navigatorKey: _profileBranchNavigatorKey,
          routes: [
            GoRoute(
              path: '/profile',
              builder: (context, state) => const ProfileScreen(),
            ),
          ],
        ),
      ],
    ),
  ],
);