import 'package:bkdash_staff/app/router.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/staff_harness.dart';

/// Cold start from an Android App Link: the platform hands the launch URI to
/// the app as `defaultRouteName`, and the router decides whether it is trusted.
void main() {
  void launchWith(WidgetTester tester, String route) {
    tester.binding.platformDispatcher.defaultRouteNameTestValue = route;
    addTearDown(tester.binding.platformDispatcher.clearDefaultRouteNameTestValue);
  }

  String currentPath(WidgetTester tester) {
    final ProviderContainer container = ProviderScope.containerOf(
      tester.element(find.byType(MaterialApp)),
    );
    return container.read(routerProvider).state.uri.path;
  }

  testWidgets('a trusted App Link opens the order for a signed-in staff user', (tester) async {
    launchWith(tester, 'https://dev.bkdash.example/sales/orders/order-1');
    await pumpStaff(tester, session: staffSession());

    expect(currentPath(tester), '/sales/orders/order-1');
  });

  testWidgets('a trusted App Link survives login for a signed-out staff user', (tester) async {
    launchWith(tester, 'https://dev.bkdash.example/sales/invoices/invoice-1');
    await pumpStaff(tester);

    final ProviderContainer container = ProviderScope.containerOf(
      tester.element(find.byType(MaterialApp)),
    );
    final Uri uri = container.read(routerProvider).state.uri;
    expect(uri.path, '/login');
    expect(uri.queryParameters['from'], '/sales/invoices/invoice-1');
  });

  testWidgets('an App Link on another host starts the app normally', (tester) async {
    launchWith(tester, 'https://evil.example/sales/orders/order-1');
    await pumpStaff(tester, session: staffSession());

    expect(currentPath(tester), '/home');
  });

  testWidgets('a path-only launch route on a trusted path opens its invoice', (tester) async {
    launchWith(tester, '/sales/invoices/invoice-2');
    await pumpStaff(tester, session: staffSession());

    expect(currentPath(tester), '/sales/invoices/invoice-2');
  });
}
