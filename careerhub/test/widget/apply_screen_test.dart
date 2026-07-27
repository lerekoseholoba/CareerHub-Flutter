import 'package:careerhub/models/auth.dart';
import 'package:careerhub/models/job.dart';
import 'package:careerhub/models/user.dart';
import 'package:careerhub/providers/auth_notifier.dart';
import 'package:careerhub/providers/job_providers.dart';
import 'package:careerhub/providers/jobs_notifier.dart';
// NOTE: adjust this import if ApplyScreen lives at a different path in
// your project — this assumes it follows the same lib/screens/
// convention as the rest of the app.
import 'package:careerhub/screens/apply_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

const _testUser = User(
  id: 'user-1',
  email: 'test@example.com',
  displayName: 'Test User',
);

// ApplyScreen never actually reads jobsProvider (there's no job dropdown
// in the current widget), so this fake and its override below have no
// effect on these tests — included only because the assignment
// specifies overriding it.
final _fakeJobs = <Job>[
  Job(
    id: '1',
    title: 'Backend Developer',
    company: 'TechNova',
    location: 'Cape Town',
    salary: 45000,
    closingDate: null,
    description: 'Backend role',
    employmentType: 'FullTime',
    isOpen: true,
  ),
  Job(
    id: '2',
    title: 'Data Analyst',
    company: 'FinCore',
    location: 'Pretoria',
    salary: 32000,
    closingDate: null,
    description: 'Finance data role',
    employmentType: 'Contract',
    isOpen: true,
  ),
];

class _FakeJobsNotifier extends JobsNotifier {
  @override
  Future<List<Job>> build() async => _fakeJobs;
}

/// Bypasses AuthRepository/token/secure-storage entirely and resolves
/// straight to an Authenticated state, so ApplyScreen's
/// `ref.read(authProvider)` sees a known user without any real I/O.
class _FakeAuthNotifier extends AuthNotifier {
  @override
  Future<AuthState> build() async => const Authenticated(user: _testUser);
}

/// Builds the widget tree under test.
///
/// ApplyScreen reads authProvider with `ref.read`, not `ref.watch` (by
/// design — see its own comment: the email doesn't change while the
/// screen is open). That means if authProvider is still AsyncLoading at
/// the moment ApplyScreen.build() runs, it captures '' as the email
/// *permanently* — read doesn't subscribe, so the widget never rebuilds
/// once the real value resolves. To match how this behaves in the real
/// app (where auth has already resolved long before an authenticated-
/// only screen like this is reached), we await authProvider.future on
/// the container *before* the widget is ever built, then hand that
/// already-resolved container to the tree via UncontrolledProviderScope.
Future<Widget> _buildSubject() async {
  final container = ProviderContainer(
    overrides: [
      jobsProvider.overrideWith(() => _FakeJobsNotifier()),
      authProvider.overrideWith(() => _FakeAuthNotifier()),
    ],
  );
  addTearDown(container.dispose);

  await container.read(authProvider.future);

  return UncontrolledProviderScope(
    container: container,
    child: const MaterialApp(
      home: ApplyScreen(jobId: 'job-1'),
    ),
  );
}

/// Locates a FormBuilder field by its `name` property. enterText/tap
/// resolve to the field's underlying EditableText descendant
/// automatically, so it's fine to hand this outer widget straight to
/// tester.enterText.
Finder _fieldByName(String name) {
  return find.byWidgetPredicate(
    (widget) => widget is FormBuilderTextField && widget.name == name,
  );
}

/// Scrolls the submit button into view and taps it. The form is long
/// enough that "Submit application" sits below the default 600px test
/// viewport — tapping it directly misses (Flutter only warns, it
/// doesn't fail), so nothing ever validates. ensureVisible scrolls the
/// SingleChildScrollView until the button's actual render position is
/// back on-screen before tapping.
Future<void> _tapSubmit(WidgetTester tester) async {
  final submitButton = find.text('Submit application');
  await tester.ensureVisible(submitButton);
  await tester.pumpAndSettle();
  await tester.tap(submitButton);
  await tester.pumpAndSettle();
}

/// Heuristic match for a validation error Text, without hardcoding the
/// exact wording of form_builder_validators' messages (which can change
/// between package versions). Requires both words so it doesn't
/// accidentally match the "Portfolio URL (optional)" label itself.
bool _looksLikeUrlError(Widget widget) {
  if (widget is! Text || widget.data == null) return false;
  final text = widget.data!.toLowerCase();
  return text.contains('url') && text.contains('valid');
}

void main() {
  group('ApplyScreen', () {
    testWidgets('pre-populates the email field from the authenticated user',
        (tester) async {
      await tester.pumpWidget(await _buildSubject());
      await tester.pumpAndSettle();

      expect(find.text(_testUser.email), findsOneWidget);
    });

    testWidgets('shows required errors when submitting with empty fields',
        (tester) async {
      await tester.pumpWidget(await _buildSubject());
      await tester.pumpAndSettle();

      await _tapSubmit(tester);

      // Email is pre-filled via authProvider, so it should NOT be among
      // the fields reporting a required error — only full_name,
      // cover_letter, years_experience, and start_date should.
      //
      // form_builder_validators' actual default message for required()
      // is "This field cannot be empty." — it never contains the word
      // "required" itself, so we match on its real wording instead.
      expect(find.textContaining('cannot be empty'), findsWidgets);
    });

    testWidgets('shows a length error when the cover letter is too short',
        (tester) async {
      await tester.pumpWidget(await _buildSubject());
      await tester.pumpAndSettle();

      await tester.ensureVisible(_fieldByName('cover_letter'));
      await tester.enterText(_fieldByName('cover_letter'), 'Too short');
      await _tapSubmit(tester);

      final lengthError = find.byWidgetPredicate(
        (widget) =>
            widget is Text &&
            widget.data != null &&
            (widget.data!.toLowerCase().contains('50') ||
                widget.data!.toLowerCase().contains('length')),
      );
      expect(lengthError, findsWidgets);
    });

    testWidgets('allows the portfolio URL field to be left empty',
        (tester) async {
      await tester.pumpWidget(await _buildSubject());
      await tester.pumpAndSettle();

      // Portfolio URL left untouched — it's optional.
      await _tapSubmit(tester);

      expect(find.byWidgetPredicate(_looksLikeUrlError), findsNothing);
    });

    testWidgets('rejects a portfolio URL that is not a valid URL',
        (tester) async {
      await tester.pumpWidget(await _buildSubject());
      await tester.pumpAndSettle();

      await tester.ensureVisible(_fieldByName('portfolio_url'));
      await tester.enterText(_fieldByName('portfolio_url'), 'not-a-url');
      await _tapSubmit(tester);

      expect(find.byWidgetPredicate(_looksLikeUrlError), findsWidgets);
    });
  });
}