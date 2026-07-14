import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../screens/home_screen.dart';
import '../screens/job_detail_screen.dart';
import '../screens/profile_screen.dart';
import '../widgets/scaffold_with_nav_bar.dart';
// this file tells us tells us how to navigate between the different screens in the app. It defines the routes and how they are structured, including the navigation bar and the different branches for jobs and profile.
final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>();
final GlobalKey<NavigatorState> _jobsBranchNavigatorKey =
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
        // Branch 0 — Jobs tab.
        StatefulShellBranch(
          navigatorKey: _jobsBranchNavigatorKey,
          routes: [
            GoRoute(
              path: '/jobs',
              builder: (context, state) => const HomeScreen(),
              routes: [
                GoRoute(
                  // Nested under /jobs, inside the jobs branch's own
                  // navigator — per this checkpoint's spec, NOT pinned
                  // to the root navigator.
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
        // Branch 1 — Profile tab.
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