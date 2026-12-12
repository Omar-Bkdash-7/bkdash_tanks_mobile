import 'dart:async';

import 'package:bkdash_customer/app/routes.dart';
import 'package:bkdash_customer/features/cart/domain/cart_line.dart';
import 'package:bkdash_customer/features/catalogue/domain/catalog_item.dart';
import 'package:bkdash_money/bkdash_money.dart';
import 'package:bkdash_testing/bkdash_testing.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../support/app_harness.dart';
import '../../support/fake_me_backend.dart';
import '../../support/memory_cart_store.dart';
import '../catalogue/catalogue_fixture.dart';

void main() {
  testWidgets('a currency with no lines keeps the switch to the other one', (tester) async {
    tester.view.physicalSize = const Size(900, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final CatalogItem usdItem = catalogItem(
      currency: 'USD',
      unitPrice: '1.00',
      tiers: <CatalogTier>[
        CatalogTier(minQty: Quantity.parse('1'), unitPrice: UnitPrice.parse('1.00', 'USD')),
      ],
    );

    await pumpCustomer(
      tester,
      session: signedInSession(),
      cartStore: MemoryCartStore(<String, List<CartLine>>{
        meTestUserId: <CartLine>[CartLine.of(usdItem, Quantity.parse('2'))],
      }),
      responder: (RequestOptions request) async {
        if (request.path == '/v1/me') return jsonResponse(meJson(status: 'ACTIVE'));
        if (request.path == '/v1/me/catalog') {
          return jsonResponse(
            catalogPageJson(catalogPage(items: <CatalogItem>[usdItem], total: 1)),
          );
        }
        return jsonResponse(<String, Object?>{'code': 'not_found'}, statusCode: 404);
      },
    );

    // The configured base currency is SYP and the only line is USD: the cart
    // must not look empty or hide the way back to that line.
    GoRouter.of(tester.element(find.byType(NavigationBar))).go(AppRoutes.cart);
    await tester.pumpAndSettle();

    expect(find.text('No items in this currency.'), findsOneWidget);
    expect(find.text('USD'), findsOneWidget);

    await tester.tap(find.text('USD'));
    await tester.pumpAndSettle();

    expect(find.text('No items in this currency.'), findsNothing);
    expect(find.text('Cement 50 kg'), findsOneWidget);
    expect(find.textContaining(RegExp(r'2\.00.*USD')), findsWidgets);
  });

  testWidgets('a late answer for the previous currency cannot flag the new one', (tester) async {
    tester.view.physicalSize = const Size(900, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final CatalogItem sypItem = catalogItem(name: 'Cement SYP');
    final CatalogItem usdItem = catalogItem(
      currency: 'USD',
      name: 'Cement USD',
      unitPrice: '1.00',
      tiers: <CatalogTier>[
        CatalogTier(minQty: Quantity.parse('1'), unitPrice: UnitPrice.parse('1.00', 'USD')),
      ],
    );

    final Completer<void> sypGate = Completer<void>();
    final Completer<void> usdGate = Completer<void>();
    var holdCatalog = false;

    await pumpCustomer(
      tester,
      session: signedInSession(),
      cartStore: MemoryCartStore(<String, List<CartLine>>{
        meTestUserId: <CartLine>[
          CartLine.of(sypItem, Quantity.parse('1')),
          CartLine.of(usdItem, Quantity.parse('2')),
        ],
      }),
      responder: (RequestOptions request) async {
        if (request.path == '/v1/me') return jsonResponse(meJson(status: 'ACTIVE'));
        if (request.path == '/v1/me/catalog') {
          final String currency = '${request.queryParameters['currency']}';
          if (holdCatalog) {
            if (currency == 'SYP') await sypGate.future;
            if (currency == 'USD') await usdGate.future;
          }
          if (holdCatalog && currency == 'SYP') {
            // 404 is a failure the retry interceptor does not retry, so the
            // test controls exactly when the late answer arrives.
            return jsonResponse(<String, Object?>{'code': 'not_found'}, statusCode: 404);
          }
          return jsonResponse(
            catalogPageJson(
              catalogPage(items: <CatalogItem>[currency == 'USD' ? usdItem : sypItem], total: 1),
            ),
          );
        }
        return jsonResponse(<String, Object?>{'code': 'not_found'}, statusCode: 404);
      },
    );

    // The catalogue screen's own read is done; from here the cart's two reads
    // are held so the switch can overtake the first one.
    holdCatalog = true;
    GoRouter.of(tester.element(find.byType(NavigationBar))).go(AppRoutes.cart);
    await tester.pump();
    await tester.pump();

    await tester.tap(find.text('USD'));
    await tester.pump();

    usdGate.complete();
    await tester.pumpAndSettle();
    expect(find.text('Cement USD'), findsOneWidget);

    // The old SYP read fails after USD is already on screen. It must not paint
    // its failure over the currency the person is now looking at.
    sypGate.complete();
    await tester.pumpAndSettle();
    expect(find.text('Could not refresh.'), findsNothing);
    expect(find.text('Cement USD'), findsOneWidget);
  });
}
