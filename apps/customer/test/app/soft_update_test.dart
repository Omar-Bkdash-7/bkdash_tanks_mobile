import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/app_harness.dart';

/// Audit 2.9: the customer app surfaces the soft update the same way staff
/// does (once in the shell, plus the version line in Settings).
void main() {
  Future<void> openSettings(WidgetTester tester) async {
    await tester.tap(find.text('Account'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('account_settings')));
    await tester.pumpAndSettle();
  }

  testWidgets('a newer build shows a dismissible prompt once per run', (tester) async {
    await pumpCustomer(
      tester,
      session: signedInSession(),
      config: testConfig(minAppVersion: '0.1.0', latestAppVersion: '0.2.0'),
    );

    expect(find.byKey(const Key('update_soft_prompt')), findsOneWidget);
    expect(find.text('Update available'), findsOneWidget);
    expect(find.textContaining('0.2.0'), findsWidgets);

    await tester.tap(find.byKey(const Key('update_soft_later')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('update_soft_prompt')), findsNothing);

    await tester.tap(find.text('Orders'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('update_soft_prompt')), findsNothing);

    await openSettings(tester);
    await tester.scrollUntilVisible(
      find.byKey(const Key('settings_update_available')),
      250,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('Version 0.2.0 is available'), findsOneWidget);
  });

  testWidgets('no prompt when the deployment names no newer build', (tester) async {
    await pumpCustomer(tester, session: signedInSession());

    expect(find.byKey(const Key('update_soft_prompt')), findsNothing);
  });
}
