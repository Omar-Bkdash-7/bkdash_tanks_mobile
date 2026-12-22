import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_customer/app/formatting.dart';
import 'package:bkdash_customer/features/catalogue/data/catalogue_cache.dart';
import 'package:bkdash_customer/features/catalogue/domain/catalog_item.dart';
import 'package:bkdash_data_cache/bkdash_data_cache.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:bkdash_money/bkdash_money.dart';
import 'package:bkdash_testing/bkdash_testing.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/app_harness.dart';
import '../../support/fake_me_backend.dart';
import 'catalogue_fixture.dart';

void main() {
  /// Production renders numbers inside bidi isolates; these tests compare the
  /// plain figure, so they opt out of the invisible marks.
  Override plainNumbers() =>
      moneyFormatterProvider.overrideWithValue(const MoneyFormatter(isolateNumbers: false));

  testWidgets('the catalogue renders prices, availability and paging hints', (tester) async {
    final CatalogItem item = catalogItem(
      availability: CatalogAvailability(
        onHand: Quantity.parse('60'),
        reserved: Quantity.parse('10'),
        available: Quantity.parse('50'),
      ),
    );

    await pumpCustomer(
      tester,
      session: signedInSession(),
      responder: (request) async {
        if (request.path == '/v1/me') {
          return jsonResponse(meJson(status: 'ACTIVE'));
        }
        if (request.path == '/v1/me/catalog') {
          return jsonResponse(catalogPageJson(catalogPage(items: <CatalogItem>[item], total: 1)));
        }
        return jsonResponse(<String, Object?>{'code': 'not_found'}, statusCode: 404);
      },
      overrides: <Override>[plainNumbers()],
    );

    expect(find.text('Cement 50 kg'), findsOneWidget);
    expect(find.text('CEM-50'), findsOneWidget);
    expect(find.text('Available: 50'), findsOneWidget);
    expect(find.text('From 100.00 SYP'), findsOneWidget);
    expect(find.text('Quantity pricing'), findsOneWidget);
  });

  testWidgets('a row shows the item picture when the link is present', (tester) async {
    final CatalogItem item = catalogItem(
      imageKey: 'items/item-1.png',
      imageUrl: 'https://media.example/items/item-1.png',
    );

    await pumpCustomer(
      tester,
      session: signedInSession(),
      responder: (request) async {
        if (request.path == '/v1/me') {
          return jsonResponse(meJson(status: 'ACTIVE'));
        }
        if (request.path == '/v1/me/catalog') {
          return jsonResponse(catalogPageJson(catalogPage(items: <CatalogItem>[item], total: 1)));
        }
        return jsonResponse(<String, Object?>{'code': 'not_found'}, statusCode: 404);
      },
      overrides: <Override>[plainNumbers()],
    );

    expect(find.byKey(const Key('catalogue_item_image_item-1')), findsOneWidget);
  });

  testWidgets('search is sent to the contract and replaces the rows', (tester) async {
    final List<String?> searches = <String?>[];
    final CatalogItem cement = catalogItem(id: 'a', sku: 'A', name: 'Cement');
    final CatalogItem sand = catalogItem(id: 'b', sku: 'B', name: 'Sand');

    await pumpCustomer(
      tester,
      session: signedInSession(),
      responder: (request) async {
        if (request.path == '/v1/me') {
          return jsonResponse(meJson(status: 'ACTIVE'));
        }
        if (request.path == '/v1/me/catalog') {
          final String? search = request.queryParameters['search'] as String?;
          searches.add(search);
          return jsonResponse(
            catalogPageJson(
              catalogPage(items: <CatalogItem>[search == null ? cement : sand], total: 1),
            ),
          );
        }
        return jsonResponse(<String, Object?>{'code': 'not_found'}, statusCode: 404);
      },
      overrides: <Override>[plainNumbers()],
    );

    expect(find.text('Cement'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, 'sand');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();

    expect(searches.last, 'sand');
    expect(find.text('Sand'), findsOneWidget);
    expect(find.text('Cement'), findsNothing);
  });

  testWidgets('a row opens the detail with its tier price and estimate', (tester) async {
    // The detail's estimate sits below the tiers; a tall viewport keeps the
    // assertions about the built screen rather than about scroll physics.
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final CatalogItem item = catalogItem();

    await pumpCustomer(
      tester,
      session: signedInSession(),
      responder: (request) async {
        if (request.path == '/v1/me') {
          return jsonResponse(meJson(status: 'ACTIVE'));
        }
        if (request.path == '/v1/me/catalog') {
          return jsonResponse(catalogPageJson(catalogPage(items: <CatalogItem>[item], total: 1)));
        }
        return jsonResponse(<String, Object?>{'code': 'not_found'}, statusCode: 404);
      },
      overrides: <Override>[plainNumbers()],
    );

    await tester.tap(find.text('Cement 50 kg'));
    await tester.pumpAndSettle();

    expect(find.text('Quantity pricing'), findsOneWidget);
    expect(find.text('Estimated total'), findsOneWidget);
    // Unit price, the first tier row, and the estimate.
    expect(find.text('100.00 SYP'), findsNWidgets(3));
  });

  testWidgets('the currency switch asks the contract for that price list', (tester) async {
    final List<String?> currencies = <String?>[];

    await pumpCustomer(
      tester,
      session: signedInSession(),
      responder: (request) async {
        if (request.path == '/v1/me') {
          return jsonResponse(meJson(status: 'ACTIVE'));
        }
        if (request.path == '/v1/me/catalog') {
          currencies.add(request.queryParameters['currency'] as String?);
          return jsonResponse(catalogPageJson(catalogPage(items: <CatalogItem>[], total: 0)));
        }
        return jsonResponse(<String, Object?>{'code': 'not_found'}, statusCode: 404);
      },
      overrides: <Override>[plainNumbers()],
    );

    await tester.tap(find.text('USD'));
    await tester.pumpAndSettle();

    expect(currencies.last, 'USD');
    expect(find.text('No items yet'), findsOneWidget);
  });

  testWidgets('an offline open shows the saved rows, their stamp and a refresh notice', (
    tester,
  ) async {
    final FixedClock clock = FixedClock(DateTime.utc(2026, 1, 1, 9));
    final BkdCacheDatabase database = openBkdCacheInMemory();
    final CatalogueCache cache = CatalogueCache(
      cache: ReferenceCache(database: database, clock: clock, ownerId: meTestUserId),
    );
    await cache.write('SYP', catalogPage(items: <CatalogItem>[catalogItem()], total: 1));
    clock.advance(const Duration(minutes: 10));

    await pumpCustomer(
      tester,
      session: signedInSession(),
      clock: clock,
      cacheDatabase: database,
      responder: (request) async {
        if (request.path == '/v1/me') {
          return jsonResponse(meJson(status: 'ACTIVE'));
        }
        if (request.path == '/v1/me/catalog') {
          throw DioException.connectionError(requestOptions: request, reason: 'offline');
        }
        return jsonResponse(<String, Object?>{'code': 'not_found'}, statusCode: 404);
      },
      overrides: <Override>[plainNumbers()],
    );

    // The revalidation failure travels the HTTP error path after the cached
    // frame; a few pumps let it land before the assertion.
    for (var attempt = 0; attempt < 20; attempt++) {
      if (find.text('Could not refresh. Showing saved prices.').evaluate().isNotEmpty) break;
      await tester.pump(const Duration(milliseconds: 50));
    }

    expect(find.text('Cement 50 kg'), findsOneWidget);
    expect(find.text('From 100.00 SYP'), findsOneWidget);
    expect(find.textContaining('Updated'), findsOneWidget);
    expect(find.text('Could not refresh. Showing saved prices.'), findsOneWidget);
  });
}
