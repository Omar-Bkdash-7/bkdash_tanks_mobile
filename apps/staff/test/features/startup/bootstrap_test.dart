import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/staff_harness.dart';

/// The startup chain of design/02: config, then the hard update gate, then the
/// restored session and its `/auth/me` claims. A failure at any step has one
/// screen and one retry, and nothing behind the gate is shown.
void main() {
  Finder inBar(String label) =>
      find.descendant(of: find.byType(NavigationBar), matching: find.text(label));

  testWidgets('a build below the floor stops at the update gate', (tester) async {
    final StaffBackend backend = StaffBackend(session: staffSession());
    await pumpStaff(
      tester,
      session: staffSession(),
      backend: backend,
      systemConfig: staffTestConfig(minAppVersion: '0.2.0', latestAppVersion: '0.3.0'),
    );

    expect(find.text('Update required'), findsOneWidget);
    expect(find.textContaining('0.3.0'), findsOneWidget);
    expect(find.text('Your version: 0.1.0'), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
    expect(find.text('Staff workspace'), findsNothing);

    // The gate is evaluated before the session, so no refresh token was spent
    // and no `/auth/me` was read for a screen the user cannot reach.
    expect(backend.meCalls, 0);
  });

  testWidgets('a config failure shows the startup error, not login', (tester) async {
    await pumpStaff(tester, failConfig: true);

    expect(find.text('The app could not start'), findsOneWidget);
    expect(find.text('Staff sign in'), findsNothing);
    expect(find.byKey(const Key('onboarding_skip')), findsNothing);
  });

  testWidgets('bootstrap adopts the permissions `/auth/me` returns', (tester) async {
    final StaffBackend backend = StaffBackend(
      session: staffSession(permissions: <String>['sales:read']),
      mePermissions: <String>['inventory:read'],
    );
    await pumpStaff(
      tester,
      session: staffSession(permissions: <String>['sales:read']),
      backend: backend,
    );

    // The token claimed sales, the server now grants inventory: the menu is the
    // server's answer before the first screen is usable.
    expect(backend.meCalls, greaterThan(0));
    expect(inBar('Inventory'), findsOneWidget);
    expect(inBar('Sales'), findsNothing);
  });
}
