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
