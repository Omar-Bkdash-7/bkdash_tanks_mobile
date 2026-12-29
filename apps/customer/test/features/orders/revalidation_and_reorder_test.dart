import 'package:bkdash_api_client/bkdash_api_client.dart';
import 'package:bkdash_customer/features/cart/application/cart_revalidation.dart';
import 'package:bkdash_customer/features/cart/domain/cart_line.dart';
import 'package:bkdash_customer/features/catalogue/data/catalog_repository.dart';
import 'package:bkdash_customer/features/catalogue/domain/catalog_item.dart';
import 'package:bkdash_customer/features/orders/application/reorder_service.dart';
import 'package:bkdash_customer/features/orders/domain/customer_order.dart';
import 'package:bkdash_money/bkdash_money.dart';
import 'package:bkdash_testing/bkdash_testing.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import '../catalogue/catalogue_fixture.dart';

void main() {
  late MockDioAdapter adapter;

  CatalogRepository repositoryWith(List<CatalogItem> items) {
    adapter = MockDioAdapter(
      (request) async =>
          jsonResponse(catalogPageJson(catalogPage(items: items, total: items.length))),
    );
    final Dio dio = Dio(BaseOptions(baseUrl: 'https://api.test'))..httpClientAdapter = adapter;
    return CatalogRepository(MeClient(dio));
  }

  group('cart revalidation', () {
    test('flags a moved price with the previous one and keeps the line', () async {
      final CartLine line = CartLine.of(catalogItem(), Quantity.parse('2'));
      final CatalogRepository repository = repositoryWith(<CatalogItem>[
        catalogItem(
          unitPrice: '110.00',
          tiers: <CatalogTier>[
            CatalogTier(minQty: Quantity.parse('1'), unitPrice: UnitPrice.parse('110.00', 'SYP')),
          ],
        ),
      ]);

      final CartRevalidation result = await CartRevalidator(repository)
          .revalidate(currency: 'SYP', lines: <CartLine>[line]);

      final CartLine updated = result.lines.single;
      expect(updated.notice, CartLineNotice.priceChanged);
      expect(updated.previousUnitPrice?.toApiString(), '100.000000');
      expect(updated.unitPrice.toApiString(), '110.000000');
      expect(updated.quantity.toApiString(), '2');
    });

    test('marks a line whose item left the price list as unavailable', () async {
      final CartLine line = CartLine.of(catalogItem(), Quantity.parse('1'));
      final CatalogRepository repository = repositoryWith(<CatalogItem>[
        catalogItem(id: 'another-item', sku: 'OTHER'),
      ]);

      final CartRevalidation result = await CartRevalidator(repository)
          .revalidate(currency: 'SYP', lines: <CartLine>[line]);

      expect(result.lines.single.notice, CartLineNotice.unavailable);
      expect(result.changed, hasLength(1));
    });

    test('marks a priced line with no stock, without dropping it', () async {
      final CartLine line = CartLine.of(catalogItem(), Quantity.parse('1'));
      final CatalogRepository repository = repositoryWith(<CatalogItem>[
        catalogItem(
          availability: CatalogAvailability(
            onHand: Quantity.parse('0'),
            reserved: Quantity.parse('0'),
            available: Quantity.parse('0'),
          ),
        ),
      ]);

      final CartRevalidation result = await CartRevalidator(repository)
          .revalidate(currency: 'SYP', lines: <CartLine>[line]);

      expect(result.lines.single.notice, CartLineNotice.outOfStock);
      expect(result.lines, hasLength(1));
    });

    test(
      'a fallback row in another currency marks the line unavailable instead of throwing',
      () async {
        final CartLine line = CartLine.of(
          catalogItem(currency: 'USD', unitPrice: '1.00'),
          Quantity.parse('2'),
        );
        // The server fell back to SYP for this item because USD has no row.
        final CatalogRepository repository = repositoryWith(<CatalogItem>[
          catalogItem(currency: 'SYP', unitPrice: '100.00'),
        ]);

        final CartRevalidation result = await CartRevalidator(repository)
            .revalidate(currency: 'USD', lines: <CartLine>[line]);

        expect(result.failure, isNull);
        expect(result.lines.single.notice, CartLineNotice.unavailable);
        expect(result.lines.single.currency, 'USD');
        expect(result.lines.single.quantity.toApiString(), '2');
      },
    );

    test('a failed catalogue read keeps the snapshot and reports the failure', () async {
      adapter = MockDioAdapter(
        (request) async =>
            jsonResponse(<String, Object?>{'code': 'internal_error'}, statusCode: 500),
      );
      final Dio dio = Dio(BaseOptions(baseUrl: 'https://api.test'))..httpClientAdapter = adapter;
      final CartLine line = CartLine.of(catalogItem(), Quantity.parse('1'));

      final CartRevalidation result = await CartRevalidator(CatalogRepository(MeClient(dio)))
          .revalidate(currency: 'SYP', lines: <CartLine>[line]);

      expect(result.failure, isNotNull);
      expect(result.lines.single.notice, isNull);
      expect(result.lines.single.unitPrice.toApiString(), '100.000000');
    });
  });

  group('order again', () {
    CustomerOrder order({String currency = 'SYP'}) => CustomerOrder.fromJson(<String, Object?>{
      'orderId': 'order-1',
      'orderNo': 'SO-0001',
      'status': 'CONFIRMED',
      'reservationStatus': 'APPLIED',
      'currency': currency,
      'orderDate': '2026-01-01',
      'deliveryMethod': 'PICKUP',
      'deliveryFee': '0.00',
      'subtotal': '300.00',
      'discountAmount': '0.00',
      'taxAmount': '0.00',
      'total': '300.00',
      'lines': <Object?>[
        <String, Object?>{
          'itemId': 'item-1',
          'itemSku': 'CEM-50',
          'itemName': 'Cement 50 kg',
          'quantity': '3',
          'unitPrice': '100.000000',
          'lineTotal': '300.00',
          'invoicedQty': '0',
        },
        <String, Object?>{
          'itemId': 'gone',
          'itemSku': 'OLD-1',
          'itemName': 'Retired paint',
          'quantity': '5',
          'unitPrice': '10.000000',
          'lineTotal': '50.00',
          'invoicedQty': '0',
        },
      ],
    });

    test('keeps quantities, lists unavailable items and reports moved prices', () async {
      final CatalogRepository repository = repositoryWith(<CatalogItem>[
        // The same item now costs 120 and has a tier at 10.
        catalogItem(unitPrice: '120.00'),
      ]);

      final ReorderPlan plan = await ReorderService(repository).plan(order());

      expect(plan.failure, isNull);
      expect(plan.lines.single.quantity.toApiString(), '3');
      expect(plan.lines.single.unitPrice.toApiString(), '120.000000');
      expect(plan.unavailable, <String>['Retired paint']);
      expect(plan.priceChanges.single.from.toApiString(), '100.000000');
      expect(plan.priceChanges.single.to.toApiString(), '120.000000');
    });

    test('a fallback price in another currency is unavailable, not a crash', () async {
      final CatalogRepository repository = repositoryWith(<CatalogItem>[
        catalogItem(currency: 'SYP', unitPrice: '100.00'),
      ]);

      final ReorderPlan plan = await ReorderService(repository).plan(order(currency: 'USD'));

      expect(plan.failure, isNull);
      expect(plan.lines, isEmpty);
      expect(plan.priceChanges, isEmpty);
      expect(plan.unavailable, <String>['Cement 50 kg', 'Retired paint']);
    });

    test('a failed catalogue read plans nothing and reports the failure', () async {
      adapter = MockDioAdapter(
        (request) async => jsonResponse(<String, Object?>{'code': 'not_found'}, statusCode: 404),
      );
      final Dio dio = Dio(BaseOptions(baseUrl: 'https://api.test'))..httpClientAdapter = adapter;

      final ReorderPlan plan = await ReorderService(CatalogRepository(MeClient(dio))).plan(order());

      expect(plan.failure, isNotNull);
      expect(plan.lines, isEmpty);
      expect(plan.unavailable, isEmpty);
    });
  });
}
