import 'package:bkdash_customer/app/routes.dart';
import 'package:bkdash_customer/features/orders/domain/customer_order.dart';
import 'package:bkdash_customer/features/orders/presentation/order_status_labels.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:bkdash_testing/bkdash_testing.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../support/app_harness.dart';
import '../../support/fake_me_backend.dart';
import '../../support/order_fixture.dart';

void main() {
  testWidgets('every order status has a chip label', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: BkdTheme.light(brand: BkdBrand.customer),
        locale: const Locale('en'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Builder(
          builder: (context) => Scaffold(
            body: Column(
              children: <Widget>[
                for (final status in OrderStatus.values) OrderStatusChip(status: status),
              ],
            ),
          ),
        ),
      ),
    );

    // The seven contract statuses each render their own label; an unknown
    // status from a newer gateway keeps the pending label.
    expect(find.text('Requested'), findsNWidgets(2));
    expect(find.text('Confirmed'), findsOneWidget);
    expect(find.text('Partly invoiced'), findsOneWidget);
    expect(find.text('Invoiced'), findsOneWidget);
    expect(find.text('Rejected'), findsOneWidget);
    expect(find.text('Cancelled'), findsOneWidget);
    expect(find.text('Draft'), findsOneWidget);
  });

  testWidgets('the list shows an order and opens its detail', (tester) async {
    // Tall enough that the whole detail is built, so the last action asserts.
    tester.view.physicalSize = const Size(900, 2200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await pumpCustomer(
      tester,
      session: signedInSession(),
      responder: (RequestOptions request) async {
        if (request.path == '/v1/me') {
          return jsonResponse(meJson(status: 'ACTIVE'));
        }
        if (request.path == '/v1/me/orders' && request.method == 'GET') {
          return jsonResponse(<String, Object?>{
            'orders': <Object?>[orderJson()],
            'total': 1,
            'limit': 20,
            'offset': 0,
          });
        }
        if (request.path == '/v1/me/orders/order-1') {
          return jsonResponse(orderResponseJson());
        }
        return jsonResponse(<String, Object?>{'code': 'not_found'}, statusCode: 404);
      },
    );

    GoRouter.of(tester.element(find.byType(NavigationBar))).go(AppRoutes.orders);
    await tester.pumpAndSettle();

    expect(find.text('SO-0001'), findsOneWidget);
    expect(find.text('1 line'), findsOneWidget);
    expect(find.text('Requested'), findsWidgets);

    await tester.tap(find.byKey(const Key('order_tile_order-1')));
    await tester.pumpAndSettle();

    expect(find.text('Checking stock…'), findsOneWidget);
    expect(find.text('Order date'), findsOneWidget);
  });

  testWidgets('another customer’s order id shows the not-found state', (tester) async {
    await pumpCustomer(
      tester,
      session: signedInSession(),
      responder: (RequestOptions request) async {
        if (request.path == '/v1/me') {
          return jsonResponse(meJson(status: 'ACTIVE'));
        }
        return jsonResponse(<String, Object?>{'code': 'not_found'}, statusCode: 404);
      },
    );

    GoRouter.of(tester.element(find.byType(NavigationBar))).go(AppRoutes.orderFor('someone-else'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('order_not_found')), findsOneWidget);
    expect(find.text('Order not found'), findsOneWidget);
  });
}
