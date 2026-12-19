import 'package:bkdash_api_client/bkdash_api_client.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_staff/app/diagnostics.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/staff_harness.dart';

/// S9.2: session and sign-out, diagnostics export without PII, about/version
/// and the soft update prompt.
void main() {
  Future<void> openSettings(WidgetTester tester) async {
    await tester.tap(find.byIcon(Icons.tune));
    await tester.pumpAndSettle();
  }

  Future<void> scrollTo(WidgetTester tester, Key key) async {
    final Finder target = find.byKey(key);
    await tester.scrollUntilVisible(target, 250, scrollable: find.byType(Scrollable).last);
    await tester.pumpAndSettle();
  }

  group('diagnostics export (S9.2)', () {
    test('the exported report carries build facts and no personal data', () {
      final AppConfig config = staffConfig();
      final SystemConfig systemConfig = staffTestConfig();
      final DiagnosticsReport report = diagnosticsReport(
        config,
        systemConfig: systemConfig,
        generatedAt: DateTime.utc(2026, 12, 17, 9),
        correlationIds: const <String>['corr-1', 'corr-2'],
      );

      final String text = report.toShareText();
      expect(text, contains('App: Bkdash staff $appVersion+$buildNumber'));
      expect(text, contains('Environment: DEV'));
      expect(text, contains('Contract: 9.9.9'));
      expect(text, contains('Support codes: corr-1, corr-2'));
      expect(text, contains('Generated: 2026-12-17T09:00:00.000Z'));

      // Scan for PII and secrets: no e-mail, phone, bearer token or JWT.
      expect(RegExp(r'[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}').hasMatch(text), isFalse);
      expect(RegExp(r'\+\d{7,15}').hasMatch(text), isFalse);
      expect(text.toLowerCase(), isNot(contains('bearer')));
      expect(RegExp(r'eyJ[A-Za-z0-9_-]+\.').hasMatch(text), isFalse);
      expect(text.toLowerCase(), isNot(contains('password')));
      expect(text.toLowerCase(), isNot(contains('refresh')));
    });

    testWidgets('settings opens diagnostics with the support codes and contract', (tester) async {
      await pumpStaff(tester, session: staffSession(permissions: const <String>['sales:read']));
      await openSettings(tester);

      await scrollTo(tester, const Key('settings_diagnostics'));
      await tester.tap(find.byKey(const Key('settings_diagnostics')));
      await tester.pumpAndSettle();

      expect(find.text('App diagnostics'), findsWidgets);
      expect(find.text('Bkdash staff $appVersion+$buildNumber'), findsOneWidget);
      expect(find.text('9.9.9'), findsOneWidget);
      expect(find.text('DEV'), findsOneWidget);
      expect(find.textContaining('@'), findsNothing);
      expect(find.textContaining('eyJ'), findsNothing);
    });
  });

  group('about and session (S9.2)', () {
    testWidgets('settings shows the version, contract and signed-in role', (tester) async {
      await pumpStaff(tester, session: staffSession(permissions: const <String>['sales:read']));
      await openSettings(tester);

      await scrollTo(tester, const Key('settings_about_card'));
      expect(find.text('$appVersion+$buildNumber'), findsOneWidget);
      expect(find.text('9.9.9'), findsOneWidget);
      expect(find.textContaining('Signed in as'), findsOneWidget);
      expect(find.byKey(const Key('settings_sign_out')), findsOneWidget);
    });

    testWidgets('signing out from settings asks first and returns to sign-in', (tester) async {
      await pumpStaff(tester, session: staffSession(permissions: const <String>['sales:read']));
      await openSettings(tester);

      await scrollTo(tester, const Key('settings_sign_out'));
      await tester.tap(find.byKey(const Key('settings_sign_out')));
      await tester.pumpAndSettle();
      expect(find.text('Sign out?'), findsOneWidget);

      await tester.tap(find.byKey(const Key('confirm_sign_out')));
      await tester.pumpAndSettle();

      expect(find.text('Staff sign in'), findsOneWidget);
    });
  });

  group('soft update prompt (S9.2)', () {
    testWidgets('a newer build shows a dismissible prompt once per run', (tester) async {
      await pumpStaff(
        tester,
        session: staffSession(permissions: const <String>['sales:read']),
        systemConfig: staffTestConfig(minAppVersion: '0.1.0', latestAppVersion: '0.2.0'),
      );

      expect(find.byKey(const Key('update_soft_prompt')), findsOneWidget);
      expect(find.text('Update available'), findsOneWidget);
      expect(find.textContaining('0.2.0'), findsWidgets);

      await tester.tap(find.byKey(const Key('update_soft_later')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('update_soft_prompt')), findsNothing);

      // Navigating inside the shell does not raise the same prompt again.
      await tester.tap(
        find.descendant(of: find.byType(NavigationBar), matching: find.text('More')),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('update_soft_prompt')), findsNothing);

      // Settings keeps showing the available version in About.
      await tester.tap(find.byIcon(Icons.tune));
      await tester.pumpAndSettle();
      await scrollTo(tester, const Key('settings_update_available'));
      expect(find.textContaining('Version 0.2.0 is available'), findsOneWidget);
    });

    testWidgets('no prompt when the deployment names no newer build', (tester) async {
      await pumpStaff(tester, session: staffSession(permissions: const <String>['sales:read']));

      expect(find.byKey(const Key('update_soft_prompt')), findsNothing);
    });
  });
}
