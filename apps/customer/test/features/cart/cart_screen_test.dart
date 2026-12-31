import 'dart:async';

import 'package:bkdash_customer/app/routes.dart';
import 'package:bkdash_customer/features/cart/application/cart_controller.dart';
import 'package:bkdash_customer/features/cart/domain/cart_line.dart';
import 'package:bkdash_customer/features/cart/presentation/cart_screen.dart';
import 'package:bkdash_customer/features/catalogue/domain/catalog_item.dart';
import 'package:bkdash_money/bkdash_money.dart';
import 'package:bkdash_testing/bkdash_testing.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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

  Finder quantityField(String itemId) => find.descendant(
    of: find.byKey(Key('cart_quantity_$itemId')),
    matching: find.byType(TextField),
  );

  String quantityText(WidgetTester tester, String itemId) =>
      tester.widget<TextField>(quantityField(itemId)).controller!.text;

  ProviderContainer cartContainer(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(CartScreen)));

  CatalogItem stockedItem(String available) => catalogItem(
    availability: CatalogAvailability(
      onHand: Quantity.parse(available),
      reserved: Quantity.parse('0'),
      available: Quantity.parse(available),
    ),
  );

  Future<void> pumpCartWithLine(
    WidgetTester tester, {
    required CatalogItem item,
    required Quantity quantity,
    required Future<ResponseBody> Function(RequestOptions request) responder,
  }) async {
    tester.view.physicalSize = const Size(900, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await pumpCustomer(
      tester,
      session: signedInSession(),
      cartStore: MemoryCartStore(<String, List<CartLine>>{
        meTestUserId: <CartLine>[CartLine.of(item, quantity)],
      }),
      responder: responder,
    );
    GoRouter.of(tester.element(find.byType(NavigationBar))).go(AppRoutes.cart);
    await tester.pumpAndSettle();
  }

  testWidgets('typing an over-stock quantity is rejected and the field reverts', (tester) async {
    final CatalogItem item = stockedItem('5');
    await pumpCartWithLine(
      tester,
      item: item,
      quantity: Quantity.parse('2'),
      responder: (RequestOptions request) async {
        if (request.path == '/v1/me') return jsonResponse(meJson(status: 'ACTIVE'));
        if (request.path == '/v1/me/catalog') {
          return jsonResponse(catalogPageJson(catalogPage(items: <CatalogItem>[item], total: 1)));
        }
        return jsonResponse(<String, Object?>{'code': 'not_found'}, statusCode: 404);
      },
    );

    expect(quantityText(tester, item.id), '2');
    await tester.enterText(quantityField(item.id), '9');
    await tester.pump();

    expect(quantityText(tester, item.id), '2');
    expect(
      cartContainer(tester).read(cartControllerProvider).lines.single.quantity.toApiString(),
      '2',
    );
    expect(find.text('The quantity exceeds the available stock.'), findsOneWidget);
  });

  testWidgets('an over-stock line can step down to the available stock', (tester) async {
    final CatalogItem item = stockedItem('5');
    await pumpCartWithLine(
      tester,
      item: item,
      quantity: Quantity.parse('9'),
      responder: (RequestOptions request) async {
        if (request.path == '/v1/me') return jsonResponse(meJson(status: 'ACTIVE'));
        if (request.path == '/v1/me/catalog') {
          return jsonResponse(catalogPageJson(catalogPage(items: <CatalogItem>[item], total: 1)));
        }
        return jsonResponse(<String, Object?>{'code': 'not_found'}, statusCode: 404);
      },
    );

    final CartLine before = cartContainer(tester).read(cartControllerProvider).lines.single;
    expect(before.notice, CartLineNotice.insufficientStock);
    expect(quantityText(tester, item.id), '9');

    await tester.tap(find.byIcon(Icons.remove));
    await tester.pumpAndSettle();

    expect(quantityText(tester, item.id), '5');
    final CartLine after = cartContainer(tester).read(cartControllerProvider).lines.single;
    expect(after.quantity.toApiString(), '5');
    expect(after.notice, isNull);
    expect(after.isOrderable, isTrue);
  });
}
