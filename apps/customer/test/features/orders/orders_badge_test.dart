import 'package:bkdash_customer/features/orders/application/orders_badge_controller.dart';
import 'package:bkdash_testing/bkdash_testing.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/app_harness.dart';
import '../../support/fake_me_backend.dart';
import '../../support/memory_order_seen_store.dart';
import '../../support/order_fixture.dart';

MemoryOrderSeenStore seenWith(String orderId, String status) {
  return MemoryOrderSeenStore(<String, Map<String, String>>{
    meTestUserId: <String, String>{orderId: status},
  });
}

Finder navBadge(String count) {
  return find.descendant(of: find.byType(NavigationBar), matching: find.text(count));
}

void main() {
  testWidgets('a moved status badges Orders and opening it records what was seen', (tester) async {
    final store = seenWith('order-1', 'REQUESTED');
    final backend = FakeMeBackend(status: 'ACTIVE')
      ..orders = <Object?>[orderJson(status: 'CONFIRMED')];

    await pumpCustomer(tester, session: signedInSession(), backend: backend, orderSeenStore: store);

    expect(navBadge('1'), findsOneWidget, reason: 'the launch check found a moved status');

    await tester.tap(find.text('Orders'));
    await tester.pumpAndSettle();

    expect(find.text('SO-0001'), findsOneWidget);
    expect(find.text('Confirmed'), findsWidgets);
    expect(navBadge('1'), findsNothing, reason: 'the status is now on screen');
    expect(store.stored(meTestUserId), <String, String>{'order-1': 'CONFIRMED'});
  });

  testWidgets('a fresh install has no badge and reads no orders page until Orders opens', (
    tester,
  ) async {
    final store = MemoryOrderSeenStore();
    final backend = FakeMeBackend(status: 'ACTIVE')
      ..orders = <Object?>[orderJson(status: 'CONFIRMED')];

    await pumpCustomer(tester, session: signedInSession(), backend: backend, orderSeenStore: store);

    expect(navBadge('1'), findsNothing);
    expect(
      backend.ordersCalls,
      0,
      reason: 'no status was ever seen, so there is nothing to compare and no call to make',
    );

    await tester.tap(find.text('Orders'));
    await tester.pumpAndSettle();

    expect(backend.ordersCalls, 1);
    expect(store.stored(meTestUserId), <String, String>{'order-1': 'CONFIRMED'});
  });

  testWidgets('an order that is new but never moved does not badge', (tester) async {
    final store = seenWith('order-1', 'REQUESTED');
    final backend = FakeMeBackend(status: 'ACTIVE')
      ..orders = <Object?>[
        orderJson(orderId: 'order-1', orderNo: 'SO-0001', status: 'REQUESTED'),
        orderJson(orderId: 'order-2', orderNo: 'SO-0002', status: 'REQUESTED'),
      ];

    await pumpCustomer(tester, session: signedInSession(), backend: backend, orderSeenStore: store);

    expect(navBadge('1'), findsNothing);
    expect(backend.ordersCalls, 1, reason: 'the check still reads the page it compares');
  });

  testWidgets('a resume check raises the badge after the status moved', (tester) async {
    final store = seenWith('order-1', 'REQUESTED');
    final backend = FakeMeBackend(status: 'ACTIVE')
      ..orders = <Object?>[orderJson(status: 'REQUESTED')];

    await pumpCustomer(tester, session: signedInSession(), backend: backend, orderSeenStore: store);
    expect(navBadge('1'), findsNothing);

    backend.orders = <Object?>[orderJson(status: 'CONFIRMED')];
    final container = ProviderScope.containerOf(tester.element(find.byType(NavigationBar)));
    container.read(ordersBadgeProvider.notifier).refresh().ignore();
    await tester.pumpAndSettle();

    expect(navBadge('1'), findsOneWidget);
  });

  testWidgets('a failed check keeps the badge instead of inventing a clean list', (tester) async {
    final store = seenWith('order-1', 'REQUESTED');
    final backend = FakeMeBackend(status: 'ACTIVE')
      ..orders = <Object?>[orderJson(status: 'CONFIRMED')];
    var failOrders = false;

    await pumpCustomer(
      tester,
      session: signedInSession(),
      backend: backend,
      orderSeenStore: store,
      responder: (RequestOptions request) async {
        if (request.path == '/v1/me/orders' && failOrders) {
          // A 400 is not retried, so the test does not leave a backoff timer
          // behind; the badge only cares that the read failed.
          return jsonResponse(<String, Object?>{
            'code': 'bad_request',
            'message': 'the request failed',
          }, statusCode: 400);
        }
        return backend.responder(request);
      },
    );
    expect(navBadge('1'), findsOneWidget);

    failOrders = true;
    final container = ProviderScope.containerOf(tester.element(find.byType(NavigationBar)));
    container.read(ordersBadgeProvider.notifier).refresh().ignore();
    await tester.pumpAndSettle();

    expect(navBadge('1'), findsOneWidget, reason: 'a failure says nothing about the statuses');
  });

  testWidgets('signing out purges the last-seen statuses', (tester) async {
    final store = seenWith('order-1', 'REQUESTED');
    final backend = FakeMeBackend(status: 'ACTIVE')
      ..orders = <Object?>[orderJson(status: 'CONFIRMED')];

    await pumpCustomer(tester, session: signedInSession(), backend: backend, orderSeenStore: store);
    expect(store.stored(meTestUserId), isNotEmpty);

    await tester.tap(find.text('Account'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('sign_out_confirm')));
    await tester.pumpAndSettle();

    expect(store.stored(meTestUserId), isEmpty);
    expect(find.text('Order from the factory'), findsOneWidget);
  });
}
