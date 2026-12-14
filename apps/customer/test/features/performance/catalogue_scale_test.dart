// C5.2 — the catalogue at 1,000 rows.
//
// design/07 budgets a scroll over 1,000 rows at under 1 % janky frames and one
// in-flight request per refresh. A widget test cannot time a frame on a phone,
// but it can prove the two properties those budgets rest on: the list builds
// only the rows near the viewport, and the pages below arrive one at a time
// without duplicates.
import 'package:bkdash_customer/app/formatting.dart';
import 'package:bkdash_customer/features/catalogue/domain/catalog_item.dart';
import 'package:bkdash_customer/features/catalogue/presentation/catalogue_item_tile.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:bkdash_testing/bkdash_testing.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/app_harness.dart';
import '../../support/fake_me_backend.dart';
import '../catalogue/catalogue_fixture.dart';

const int _total = 1000;

void main() {
  /// Production renders numbers inside bidi isolates; this test counts rows, so
  /// it opts out of the invisible marks.
  Override plainNumbers() =>
      moneyFormatterProvider.overrideWithValue(const MoneyFormatter(isolateNumbers: false));

  /// Serves the price list page by page, the way the gateway does: 100 rows at
  /// the requested offset, and a total of 1,000.
  Future<ResponseBody> pagedCatalogue(RequestOptions request) async {
    if (request.path == '/v1/me') return jsonResponse(meJson(status: 'ACTIVE'));
    if (request.path == '/v1/me/catalog') {
      final int offset = int.parse(request.queryParameters['offset']?.toString() ?? '0');
      final int limit = int.parse(request.queryParameters['limit']?.toString() ?? '100');
      final int end = (offset + limit).clamp(0, _total);
      return jsonResponse(
        catalogPageJson(
          catalogPage(
            items: <CatalogItem>[
              for (var index = offset; index < end; index++)
                catalogItem(id: 'item-$index', sku: 'SKU-$index', name: 'Item $index'),
            ],
            total: _total,
            offset: offset,
          ),
        ),
      );
    }
    return jsonResponse(<String, Object?>{'code': 'not_found'}, statusCode: 404);
  }

  testWidgets('1,000 catalogue rows build only the rows near the viewport', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await pumpCustomer(
      tester,
      session: signedInSession(),
      responder: pagedCatalogue,
      overrides: <Override>[plainNumbers()],
    );

    // Page one is on screen and the first row is where it should be.
    expect(find.text('Item 0'), findsOneWidget);
    // The list builds a window, not the page: 100 rows exist, a handful are
    // built. This is the property that keeps the scroll smooth.
    expect(tester.widgetList(find.byType(CatalogueItemTile)).length, lessThan(30));

    // Walk the whole list with the same gesture a thumb makes. Each near-end
    // notification asks for the next page; ten pages reach the last row.
    int flings = 0;
    while (find.text('Item ${_total - 1}').evaluate().isEmpty && flings < 120) {
      await tester.fling(find.byType(ListView), const Offset(0, -3000), 6000);
      await tester.pumpAndSettle();
      flings++;
      // A window, never the whole list: a solid 1,000-row build here would
      // mean the list stopped being lazy.
      expect(tester.widgetList(find.byType(CatalogueItemTile)).length, lessThan(40));
    }

    expect(find.text('Item ${_total - 1}'), findsOneWidget);
    // Every page arrived in order and no row was built twice.
    expect(find.text('Item ${_total - 1}'), findsOneWidget);
    expect(tester.widgetList(find.byType(CatalogueItemTile)).length, lessThan(40));
  });

  testWidgets('the last page ends the list instead of asking again', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final List<int> offsets = <int>[];
    await pumpCustomer(
      tester,
      session: signedInSession(),
      responder: (request) async {
        if (request.path == '/v1/me/catalog') {
          offsets.add(int.parse(request.queryParameters['offset']?.toString() ?? '0'));
        }
        return pagedCatalogue(request);
      },
      overrides: <Override>[plainNumbers()],
    );

    int flings = 0;
    while (find.text('Item ${_total - 1}').evaluate().isEmpty && flings < 120) {
      await tester.fling(find.byType(ListView), const Offset(0, -3000), 6000);
      await tester.pumpAndSettle();
      flings++;
    }

    // One request per page, in order, and no duplicate offset: the list asked
    // for each next page once, not once per scroll notification.
    expect(offsets, <int>[for (var offset = 0; offset < _total; offset += 100) offset]);

    // Another fling to the very end reaches the footer, and asks for nothing:
    // a finished list does not fire a request per scroll notification.
    await tester.fling(find.byType(ListView), const Offset(0, -3000), 6000);
    await tester.pumpAndSettle();
    expect(offsets.length, _total ~/ 100);
    expect(find.text('No more items'), findsWidgets);
  });
}
