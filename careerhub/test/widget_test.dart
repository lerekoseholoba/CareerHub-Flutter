import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:careerhub/core/prefs_provider.dart';
import 'package:careerhub/main.dart';
import 'package:careerhub/models/job.dart';
import 'package:careerhub/providers/connectivity_provider.dart';
import 'package:careerhub/providers/jobs_notifier.dart';
import 'package:careerhub/widgets/jobs_shimmer.dart';

/// Fake replacement for JobsNotifier used only in this test.
///
/// Note: `_$JobsNotifier` (the generated base class) is library-private
/// to jobs_notifier.dart, so it can't be extended directly from this
/// file. Extending the public `JobsNotifier` class instead — which
/// itself extends `_$JobsNotifier` — achieves the same override target,
/// since jobsNotifierProvider.overrideWith() just needs something
/// assignable to JobsNotifier.
///
/// build() returns a hardcoded list after the same 1.5s delay the
/// original hardcoded provider used, so the loading-state assertions
/// (checking for CircularProgressIndicator before the pump advances)
/// still hold. This hardcoded list is now the test's source of truth —
/// every assertion below matches these four jobs, not anything from
/// the real API or repository.
class _FakeJobsNotifier extends JobsNotifier {
  @override
  Future<List<Job>> build() async {
    await Future.delayed(const Duration(milliseconds: 1500));
    return [
      Job(
        id: '1',
        title: 'Senior Flutter Developer',
        company: 'TechCorp',
        location: 'Cape Town',
        salary: 45000,
        closingDate: null,
        description: 'Build and maintain our Flutter apps.',
        employmentType: 'FullTime',
        isOpen: true,
      ),
      Job(
        id: '2',
        title: 'Junior Data Analyst',
        company: 'DataCo',
        location: 'Johannesburg',
        salary: 22000,
        closingDate: null,
        description: 'Analyze data trends for clients.',
        employmentType: 'Contract',
        isOpen: true,
      ),
      Job.closed(
        id: '3',
        title: 'Marketing Coordinator',
        company: 'BrandCo',
        location: 'Durban',
        salary: 18000,
        closingDate: null,
        description: 'Coordinate marketing campaigns.',
        employmentType: 'FullTime',
      ),
      Job(
        id: '4',
        title: 'Backend Engineer',
        company: 'RemoteCo',
        location: 'Remote',
        salary: 50000,
        closingDate: null,
        description: 'Develop backend services.',
        employmentType: 'FullTime',
        isOpen: true,
      ),
    ];
  }
}

/// Shared override list for both tests below.
///
/// isOfflineProvider is overridden with a fixed `false` because it
/// transitively depends on connectivityStreamProvider, which wraps
/// connectivity_plus's real platform stream
/// (`Connectivity().onConnectivityChanged`). In a plain widget test
/// there's no platform implementation registered to answer that call,
/// so it throws.
///
/// prefsProvider is overridden with an in-memory SharedPreferences
/// instance (via setMockInitialValues, the standard shared_preferences
/// testing pattern) because FilterNotifier.build() calls
/// ref.watch(prefsProvider) synchronously, assuming it's already been
/// overridden with a loaded instance — exactly like main.dart does
/// before runApp(). Without this override it throws, which propagates
/// through filterProvider -> filteredJobsProvider -> _JobList's watch,
/// cascading into a Riverpod ProviderException, a RenderFlex overflow
/// (Flutter's error widget rendering unconstrained once _JobList's real
/// build crashed), and every find.text(...) assertion failing because
/// the job list never actually got to render.
///
/// Async because SharedPreferences.getInstance() is async even against
/// the mock in-memory store — both call sites below must await this.
Future<List<Override>> _testOverrides() async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();

  return [
    jobsProvider.overrideWith(() => _FakeJobsNotifier()),
    isOfflineProvider.overrideWithValue(false),
    prefsProvider.overrideWithValue(prefs),
  ];
}

void main() {
  testWidgets(
    'shows loading, then renders job cards, status badges, filter chips, and nav bar',
    (WidgetTester tester) async {
      // Fix for failure mode 1 (Question 4): CareerHubApp on its own has
      // no ProviderScope — that wrapping only happens inside main()'s
      // runApp() call, which this test never runs. So the test has to
      // recreate that same wrapping itself, or every ref.watch/ref.read
      // call in HomeScreen and its chips throws "No ProviderScope found".
      await tester.pumpWidget(
        ProviderScope(
          overrides: await _testOverrides(),
          child: const CareerHubApp(),
        ),
      );

      // --- Loading phase ---
      // Immediately after the first pump, jobsProvider's simulated
      // delay has not elapsed yet, so the screen must be showing the
      // shimmer placeholder and nothing from the data state.
      // (HomeScreen renders JobsShimmer for the loading state, not a
      // CircularProgressIndicator — this test predated that change.)
      expect(find.byType(JobsShimmer), findsOneWidget);
      expect(find.text('Senior Flutter Developer'), findsNothing);

      // Fix for failure mode 2 (Question 4): advance the fake clock
      // past the 1.5s simulated delay before asserting on data — the
      // assertion has to move to after this extra pump.
      //
      // NOTE: this can't be pumpAndSettle() here, because the screen is
      // still showing an indeterminate CircularProgressIndicator at this
      // point, and that animation never naturally "settles" — calling
      // pumpAndSettle while it's on screen loops until it times out.
      // Instead: jump the fake clock forward in one pump (this doesn't
      // require the animation to settle, it just advances time), then
      // do one plain pump() with no duration to flush the rebuild that
      // the now-completed Future triggers.
      await tester.pump(const Duration(seconds: 2));
      await tester.pump();

      // --- Loading indicator gone ---
      expect(find.byType(JobsShimmer), findsNothing);

      // --- All four job cards render ---
      expect(find.text('Senior Flutter Developer'), findsOneWidget);
      expect(find.text('Junior Data Analyst'), findsOneWidget);
      expect(find.text('Marketing Coordinator'), findsOneWidget);
      expect(find.text('Backend Engineer'), findsOneWidget);

      // --- Status badges render correctly ---
      // 3 open jobs (Senior Flutter Developer, Junior Data Analyst,
      // Backend Engineer) and 1 closed job (Marketing Coordinator).
      expect(find.text('Open'), findsNWidgets(3));
      expect(find.text('Closed'), findsOneWidget);

      // --- Filter chips render correctly ---
      // HomeScreen's _FilterChips._filters list has four entries (All,
      // Remote, Full-time, Contract) — this test predated the Contract
      // chip being added.
      expect(find.byType(FilterChip), findsNWidgets(4));
      expect(find.text('All'), findsOneWidget);
      // find.text('Remote') would be ambiguous here too — the Backend
      // Engineer job card also shows "Remote" as its location — so this
      // targets the FilterChip specifically.
      expect(find.widgetWithText(FilterChip, 'Remote'), findsOneWidget);
      // find.text('Full-time') would be ambiguous here too — three job
      // cards (Senior Flutter Developer, Marketing Coordinator, Backend
      // Engineer) all show "Full-time" as their employment type — so
      // this targets the FilterChip specifically.
      expect(find.widgetWithText(FilterChip, 'Full-time'), findsOneWidget);
      // 'Contract' also appears as the Junior Data Analyst job card's
      // employment type text, so target the FilterChip specifically
      // here too, same reasoning as above.
      expect(find.widgetWithText(FilterChip, 'Contract'), findsOneWidget);

      // --- NavigationBar destinations render correctly ---
      // These labels ("Jobs", "Profile") are new text that didn't exist
      // in the tree before go_router's StatefulShellRoute added the
      // bottom NavigationBar. Checked for collisions against every
      // existing find.text(...) assertion above: the AppBar title is
      // the whole string 'CareerHub Jobs', not the bare word 'Jobs', so
      // find.text matches (which require an exact, whole-string match)
      // don't collide with it, and 'Profile' doesn't appear anywhere
      // else on screen. So both stay findsOneWidget with no existing
      // count needing to change.
      expect(find.byType(NavigationBar), findsOneWidget);
      expect(find.text('Jobs'), findsOneWidget);
      expect(find.text('Profile'), findsOneWidget);
    },
  );

  testWidgets(
    'tapping a filter chip narrows the visible job list',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: await _testOverrides(),
          child: const CareerHubApp(),
        ),
      );
      await tester.pump(const Duration(seconds: 2));
      await tester.pump();

      // Default "All" filter shows the Contract job.
      expect(find.text('Junior Data Analyst'), findsOneWidget);

      // find.text('Remote') is ambiguous here: the Backend Engineer job
      // card also displays "Remote" as its location text, so there are
      // two matching widgets on screen. find.widgetWithText narrows the
      // search to a FilterChip specifically that contains that label.
      await tester.tap(find.widgetWithText(FilterChip, 'Remote'));
      // FilterChip's own selection/ripple animation is finite, so
      // pumpAndSettle is safe here (no indeterminate animation left on
      // screen once data has loaded).
      await tester.pumpAndSettle();

      // Only the remote job remains.
      expect(find.text('Backend Engineer'), findsOneWidget);
      expect(find.text('Junior Data Analyst'), findsNothing);
    },
  );
}