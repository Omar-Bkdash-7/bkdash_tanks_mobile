import 'package:bkdash_customer/app/router.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/app_harness.dart';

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

  testWidgets('a trusted App Link opens the order for a signed-in customer', (tester) async {
    launchWith(tester, 'https://dev.bkdash.example/order/order-1');
    await pumpCustomer(tester, session: signedInSession());

    expect(currentPath(tester), '/order/order-1');
  });

  testWidgets('a trusted App Link survives login for a signed-out visitor', (tester) async {
    launchWith(tester, 'https://dev.bkdash.example/order/order-1');
    await pumpCustomer(tester);

    final ProviderContainer container = ProviderScope.containerOf(
      tester.element(find.byType(MaterialApp)),
    );
    final Uri uri = container.read(routerProvider).state.uri;
    expect(uri.path, '/welcome');
    expect(uri.queryParameters['from'], '/order/order-1');
  });

  testWidgets('an App Link on another host starts the app normally', (tester) async {
    launchWith(tester, 'https://evil.example/order/order-1');
    await pumpCustomer(tester, session: signedInSession());

    expect(currentPath(tester), '/catalogue');
  });

  testWidgets('a path-only launch route on a trusted path opens its order', (tester) async {
    launchWith(tester, '/order/order-2');
    await pumpCustomer(tester, session: signedInSession());

    expect(currentPath(tester), '/order/order-2');
  });
}
