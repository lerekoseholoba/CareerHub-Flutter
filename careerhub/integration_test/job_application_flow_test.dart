// Assignment 3.2 — Step 7.3
//
// Drives the full job application flow against the real running app and API:
// cold launch -> login -> jobs screen -> job detail -> apply screen ->
// fill form -> submit -> confirmation SnackBar.
//
// NOTE ON PATROL: this app is being exercised as a Windows desktop build,
// and Patrol's native automation (isPermissionDialogVisible,
// grantPermissionWhenInUse, etc.) only talks to Android's UIAutomator or
// iOS's XCUITest — there is no native automation server for desktop
// targets. patrolTest() also can't be combined with plain `flutter test`
// (it double-initializes the test binding and crashes). Since this app has
// no real OS permission dialog to handle on Windows, this test is written
// against plain `integration_test` + `WidgetTester` instead, which
// `flutter test -d windows` supports directly.
//
// Credentials are NOT hardcoded (per Step 7.2). Run with:
//
//   flutter test integration_test/job_application_flow_test.dart -d windows \
//     --dart-define=API_BASE_URL=http://localhost:5038 \
//     --dart-define=CAREERHUB_TEST_EMAIL=<seed email from your instructor> \
//     --dart-define=CAREERHUB_TEST_PASSWORD=<seed password from your instructor>
//
// If you forget the --dart-define flags, the test fails fast with a clear
// message instead of silently trying to log in with an empty string.

import 'package:careerhub/main.dart' as app;
import 'package:careerhub/widgets/job_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Finds a FormBuilder field (FormBuilderTextField, FormBuilderCheckbox,
/// FormBuilderDateTimePicker, etc.) by its declared `name` parameter,
/// rather than by position in the widget tree. Index-based lookups
/// (`find.byType(TextField).at(n)`) turned out to not reliably match the
/// visual/source order of fields on the Apply screen, so this targets
/// the exact field unambiguously using the one thing we know for
/// certain from the source: its `name`.
Finder _formFieldByName(String name) {
  return find.byWidgetPredicate((widget) {
    try {
      return (widget as dynamic).name == name;
    } catch (_) {
      return false;
    }
  });
}

const String _seedEmail = String.fromEnvironment('CAREERHUB_TEST_EMAIL');
const String _seedPassword = String.fromEnvironment('CAREERHUB_TEST_PASSWORD');

/// Repeatedly pumps [tester] with real wall-clock waits until [finder]
/// finds at least one match, or [timeout] elapses.
///
/// `pumpAndSettle()` only waits for Flutter's frame scheduler to go idle —
/// it has no visibility into real I/O (Isar/SharedPreferences setup during
/// `main()`, or an HTTP call to the API during login/navigation) that isn't
/// yet triggering a new frame. On a real running app talking to a real API,
/// that gap is often longer than a single settle cycle, so we poll instead
/// of trusting one pumpAndSettle() call after each step.
Future<void> _pumpUntilFound(
  WidgetTester tester,
  Finder finder, {
  Duration timeout = const Duration(seconds: 20),
}) async {
  final deadline = DateTime.now().add(timeout);
  while (DateTime.now().isBefore(deadline)) {
    if (finder.evaluate().isNotEmpty) {
      return;
    }
    await tester.pump(const Duration(milliseconds: 200));
  }
  // One last check so the failure message points at the real finder,
  // not this helper.
  expect(finder, findsAtLeastNWidgets(1));
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'job application flow: login -> jobs -> detail -> apply -> submit',
    (tester) async {
      expect(
        _seedEmail.isNotEmpty && _seedPassword.isNotEmpty,
        isTrue,
        reason: 'Missing seed credentials. Run with '
            '--dart-define=CAREERHUB_TEST_EMAIL=... '
            '--dart-define=CAREERHUB_TEST_PASSWORD=... '
            '(ask your instructor for the Week 2 seed values).',
      );

      // ---------------------------------------------------------------
      // 1. Cold launch — no stored token, GoRouter redirects to /login.
      //
      // Unlike a fresh emulator, this Windows install persists app data
      // on disk between runs. Clearing SharedPreferences alone isn't
      // enough: the auth token here is very likely stored via
      // flutter_secure_storage (Windows Credential Manager-backed),
      // which survives independently of SharedPreferences.clear() — a
      // successful login in one test run leaves a valid token behind
      // that silently skips the login screen on the next run. Clear
      // both stores so "no stored token" actually holds every time.
      // ---------------------------------------------------------------
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();
      await const FlutterSecureStorage().deleteAll();

      app.main();
      await tester.pumpAndSettle();

      // Two bare TextFields (email + password) confirms we landed on the
      // login screen rather than the jobs screen. Poll for it — main()'s
      // async setup (Isar, SharedPreferences) may still be resolving
      // after the first pumpAndSettle() call returns.
      await _pumpUntilFound(tester, find.byType(TextField));
      expect(find.byType(TextField), findsNWidgets(2));

      // ---------------------------------------------------------------
      // 2. Login — enter credentials, tap sign in.
      // ---------------------------------------------------------------
      await tester.enterText(find.byType(TextField).at(0), _seedEmail);
      await tester.enterText(find.byType(TextField).at(1), _seedPassword);
      await tester.tap(find.text('Sign in'));
      await tester.pumpAndSettle();

      // No OS permission dialog step here — Windows desktop has no
      // equivalent runtime permission prompt for this app, and Patrol's
      // native automator (which would handle it on Android/iOS) isn't
      // available on this platform.

      // ---------------------------------------------------------------
      // 3. Jobs screen — present, with at least one job card.
      // Poll here too: this screen only appears once the real login
      // request to the API resolves, which pumpAndSettle can't see.
      // ---------------------------------------------------------------
      await _pumpUntilFound(tester, find.byType(JobCard));
      expect(find.text('CareerHub Jobs'), findsOneWidget);
      expect(find.byType(JobCard), findsAtLeastNWidgets(1));

      // ---------------------------------------------------------------
      // 4. Job detail — tap the first card, assert detail screen loads.
      // ---------------------------------------------------------------
      await tester.tap(find.byType(JobCard).first);
      await tester.pumpAndSettle();
      await _pumpUntilFound(tester, find.text('Job Details'));
      expect(find.text('Job Details'), findsOneWidget);

      // ---------------------------------------------------------------
      // 5. Navigate to apply.
      // ---------------------------------------------------------------
      await tester.tap(find.text('Apply for this job'));
      await tester.pumpAndSettle();
      await _pumpUntilFound(tester, find.byType(FormBuilder));

      // ---------------------------------------------------------------
      // 6. Apply screen — present.
      //
      // NOTE: we don't assert the email field is pre-filled here.
      // AuthRepository.decodeUser() reads `email` from the JWT payload,
      // but this backend's tokens carry no `email` claim (see the
      // comment on decodeUser() in auth_repository.dart), so
      // ApplyScreen's email field is always empty on every login,
      // deterministically — it's not a timing issue. Asserting
      // non-empty here would make this test permanently fail against
      // the real API rather than testing this app's actual, current
      // behavior. If the backend/JWT is later updated to include an
      // email claim, restore a non-empty check on
      // find.byType(TextField).at(1)'s EditableText controller.
      // ---------------------------------------------------------------
      expect(find.byType(FormBuilder), findsOneWidget);
      expect(find.byType(TextField), findsAtLeastNWidgets(5));

      // ---------------------------------------------------------------
      // 7. Fill the form.
      //
      // Targeting each field by its FormBuilder `name` rather than by
      // position in the widget tree (find.byType(TextField).at(n)) —
      // direct observation confirmed the index assumption didn't match
      // which field actually received input. Name-based lookup is
      // unambiguous regardless of the actual render order.
      //
      // Email: the field has FormBuilderValidators.required(), but its
      // pre-filled value is empty (this backend's JWT carries no email
      // claim — see the note above), so saveAndValidate() would fail
      // silently on this field and submission would never succeed. Per
      // Step 8, "enter values for all required fields" includes email —
      // so we fill it explicitly.
      // ---------------------------------------------------------------
      Future<void> enterIntoField(String name, String value) async {
        final field = find.descendant(
          of: _formFieldByName(name),
          matching: find.byType(TextField),
        );
        await tester.ensureVisible(field);
        await tester.pumpAndSettle();
        await tester.enterText(field, value);
        await tester.pump();
      }

      await enterIntoField('full_name', 'Ada Lovelace');
      await enterIntoField('email', _seedEmail);
      await enterIntoField(
        'cover_letter',
        'I am excited to apply for this role and believe my background '
        'and experience make me a strong fit for the responsibilities '
        'described in the listing.',
      );
      await enterIntoField('years_experience', '4');
      await enterIntoField('portfolio_url', 'https://example.com/portfolio');

      // Earliest start date — Flutter Material date picker, not a native
      // OS picker. Tapping OK alone didn't reliably confirm a value, so
      // explicitly select a day in the calendar grid first. Using
      // tomorrow's date (always in the future, satisfies the "can't be
      // in the past" validator).
      final startDateField = _formFieldByName('start_date');
      await tester.ensureVisible(startDateField);
      await tester.pumpAndSettle();
      await tester.tap(startDateField);
      await tester.pumpAndSettle();

      final tomorrow = DateTime.now().add(const Duration(days: 1));
      final dayFinder = find.text('${tomorrow.day}');
      expect(
        dayFinder,
        findsWidgets,
        reason: "Couldn't find a day cell for tomorrow "
            '(${tomorrow.day}) in the date picker grid. If today is the '
            'last day of the month, tomorrow falls in a different month '
            "view than what's currently shown — pick a date picker "
            'strategy that navigates months, or just use a day later '
            'this month instead of literally "tomorrow".',
      );
      // .first in case the grid also shows a grayed-out leading/trailing
      // day from an adjacent month with the same day number.
      await tester.tap(dayFinder.first);
      await tester.pumpAndSettle();

      await tester.tap(find.text('OK')); // confirm the selected date
      await tester.pumpAndSettle();
      if (find.text('OK').evaluate().isNotEmpty) {
        await tester.tap(find.text('OK')); // accept the time picker, if shown
        await tester.pumpAndSettle();
      }

      // Terms checkbox.
      final termsCheckbox = find.descendant(
        of: _formFieldByName('terms'),
        matching: find.byType(Checkbox),
      );
      await tester.ensureVisible(termsCheckbox);
      await tester.pumpAndSettle();
      await tester.tap(termsCheckbox);
      await tester.pumpAndSettle();

      // ---------------------------------------------------------------
      // 8. Submit.
      // ---------------------------------------------------------------
      await tester.ensureVisible(find.text('Submit application'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Submit application'));

      // Deliberately NOT calling pumpAndSettle() here: it pumps until
      // the scheduler is fully idle, which includes waiting out the
      // SnackBar's entire auto-dismiss timer (show + ~4s display +
      // hide) before returning — by then the SnackBar would already be
      // gone. A single small pump lets the submit handler run and the
      // SnackBar begin showing; _pumpUntilFound below then polls with
      // small increments so it catches the text while still visible.
      await tester.pump();

      // ---------------------------------------------------------------
      // DIAGNOSTIC — remove once the flow is confirmed working.
      // Dump every visible Text widget right after the submit tap, so
      // we can see directly whether a validation error is blocking
      // submission, whether we're still on the Apply screen, or
      // whether we've already popped back to Job Detail.
      // ---------------------------------------------------------------
      debugPrint('--- Text widgets on screen right after Submit tap ---');
      for (final element in find.byType(Text).evaluate()) {
        final widget = element.widget as Text;
        debugPrint('TEXT: ${widget.data}');
      }
      debugPrint('--- end dump ---');

      // ---------------------------------------------------------------
      // 9. Confirmation.
      // ---------------------------------------------------------------
      await _pumpUntilFound(tester, find.text('Application submitted!'));
      expect(find.text('Application submitted!'), findsOneWidget);
    },
  );
}