// C5.1 — the accessibility and RTL audit of the main journey.
//
// The design system already proves its colours meet WCAG AA in both themes
// (`packages/design_system/test/tokens_test.dart`), and every component test
// runs in Arabic at 1.0 and 1.3 (design/06). This file covers what only the
// whole app can show: whether a screen still fits when the phone's text size
// is 1.3× or 2.0×, whether the primary actions carry a label a screen reader
// can read, and whether the direction really is right-to-left in Arabic.
import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_customer/app/routes.dart';
import 'package:bkdash_customer/features/cart/data/cart_store.dart';
import 'package:bkdash_customer/features/cart/domain/cart_line.dart';
import 'package:bkdash_customer/features/catalogue/domain/catalog_item.dart';
import 'package:bkdash_customer/features/preferences/domain/app_preferences.dart';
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
import '../statement/statement_fixture.dart';

/// The two scales design/06 promises: a larger setting and the 2.0× maximum.
const List<double> _scales = <double>[1.3, 2.0];

void main() {
  // The scripts the catalogue, the orders list and the statement read.
  Future<ResponseBody> journey(RequestOptions request) async {
    switch (request.path) {
      case '/v1/me':
        return jsonResponse(meJson(status: 'ACTIVE'));
      case '/v1/me/catalog':
        return jsonResponse(
          catalogPageJson(
            catalogPage(
              items: <CatalogItem>[
                catalogItem(
                  id: 'item-1',
                  sku: 'CEM-50',
                  name: 'Cement 50 kg',
                  availability: CatalogAvailability(
                    onHand: Quantity.parse('60'),
                    reserved: Quantity.parse('10'),
                    available: Quantity.parse('50'),
                  ),
                ),
                catalogItem(
                  id: 'item-4',
                  sku: 'GLV-L',
                  name: 'Work gloves, large',
                  unitPrice: '15.00',
                ),
              ],
              total: 2,
            ),
          ),
        );
      case '/v1/me/orders':
        return jsonResponse(<String, Object?>{
          'orders': <Object?>[orderJson(status: 'CONFIRMED')],
          'total': 1,
          'limit': 20,
          'offset': 0,
        });
      case '/v1/me/statement':
        return jsonResponse(
          statementJson(
            opening: '1000.00',
            closing: '850.50',
            entries: <Map<String, Object?>>[
              statementEntryJson(
                id: 'e-1',
                type: 'INVOICE',
                amount: '250.50',
                businessDate: '2026-01-05',
                note: 'INV-0001',
              ),
              statementEntryJson(
                id: 'e-2',
                type: 'PAYMENT',
                amount: '-400.00',
                businessDate: '2026-01-10',
              ),
            ],
          ),
        );
    }
    return jsonResponse(<String, Object?>{'code': 'not_found'}, statusCode: 404);
  }

  CartStore cartWithLines() => MemoryCartStore(<String, List<CartLine>>{
    meTestUserId: <CartLine>[
      CartLine.of(
        catalogItem(
          availability: CatalogAvailability(
            onHand: Quantity.parse('60'),
            reserved: Quantity.parse('10'),
            available: Quantity.parse('50'),
          ),
        ),
        Quantity.parse('10'),
      ),
      CartLine.of(
        catalogItem(id: 'item-4', sku: 'GLV-L', name: 'Work gloves, large', unitPrice: '15.00'),
        Quantity.parse('2'),
      ),
    ],
  });

  // One case per screen of the main journey. A screen that cannot be reached
  // without a session is pumped signed in; the two public screens are not.
  final List<_JourneyScreen> screens = <_JourneyScreen>[
    const _JourneyScreen('welcome', AppRoutes.welcome),
    const _JourneyScreen('register', AppRoutes.register),
    const _JourneyScreen('login', AppRoutes.login),
    _JourneyScreen('catalogue', AppRoutes.catalogue, signedIn: true, needsData: true),
    _JourneyScreen(
      'catalogue item',
      AppRoutes.catalogueItemFor('CEM-50'),
      signedIn: true,
      needsData: true,
    ),
    _JourneyScreen('orders', AppRoutes.orders, signedIn: true, needsData: true),
    _JourneyScreen('cart', AppRoutes.cart, signedIn: true, needsData: true, cart: true),
    _JourneyScreen('checkout', AppRoutes.checkout, signedIn: true, needsData: true, cart: true),
    _JourneyScreen('statement', AppRoutes.statement, signedIn: true, needsData: true),
    _JourneyScreen('account', AppRoutes.account, signedIn: true, needsData: true),
    _JourneyScreen('delete account', AppRoutes.deleteAccount, signedIn: true, needsData: true),
    _JourneyScreen('settings', AppRoutes.settings, signedIn: true),
  ];

  for (final double scale in _scales) {
    for (final _JourneyScreen screen in screens) {
      testWidgets('${screen.name} fits at $scale× in Arabic', (tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1;
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        addTearDown(tester.view.reset);
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

        await pumpCustomer(
          tester,
          session: screen.signedIn ? signedInSession() : null,
          storedPreferences: const AppPreferences.chosen(language: AppLanguage.ar),
          clock: FixedClock(DateTime.utc(2026, 1, 15, 9)),
          responder: screen.needsData ? journey : null,
          backend: FakeMeBackend(status: screen.signedIn ? 'ACTIVE' : null),
          cartStore: screen.cart ? cartWithLines() : null,
        );

        _go(tester, screen.route);
        await tester.pumpAndSettle();

        // A RenderFlex overflow is reported as an exception, so this is the
        // whole "no clipped text" check for the frame.
        expect(tester.takeException(), isNull);
        expect(find.byType(Scaffold), findsWidgets);
      });
    }
  }

  testWidgets('the catalogue is right-to-left and lets the framework mirror its chevron', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await pumpCustomer(
      tester,
      session: signedInSession(),
      storedPreferences: const AppPreferences.chosen(language: AppLanguage.ar),
      clock: FixedClock(DateTime.utc(2026, 1, 15, 9)),
      responder: journey,
    );
    _go(tester, AppRoutes.catalogue);
    await tester.pumpAndSettle();

    final BuildContext context = tester.element(find.byType(Scaffold).first);
    expect(Directionality.of(context), TextDirection.rtl);

    // C5.1 found the row choosing `chevron_left` for Arabic while the glyph
    // already mirrors, so the row pointed the wrong way. The icon is now the
    // forward one in both directions and the framework turns it.
    expect(Icons.chevron_right.matchTextDirection, isTrue);
    expect(find.byIcon(Icons.chevron_right), findsWidgets);
    expect(find.byIcon(Icons.chevron_left), findsNothing);
  });

  testWidgets('the primary actions of the journey carry semantic labels', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    // The handle is handed back before the body ends: the framework checks for
    // a live handle before a tear-down would run.
    final SemanticsHandle handle = tester.ensureSemantics();

    await pumpCustomer(
      tester,
      session: signedInSession(),
      storedPreferences: const AppPreferences.chosen(language: AppLanguage.en),
      clock: FixedClock(DateTime.utc(2026, 1, 15, 9)),
      responder: journey,
      cartStore: cartWithLines(),
    );
    _go(tester, AppRoutes.catalogue);
    await tester.pumpAndSettle();

    // A row reads as its item, not as its four pieces of text.
    expect(find.bySemanticsLabel('Cement 50 kg'), findsOneWidget);
    // The shell's four destinations are named for the screen reader; Material
    // adds the tab position, so the label is matched, not equalled.
    expect(find.bySemanticsLabel(RegExp('Orders')), findsWidgets);
    expect(find.bySemanticsLabel(RegExp('Statement')), findsWidgets);

    _go(tester, AppRoutes.cart);
    await tester.pumpAndSettle();
    // An icon-only button is unusable without the label its tooltip gives it.
    for (final String label in <String>['Remove', 'Increase quantity']) {
      // Material puts the tooltip in the node's `tooltip` field, which a screen
      // reader reads out; the icon itself has no text of its own.
      final Finder button = find.byTooltip(label);
      expect(button, findsWidgets, reason: 'no tooltip reads "$label"');
      expect(
        tester.getSemantics(button.first).getSemanticsData().tooltip,
        label,
        reason: 'the button announces no "$label"',
      );
    }

    handle.dispose();
  });
}

/// Navigates the mounted app to [route].
void _go(WidgetTester tester, String route) {
  GoRouter.of(tester.element(find.byType(Scaffold).first)).go(route);
}

/// One screen of the audit and what it needs to render.
final class _JourneyScreen {
  const _JourneyScreen(
    this.name,
    this.route, {
    this.signedIn = false,
    this.needsData = false,
    this.cart = false,
  });

  final String name;
  final String route;
  final bool signedIn;
  final bool needsData;
  final bool cart;
}
