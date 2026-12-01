// lib/router/app_router.dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../models/auth.dart';
import '../providers/auth_notifier.dart';
import '../providers/auth_provider.dart';
import '../screens/apply_screen.dart';
import '../screens/home_screen.dart';
import '../screens/job_detail_screen.dart';
import '../screens/login_screen.dart';
import '../screens/profile_screen.dart';
import '../features/job_applications/screens/applications_screen.dart'; // Part 6 — placeholder path, adjust once that screen exists
import '../widgets/scaffold_with_nav_bar.dart';

part 'app_router.g.dart';

// this file tells us how to navigate between the different screens in the
// app. It defines the routes and how they are structured, including the
// navigation bar and the different branches for jobs, applications, and
// profile.
final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>();
final GlobalKey<NavigatorState> _jobsBranchNavigatorKey =
    GlobalKey<NavigatorState>();
final GlobalKey<NavigatorState> _applicationsBranchNavigatorKey =
    GlobalKey<NavigatorState>();
final GlobalKey<NavigatorState> _profileBranchNavigatorKey =
    GlobalKey<NavigatorState>();

const _loginPath = '/login';
const _jobsPath = '/jobs';

@riverpod
GoRouter appRouter(Ref ref) {
  final authStateListenable = ref.watch(authStateListenableProvider);

  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: _jobsPath,
    refreshListenable: authStateListenable,
    redirect: (context, state) {
      final authState = ref.read(authProvider);

      // Still resolving the cold-boot token check — don't redirect yet,
      // or we'd bounce the user to /login before we even know whether
      // they have a valid session.
      if (authState.isLoading) {
        return null;
      }

      final isAuthenticated = authState.value is Authenticated;
      final isOnLogin = state.matchedLocation == _loginPath;

      if (!isAuthenticated && !isOnLogin) {
        return _loginPath;
      }
      if (isAuthenticated && isOnLogin) {
        return _jobsPath;
      }
      return null;
    },
    routes: [
      // Declared outside and at the same level as the shell route, so
      // the login screen renders without the bottom navigation bar.
      GoRoute(
        path: _loginPath,
        builder: (context, state) => const LoginScreen(),
      ),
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
                path: _jobsPath,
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
                    routes: [
                      GoRoute(
                        path: 'apply',
                        builder: (context, state) {
                          final id = state.pathParameters['jobId']!;
                          return ApplyScreen(jobId: id);
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          // Branch 1 — Applications tab (new). Its own navigator key, per
          // the requirement that switching tabs must not lose the state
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
          // Branch 2 — Profile tab.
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
}
