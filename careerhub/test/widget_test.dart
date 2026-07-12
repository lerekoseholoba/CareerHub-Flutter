import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:careerhub/main.dart';

void main() {
  testWidgets('shows a loading indicator, then renders job cards',
      (WidgetTester tester) async {
    // CareerHubApp already includes ProviderScope in main.dart, so
    // pumping it directly satisfies the ConsumerWidget contract that
    // HomeScreen and _FilterChipRow now depend on. See README,
    // Assignment-1.3, Question 4 — failure mode 1.
    await tester.pumpWidget(const CareerHubApp());

    // Immediately after the first pump, jobsProvider is still loading
    // (the simulated network delay hasn't elapsed), so the UI should be
    // showing the spinner and no job data yet — asserting this pins
    // down the exact behaviour Question 4 (failure mode 2) predicted.
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Senior Flutter Developer'), findsNothing);

    // Advance the fake clock past the 1.5s simulated delay before
    // asserting on data — this is the fix for failure mode 2.
    await tester.pump(const Duration(seconds: 2));

    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.text('Senior Flutter Developer'), findsOneWidget);
  });

  testWidgets('tapping a filter chip updates the visible job list',
      (WidgetTester tester) async {
    await tester.pumpWidget(const CareerHubApp());
    await tester.pump(const Duration(seconds: 2));

    // Before filtering: the Contract-only "Junior Data Analyst" is
    // visible, since "All" is selected by default.
    expect(find.text('Junior Data Analyst'), findsOneWidget);

    // Tap the "Remote" chip.
    await tester.tap(find.text('Remote'));
    await tester.pump();

    // Only the remote job (Backend Engineer) should remain.
    expect(find.text('Backend Engineer'), findsOneWidget);
    expect(find.text('Junior Data Analyst'), findsNothing);
  });
}