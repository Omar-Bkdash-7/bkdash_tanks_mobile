import 'dart:convert';

import 'package:bkdash_customer/app/routes.dart';
import 'package:bkdash_customer/features/cart/domain/cart_line.dart';
import 'package:bkdash_customer/features/catalogue/domain/catalog_item.dart';
import 'package:bkdash_customer/features/orders/domain/checkout_rules.dart';
import 'package:bkdash_money/bkdash_money.dart';
import 'package:bkdash_testing/bkdash_testing.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../support/app_harness.dart';
import '../../support/fake_me_backend.dart';
import '../../support/memory_cart_store.dart';
import '../../support/order_fixture.dart';
import '../catalogue/catalogue_fixture.dart';

void main() {
  Future<void> openCheckout(WidgetTester tester, {DioResponder? onOrder}) async {
    tester.view.physicalSize = const Size(900, 2200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await pumpCustomer(
      tester,
      session: signedInSession(),
      cartStore: MemoryCartStore(<String, List<CartLine>>{
        meTestUserId: <CartLine>[CartLine.of(catalogItem(), Quantity.parse('2'))],
      }),
      responder: (RequestOptions request) async {
        if (request.path == '/v1/me') return jsonResponse(meJson(status: 'ACTIVE'));
        if (request.path == '/v1/me/catalog') {
          return jsonResponse(catalogPageJson(catalogPage(items: <CatalogItem>[catalogItem()])));
        }
        if (request.path == '/v1/me/orders' && onOrder != null) return onOrder(request);
        return jsonResponse(<String, Object?>{'code': 'not_found'}, statusCode: 404);
      },
    );

    GoRouter.of(tester.element(find.byType(NavigationBar))).go(AppRoutes.checkout);
    await tester.pumpAndSettle();
  }

  testWidgets('a cart switched to USD checks out in USD with the converted line', (tester) async {
    tester.view.physicalSize = const Size(900, 2200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final CatalogItem sypItem = catalogItem();
    final CatalogItem usdItem = catalogItem(
      currency: 'USD',
      unitPrice: '0.01',
      tiers: <CatalogTier>[
        CatalogTier(minQty: Quantity.parse('1'), unitPrice: UnitPrice.parse('0.01', 'USD')),
      ],
    );
    Map<String, Object?>? submitted;

    await pumpCustomer(
      tester,
      session: signedInSession(),
      cartStore: MemoryCartStore(<String, List<CartLine>>{
        meTestUserId: <CartLine>[CartLine.of(sypItem, Quantity.parse('2'))],
      }),
      responder: (RequestOptions request) async {
        if (request.path == '/v1/me') return jsonResponse(meJson(status: 'ACTIVE'));
        if (request.path == '/v1/me/catalog') {
          final String? currency = request.queryParameters['currency'] as String?;
          return jsonResponse(
            catalogPageJson(
              catalogPage(items: <CatalogItem>[currency == 'USD' ? usdItem : sypItem], total: 1),
            ),
          );
        }
        if (request.path == '/v1/me/orders' && request.method == 'POST') {
          submitted = jsonDecode(request.data as String) as Map<String, Object?>;
          return jsonResponse(<String, Object?>{
            'order': orderJson(currency: 'USD'),
          }, statusCode: 201);
        }
        if (request.path == '/v1/me/orders/order-1') {
          return jsonResponse(<String, Object?>{'order': orderJson(currency: 'USD')});
        }
        return jsonResponse(<String, Object?>{'code': 'not_found'}, statusCode: 404);
      },
    );

    GoRouter.of(tester.element(find.byType(NavigationBar))).go(AppRoutes.cart);
    await tester.pumpAndSettle();
    await tester.tap(find.text('USD'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('cart_checkout')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Review'));
    await tester.pumpAndSettle();

    expect(find.text('Review the order'), findsOneWidget);
    expect(find.text('Cement 50 kg'), findsOneWidget);
    expect(find.textContaining('0.01'), findsWidgets);
    expect(find.textContaining('USD'), findsWidgets);

    await tester.ensureVisible(find.byKey(const Key('checkout_submit')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('checkout_submit')));
    await tester.pumpAndSettle();

    expect(submitted?['currency'], 'USD');
    expect(submitted?['lines'], <Map<String, Object?>>[
      <String, Object?>{'itemId': 'item-1', 'quantity': '2'},
    ]);
  });

  testWidgets('checkout reprices a stored cart that is in the other currency', (tester) async {
    tester.view.physicalSize = const Size(900, 2200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final CatalogItem sypItem = catalogItem();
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
          final String? currency = request.queryParameters['currency'] as String?;
          return jsonResponse(
            catalogPageJson(
              catalogPage(items: <CatalogItem>[currency == 'USD' ? usdItem : sypItem], total: 1),
            ),
          );
        }
        return jsonResponse(<String, Object?>{'code': 'not_found'}, statusCode: 404);
      },
    );

    GoRouter.of(tester.element(find.byType(NavigationBar))).go(AppRoutes.checkout);
    await tester.pumpAndSettle();

    expect(find.text('Your cart is empty'), findsNothing);
    await tester.tap(find.text('Review'));
    await tester.pumpAndSettle();

    expect(find.text('Review the order'), findsOneWidget);
    expect(find.text('Cement 50 kg'), findsOneWidget);
    expect(find.textContaining('100.00'), findsWidgets);
    expect(find.textContaining(RegExp(r'200\.00.*SYP')), findsWidgets);
    expect(find.textContaining('USD'), findsNothing);
  });

  testWidgets('a note that is too long shows its error next to the note', (tester) async {
    await openCheckout(tester);

    // Pickup has no address field, so the note error is the only way to see it.
    await tester.enterText(find.byKey(const Key('checkout_note')), 'x' * 501);
    await tester.tap(find.text('Review'));
    await tester.pumpAndSettle();

    expect(find.text('The text is too long.'), findsOneWidget);
    expect(find.text('Review the order'), findsNothing, reason: 'the form stays open');
  });

  testWidgets('a refused submit keeps the cart and says so', (tester) async {
    await openCheckout(
      tester,
      onOrder: (request) async =>
          jsonResponse(<String, Object?>{'code': 'internal_error'}, statusCode: 500),
    );

    // The reassurance belongs to a refusal, not to the first review.
    expect(find.text('Your cart is unchanged.'), findsNothing);
    await tester.tap(find.text('Review'));
    await tester.pumpAndSettle();
    expect(find.text('Your cart is unchanged.'), findsNothing);

    await tester.ensureVisible(find.byKey(const Key('checkout_submit')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('checkout_submit')));
    await tester.pumpAndSettle();

    expect(find.text('Your cart is unchanged.'), findsOneWidget);
    expect(find.byKey(const Key('checkout_submit')), findsOneWidget);
  });

  testWidgets('on delivery the note error does not land on the address', (tester) async {
    await openCheckout(tester);

    await tester.tap(find.text('Delivery'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('checkout_address')), 'Main street 1');
    await tester.enterText(find.byKey(const Key('checkout_contactName')), 'Ali');
    await tester.enterText(find.byKey(const Key('checkout_contactPhone')), '+963999123456');
    await tester.enterText(find.byKey(const Key('checkout_note')), 'x' * 501);
    await tester.tap(find.text('Review'));
    await tester.pumpAndSettle();

    expect(find.text('The text is too long.'), findsOneWidget);
    expect(find.text('This field is required.'), findsNothing);
    expect(CheckoutRules.maxNoteLength, 500);
  });
}
