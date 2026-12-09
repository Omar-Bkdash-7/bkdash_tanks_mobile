import 'package:bkdash_auth/bkdash_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/staff_harness.dart';

/// Signing out is one destructive action with one confirmation, shared by the
/// Home action and the More tile.
void main() {
  Future<AuthModule> openMore(WidgetTester tester) async {
    final AuthModule module = await pumpStaff(tester, session: staffSession());
    await tester.tap(find.descendant(of: find.byType(NavigationBar), matching: find.text('More')));
    await tester.pumpAndSettle();
    return module;
  }

  testWidgets('a cancelled confirmation keeps the session', (tester) async {
    final AuthModule module = await openMore(tester);

    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();

    expect(find.text('Sign out?'), findsOneWidget);
    expect(find.text('You will need a new email code to sign in again.'), findsOneWidget);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    expect(find.text('Sign out?'), findsNothing);
    expect(module.controller.session, isNotNull);
    expect(find.text('Sign out'), findsOneWidget);
  });

  testWidgets('a confirmed sign-out clears the session and returns to login', (tester) async {
    final AuthModule module = await openMore(tester);

    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('confirm_sign_out')));
    await tester.pumpAndSettle();

    expect(module.controller.session, isNull);
    expect(module.controller.state, isA<SessionSignedOut>());
    expect(find.text('Staff sign in'), findsOneWidget);
  });
}
