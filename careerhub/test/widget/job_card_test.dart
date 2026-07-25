import 'package:careerhub/models/job.dart';
import 'package:careerhub/widgets/job_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Wraps [JobCard] in a MaterialApp + Scaffold. MaterialApp is required
/// even for this simple, provider-free widget because JobCard reads
/// Theme.of(context) for text styles/colors and uses Icon/Text widgets
/// that expect a Directionality and MediaQuery ancestor — none of which
/// exist without a MaterialApp around them.
Widget _buildTestable(Job job) {
  return MaterialApp(
    home: Scaffold(
      body: JobCard(job: job),
    ),
  );
}

// Two fixtures with deliberately different values in every field the
// tests assert on (title, company, employmentType), so a test that
// passes only because JobCard rendered a hardcoded string would fail
// when checked against the second fixture.
final _jobA = Job(
  id: '1',
  title: 'Backend Developer',
  company: 'TechNova',
  location: 'Cape Town',
  salary: 45000,
  closingDate: null,
  description: 'Build and maintain backend services.',
  employmentType: 'FullTime',
  isOpen: true,
);

final _jobB = Job(
  id: '2',
  title: 'Data Analyst',
  company: 'FinCore',
  location: 'Pretoria',
  salary: 32000,
  closingDate: null,
  description: 'Analyze financial data sets.',
  employmentType: 'Contract',
  // Deliberately false (vs _jobA's true) so JobStatusBadge's rendered
  // label ('Open' vs 'Closed') can be checked against real fixture
  // data, not just always showing the same value regardless of input.
  isOpen: false,
);

void main() {
  group('JobCard', () {
    testWidgets('shows the title, company, and type from the job data',
        (tester) async {
      await tester.pumpWidget(_buildTestable(_jobA));

      expect(find.text(_jobA.title), findsOneWidget);
      expect(find.text(_jobA.company), findsOneWidget);
      expect(find.text(_jobA.employmentType), findsOneWidget);
    });

    testWidgets('renders a different job\'s values, not hardcoded strings',
        (tester) async {
      await tester.pumpWidget(_buildTestable(_jobB));

      // Confirms the card isn't just always showing _jobA's title —
      // it must actually be reading from whatever Job it was given.
      expect(find.text(_jobA.title), findsNothing);
      expect(find.text(_jobB.title), findsOneWidget);
    });

    testWidgets('employment type tag reflects the job\'s actual type',
        (tester) async {
      await tester.pumpWidget(_buildTestable(_jobA));
      expect(find.text('FullTime'), findsOneWidget);
      expect(find.text('Contract'), findsNothing);

      await tester.pumpWidget(_buildTestable(_jobB));
      expect(find.text('Contract'), findsOneWidget);
      expect(find.text('FullTime'), findsNothing);
    });

    testWidgets('status chip reflects the job\'s open/closed state',
        (tester) async {
      // _jobA.isOpen is true -> badge should read 'Open', not 'Closed'.
      await tester.pumpWidget(_buildTestable(_jobA));
      expect(find.text('Open'), findsOneWidget);
      expect(find.text('Closed'), findsNothing);

      // _jobB.isOpen is false -> badge should read 'Closed', not 'Open'.
      await tester.pumpWidget(_buildTestable(_jobB));
      expect(find.text('Closed'), findsOneWidget);
      expect(find.text('Open'), findsNothing);
    });
  });
}