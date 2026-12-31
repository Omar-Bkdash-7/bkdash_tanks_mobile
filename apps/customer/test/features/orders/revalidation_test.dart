import 'package:bkdash_api_client/bkdash_api_client.dart';
import 'package:bkdash_customer/features/cart/application/cart_revalidation.dart';
import 'package:bkdash_customer/features/cart/domain/cart_line.dart';
import 'package:bkdash_customer/features/catalogue/data/catalog_repository.dart';
import 'package:bkdash_customer/features/catalogue/domain/catalog_item.dart';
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

    test('converts a line from the other currency using the requested price list', () async {
      final CartLine line = CartLine.of(catalogItem(currency: 'SYP'), Quantity.parse('2'));
      final CatalogItem usd = catalogItem(
        currency: 'USD',
        unitPrice: '0.01',
        tiers: <CatalogTier>[
          CatalogTier(minQty: Quantity.parse('1'), unitPrice: UnitPrice.parse('0.01', 'USD')),
          CatalogTier(minQty: Quantity.parse('10'), unitPrice: UnitPrice.parse('0.009', 'USD')),
        ],
      );
      final CatalogRepository repository = repositoryWith(<CatalogItem>[usd]);

      final CartRevalidation result = await CartRevalidator(repository)
          .revalidate(currency: 'USD', lines: <CartLine>[line]);

      expect(adapter.requests.single.queryParameters['currency'], 'USD');
      final CartLine updated = result.lines.single;
      expect(result.failure, isNull);
      expect(result.changed, isEmpty);
      expect(updated.currency, 'USD');
      expect(updated.unitPrice.toApiString(), '0.010000');
      expect(updated.quantity.toApiString(), '2');
      expect(updated.notice, isNull);
      expect(updated.previousUnitPrice, isNull);
    });

    test('switching back to the line currency restores its own price list', () async {
      final CartLine line = CartLine.of(
        catalogItem(
          currency: 'USD',
          unitPrice: '0.01',
          tiers: <CatalogTier>[
            CatalogTier(minQty: Quantity.parse('1'), unitPrice: UnitPrice.parse('0.01', 'USD')),
          ],
        ),
        Quantity.parse('2'),
      );
      final CatalogRepository repository = repositoryWith(<CatalogItem>[catalogItem()]);

      final CartRevalidation result = await CartRevalidator(repository)
          .revalidate(currency: 'SYP', lines: <CartLine>[line]);

      expect(adapter.requests.single.queryParameters['currency'], 'SYP');
      final CartLine updated = result.lines.single;
      expect(updated.currency, 'SYP');
      expect(updated.unitPrice.toApiString(), '100.000000');
      expect(updated.quantity.toApiString(), '2');
      expect(updated.notice, isNull);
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
}
