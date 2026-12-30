import 'dart:convert';
import 'dart:typed_data';

import 'package:bkdash_api_client/bkdash_api_client.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_money/bkdash_money.dart';
import 'package:bkdash_staff/features/inventory/data/adjustments_repository.dart';
import 'package:bkdash_staff/features/inventory/data/items_repository.dart';
import 'package:bkdash_staff/features/inventory/data/reference_repository.dart';
import 'package:bkdash_staff/features/inventory/data/stock_repository.dart';
import 'package:bkdash_staff/features/inventory/domain/item.dart';
import 'package:bkdash_staff/features/inventory/domain/item_image.dart';
import 'package:bkdash_staff/features/inventory/domain/item_write.dart';
import 'package:bkdash_staff/features/inventory/domain/stock.dart';
import 'package:bkdash_staff/features/inventory/domain/stock_adjustment.dart';
import 'package:bkdash_testing/bkdash_testing.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/inventory_fakes.dart';

/// A Dio over the in-memory adapter with the real [IdempotencyInterceptor], so
/// a write that only sets the header fails before it reaches the adapter.
Dio _dio(MockDioAdapter adapter) {
  final Dio dio = Dio(BaseOptions(baseUrl: 'https://api.example'));
  dio.interceptors.add(IdempotencyInterceptor());
  dio.httpClientAdapter = adapter;
  return dio;
}

/// The key reaches the interceptor on `Options.extra` and the wire on the
/// contract header.
void _expectKey(RequestOptions request, String key) {
  expect(request.headers[Idempotency.header], key);
  expect(request.extra[Idempotency.extraKey], key);
}

Map<String, Object?> _page(
  String key,
  List<Map<String, Object?>> rows, {
  Map<String, Object?> extra = const <String, Object?>{},
}) => <String, Object?>{key: rows, 'total': rows.length, 'limit': 20, 'offset': 0, ...extra};

void main() {
  group('ItemsRepository', () {
    test('the list omits an empty filter and pages with the contract fields', () async {
      final adapter = MockDioAdapter.json(_page('items', <Map<String, Object?>>[itemRow()]));
      final ItemPage page = await ItemsRepository(_dio(adapter)).list();

      expect(page.items.single.sku, 'TANK-1000');
      final RequestOptions request = adapter.requests.single;
      expect(request.path, '/v1/items');
      expect(request.queryParameters, <String, Object?>{
        'includeArchived': 'false',
        'limit': 20,
        'offset': 0,
      });
    });

    test('a search is trimmed and the chips reach the query', () async {
      final adapter = MockDioAdapter.json(_page('items', <Map<String, Object?>>[]));
      await ItemsRepository(_dio(adapter))
          .list(search: '  tank ', type: ItemType.rawMaterial, categoryId: 'cat-1', offset: 20);

      expect(adapter.requests.single.queryParameters, <String, Object?>{
        'search': 'tank',
        'type': 'RAW_MATERIAL',
        'categoryId': 'cat-1',
        'includeArchived': 'false',
        'limit': 20,
        'offset': 20,
      });
    });

    test('a create sends the body and one idempotency key', () async {
      final adapter = MockDioAdapter.json(<String, Object?>{
        'item': itemRow(id: 'i-new', sku: 'TANK-2000', name: 'Tank 2000 L'),
      });
      const ItemWrite write = ItemWrite(
        sku: 'TANK-2000',
        type: ItemType.finishedGood,
        name: 'Tank 2000 L',
        unitCode: 'PCS',
        barcode: 'BAR-1',
      );

      final Item created = await ItemsRepository(_dio(adapter))
          .create(write, idempotencyKey: 'key-0001');

      expect(created.itemId, 'i-new');
      final RequestOptions request = adapter.requests.single;
      expect(request.path, '/v1/items');
      _expectKey(request, 'key-0001');
      expect(request.data, write.toCreateJson());
    });

    test('an edit patches only the changed fields with the key', () async {
      final adapter = MockDioAdapter.json(<String, Object?>{'item': itemRow(name: 'Tank renamed')});
      const ItemWrite write = ItemWrite(
        sku: 'TANK-1000',
        type: ItemType.finishedGood,
        name: 'Tank renamed',
        unitCode: 'PCS',
      );
      const ItemIdentity baseline = ItemIdentity(
        sku: 'TANK-1000',
        type: ItemType.finishedGood,
        name: 'Tank 1000 L',
        unitCode: 'PCS',
      );

      final Item updated = await ItemsRepository(_dio(adapter))
          .update('i-1', write, baseline: baseline, idempotencyKey: 'key-0002');

      expect(updated.name, 'Tank renamed');
      final RequestOptions request = adapter.requests.single;
      expect(request.path, '/v1/items/i-1');
      _expectKey(request, 'key-0002');
      expect(request.data, <String, Object?>{'name': 'Tank renamed'});
    });

    test('an archive posts to the archive route with the key', () async {
      final adapter = MockDioAdapter.json(<String, Object?>{'item': itemRow(isActive: false)});

      final Item archived = await ItemsRepository(_dio(adapter))
          .archive('i-1', idempotencyKey: 'key-0003');

      expect(archived.isActive, isFalse);
      final RequestOptions request = adapter.requests.single;
      expect(request.path, '/v1/items/i-1/archive');
      _expectKey(request, 'key-0003');
    });

    test('an image upload posts base64 JSON with one idempotency key', () async {
      final Uint8List bytes = Uint8List.fromList(<int>[1, 2, 3, 4]);
      final adapter = MockDioAdapter.json(<String, Object?>{
        'imageKey': 'items/x.png',
        'imageUrl': 'https://media.example/items/x.png?signature=y',
      });

      final uploaded = await ItemsRepository(_dio(adapter))
          .uploadImage(bytes, 'image/png', idempotencyKey: 'key-img1');

      expect(uploaded.imageKey, 'items/x.png');
      expect(uploaded.imageUrl, 'https://media.example/items/x.png?signature=y');
      final RequestOptions request = adapter.requests.single;
      expect(request.path, '/v1/items/images');
      _expectKey(request, 'key-img1');
      expect(request.data, <String, Object?>{
        'contentType': 'image/png',
        'dataBase64': base64Encode(bytes),
      });
    });

    test('an image upload answer without a key fails loudly', () async {
      final adapter = MockDioAdapter.json(<String, Object?>{});
      await expectLater(
        ItemsRepository(_dio(adapter))
            .uploadImage(Uint8List.fromList(<int>[1]), 'image/png', idempotencyKey: 'key-img2'),
        throwsFormatException,
      );
    });

    test('a body that is not an object fails instead of becoming an empty page', () async {
      final dio = _dio(MockDioAdapter.json(<Object?>[]));
      await expectLater(ItemsRepository(dio).list(), throwsFormatException);
    });

    test('a write without an item fails loudly', () async {
      final dio = _dio(MockDioAdapter.json(<String, Object?>{}));
      await expectLater(
        ItemsRepository(dio).archive('i-1', idempotencyKey: 'key-0000'),
        throwsFormatException,
      );
    });
  });

  group('StockRepository', () {
    test('balances sends lowStockOnly only when the chip is on', () async {
      final adapter = MockDioAdapter.json(
        _page(
          'balances',
          <Map<String, Object?>>[balanceRow(valueBase: null)],
          extra: <String, Object?>{'costsVisible': false},
        ),
      );

      final StockBalancePage page = await StockRepository(_dio(adapter))
          .balances(lowStockOnly: true, limit: 50, offset: 10);

      expect(page.costsVisible, isFalse);
      expect(page.balances.single.valueBase, isNull);
      expect(adapter.requests.single.queryParameters, <String, Object?>{
        'lowStockOnly': 'true',
        'limit': 50,
        'offset': 10,
      });
    });

    test('the balance request omits the chip when it is off', () async {
      final adapter = MockDioAdapter.json(
        _page(
          'balances',
          <Map<String, Object?>>[balanceRow()],
          extra: <String, Object?>{'costsVisible': true},
        ),
      );

      await StockRepository(_dio(adapter)).balances();

      expect(adapter.requests.single.queryParameters, <String, Object?>{'limit': 20, 'offset': 0});
    });

    test('a balance body that is not an object is refused', () async {
      final dio = _dio(MockDioAdapter.json(<Object?>[]));
      await expectLater(StockRepository(dio).balances(), throwsFormatException);
    });

    test('the ledger sends the item, kind and date window', () async {
      final adapter = MockDioAdapter.json(
        _page(
          'movements',
          <Map<String, Object?>>[movementRow()],
          extra: <String, Object?>{'costsVisible': true},
        ),
      );
      final BusinessDate from = BusinessDate.parse('2026-12-01');
      final BusinessDate to = BusinessDate.parse('2026-12-31');

      final MovementPage page = await StockRepository(_dio(adapter))
          .ledger(itemId: 'i-1', type: MovementType.sale, from: from, to: to);

      expect(page.movements.single.quantity, Quantity.parse('-3'));
      expect(adapter.requests.single.queryParameters, <String, Object?>{
        'itemId': 'i-1',
        'type': 'SALE',
        'from': '2026-12-01',
        'to': '2026-12-31',
        'limit': 20,
        'offset': 0,
      });
    });

    test('an empty item scope is not sent to the strict gateway', () async {
      final adapter = MockDioAdapter.json(
        _page(
          'movements',
          <Map<String, Object?>>[],
          extra: <String, Object?>{'costsVisible': true},
        ),
      );

      await StockRepository(_dio(adapter)).ledger(itemId: '');

      expect(adapter.requests.single.queryParameters, <String, Object?>{'limit': 20, 'offset': 0});
    });

    test('a ledger body that is not an object is refused', () async {
      final dio = _dio(MockDioAdapter.json(<Object?>[]));
      await expectLater(StockRepository(dio).ledger(), throwsFormatException);
    });

    test('the check sends every line as a decimal string', () async {
      final adapter = MockDioAdapter.json(<String, Object?>{
        'lines': <Map<String, Object?>>[
          <String, Object?>{
            'itemId': 'i-1',
            'sku': 'TANK-1000',
            'onHand': '10',
            'reserved': '0',
            'available': '10',
            'requested': '3',
            'sufficient': true,
          },
        ],
        'allSufficient': true,
      });

      final AvailabilityResult result = await StockRepository(_dio(adapter))
          .availability(<AvailabilityRequestLine>[
            AvailabilityRequestLine(itemId: 'i-1', quantity: Quantity.parse('3')),
          ]);

      expect(result.allSufficient, isTrue);
      final RequestOptions request = adapter.requests.single;
      expect(request.path, '/v1/stock/availability');
      expect(request.data, <String, Object?>{
        'lines': <Map<String, Object?>>[
          <String, Object?>{'itemId': 'i-1', 'quantity': '3'},
        ],
      });
      // The read-only POST is exempt: the interceptor needs the skip flag and
      // the request must carry no idempotency key.
      expect(request.extra[Idempotency.skipKey], isTrue);
      expect(request.extra.containsKey(Idempotency.extraKey), isFalse);
      expect(request.headers.containsKey(Idempotency.header), isFalse);
    });

    test('an unknown item is a business failure, not a zeroed page', () async {
      final dio = _dio(
        MockDioAdapter.json(<String, Object?>{'ok': false, 'reason': 'unknown_item'}),
      );

      await expectLater(
        StockRepository(dio).availability(<AvailabilityRequestLine>[
          AvailabilityRequestLine(itemId: 'i-x', quantity: Quantity.parse('1')),
        ]),
        throwsA(
          isA<BusinessFailure>().having((failure) => failure.businessCode, 'code', 'unknown_item'),
        ),
      );
    });
  });

  group('ReferenceRepository', () {
    test('categories send the include-inactive flag and keep both kinds', () async {
      final adapter = MockDioAdapter.json(<String, Object?>{
        'categories': <Map<String, Object?>>[
          <String, Object?>{
            'categoryId': 'cat-1',
            'name': 'Tanks',
            'nameEn': null,
            'sortOrder': 1,
            'isActive': true,
          },
          <String, Object?>{
            'categoryId': 'cat-2',
            'name': 'Old',
            'nameEn': null,
            'sortOrder': 2,
            'isActive': false,
          },
        ],
        'total': 2,
      });

      final CategoryPage page = await ReferenceRepository(_dio(adapter))
          .categories(includeInactive: true);

      expect(page.categories, hasLength(2));
      expect(adapter.requests.single.queryParameters, <String, Object?>{
        'includeInactive': 'true',
        'limit': 100,
        'offset': 0,
      });
    });

    test('a category create sends the body and the key', () async {
      final adapter = MockDioAdapter.json(<String, Object?>{
        'category': <String, Object?>{
          'categoryId': 'cat-3',
          'name': 'Hoses',
          'nameEn': 'Hoses',
          'sortOrder': 0,
          'isActive': true,
        },
      });

      final ItemCategory category = await ReferenceRepository(_dio(adapter))
          .createCategory(const CategoryWrite(name: 'Hoses'), idempotencyKey: 'key-0001');

      expect(category.categoryId, 'cat-3');
      _expectKey(adapter.requests.single, 'key-0001');
      expect(adapter.requests.single.data, <String, Object?>{'name': 'Hoses', 'sortOrder': 0});
    });

    test('a category update patches the id with the sizes and image', () async {
      final adapter = MockDioAdapter.json(<String, Object?>{
        'category': <String, Object?>{
          'categoryId': 'cat-3',
          'name': 'Hoses',
          'nameEn': null,
          'sortOrder': 2,
          'isActive': true,
          'sizes': <int>[500, 1000],
          'imageKey': null,
          'imageUrl': null,
        },
      });

      final ItemCategory category = await ReferenceRepository(_dio(adapter)).updateCategory(
        'cat-3',
        const CategoryUpdate(name: 'Hoses', sortOrder: 2, sizes: <int>[500, 1000]),
        idempotencyKey: 'key-0002',
      );

      expect(category.categoryId, 'cat-3');
      expect(category.sizes, <int>[500, 1000]);
      final RequestOptions request = adapter.requests.single;
      expect(request.method, 'PATCH');
      expect(request.path, '/v1/categories/cat-3');
      _expectKey(request, 'key-0002');
      expect(request.data, <String, Object?>{
        'name': 'Hoses',
        'nameEn': null,
        'itemType': null,
        'sortOrder': 2,
        'sizes': <int>[500, 1000],
        'imageKey': null,
      });
    });

    test('a category create sends its item type when one is chosen', () async {
      final adapter = MockDioAdapter.json(<String, Object?>{
        'category': <String, Object?>{
          'categoryId': 'cat-3',
          'name': 'Resin',
          'nameEn': null,
          'itemType': 'RAW_MATERIAL',
          'sortOrder': 0,
          'isActive': true,
          'sizes': <int>[],
        },
      });

      final ItemCategory category = await ReferenceRepository(_dio(adapter)).createCategory(
        const CategoryWrite(name: 'Resin', itemType: ItemType.rawMaterial),
        idempotencyKey: 'key-0001',
      );

      expect(category.itemType, ItemType.rawMaterial);
      expect(adapter.requests.single.data, <String, Object?>{
        'name': 'Resin',
        'itemType': 'RAW_MATERIAL',
        'sortOrder': 0,
      });
    });

    test('a category delete sends the id and the key', () async {
      final adapter = MockDioAdapter.json(<String, Object?>{'categoryId': 'cat-3'});

      await ReferenceRepository(_dio(adapter)).deleteCategory('cat-3', idempotencyKey: 'key-0003');

      final RequestOptions request = adapter.requests.single;
      expect(request.method, 'DELETE');
      expect(request.path, '/v1/categories/cat-3');
      _expectKey(request, 'key-0003');
    });

    test('a category image upload sends base64 and returns its key', () async {
      final adapter = MockDioAdapter.json(<String, Object?>{
        'imageKey': 'categories/pic.png',
        'imageUrl': 'https://media.example/categories/pic.png',
      });
      final Uint8List bytes = Uint8List.fromList(<int>[1, 2, 3]);

      final ItemImageUpload image = await ReferenceRepository(_dio(adapter))
          .uploadCategoryImage(bytes, 'image/png', idempotencyKey: 'key-img3');

      expect(image.imageKey, 'categories/pic.png');
      final RequestOptions request = adapter.requests.single;
      expect(request.path, '/v1/categories/images');
      _expectKey(request, 'key-img3');
      expect(request.data, <String, Object?>{
        'contentType': 'image/png',
        'dataBase64': base64Encode(bytes),
      });
    });

    test('units are read from the answer', () async {
      final adapter = MockDioAdapter.json(<String, Object?>{
        'units': <Map<String, Object?>>[
          <String, Object?>{
            'code': 'PCS',
            'name': 'Piece',
            'nameEn': 'Piece',
            'kind': 'COUNT',
            'itemTypes': <String>['FINISHED_GOOD', 'TRADED_GOOD'],
          },
        ],
      });

      final List<MeasurementUnit> units = await ReferenceRepository(_dio(adapter)).units();

      expect(units.single.code, 'PCS');
      expect(units.single.kind, UnitKind.count);
      expect(units.single.itemTypes, <ItemType>[ItemType.finishedGood, ItemType.tradedGood]);
      expect(adapter.requests.single.path, '/v1/units');
    });

    test('a unit create sends its normalised code, kind, item types and key', () async {
      final adapter = MockDioAdapter.json(<String, Object?>{
        'unit': <String, Object?>{
          'code': 'BAG',
          'name': 'Bag',
          'nameEn': null,
          'kind': 'COUNT',
          'itemTypes': <String>['RAW_MATERIAL'],
        },
      });

      final MeasurementUnit unit = await ReferenceRepository(_dio(adapter)).createUnit(
        const UnitWrite(code: ' bag ', name: ' Bag ', itemTypes: <ItemType>[ItemType.rawMaterial]),
        idempotencyKey: 'key-0004',
      );

      expect(unit.code, 'BAG');
      final RequestOptions request = adapter.requests.single;
      expect(request.method, 'POST');
      expect(request.path, '/v1/units');
      _expectKey(request, 'key-0004');
      expect(request.data, <String, Object?>{
        'code': 'BAG',
        'name': 'Bag',
        'kind': 'COUNT',
        'itemTypes': <String>['RAW_MATERIAL'],
      });
    });

    test('a unit update patches the code with the edits and key', () async {
      final adapter = MockDioAdapter.json(<String, Object?>{
        'unit': <String, Object?>{
          'code': 'KG',
          'name': 'Kilogram',
          'nameEn': null,
          'kind': 'WEIGHT',
          'itemTypes': <String>['RAW_MATERIAL'],
        },
      });

      final MeasurementUnit unit = await ReferenceRepository(_dio(adapter)).updateUnit(
        'KG',
        const UnitUpdate(
          name: 'Kilogram',
          nameEn: ' ',
          kind: UnitKind.weight,
          itemTypes: <ItemType>[ItemType.rawMaterial],
        ),
        idempotencyKey: 'key-0005',
      );

      expect(unit.nameEn, isNull);
      final RequestOptions request = adapter.requests.single;
      expect(request.method, 'PATCH');
      expect(request.path, '/v1/units/KG');
      _expectKey(request, 'key-0005');
      expect(request.data, <String, Object?>{
        'name': 'Kilogram',
        'nameEn': null,
        'kind': 'WEIGHT',
        'itemTypes': <String>['RAW_MATERIAL'],
      });
    });

    test('a unit row that is not an object is refused', () async {
      final dio = _dio(
        MockDioAdapter.json(<String, Object?>{
          'units': <Object?>[1],
        }),
      );
      await expectLater(ReferenceRepository(dio).units(), throwsFormatException);
    });

    test('a category answer without a category is refused', () async {
      final dio = _dio(MockDioAdapter.json(<String, Object?>{}));
      await expectLater(
        ReferenceRepository(dio)
            .createCategory(const CategoryWrite(name: 'Hoses'), idempotencyKey: 'k-000000'),
        throwsFormatException,
      );
    });
  });

  group('AdjustmentsRepository', () {
    test('the list sends its status and type filters', () async {
      final adapter = MockDioAdapter.json(
        _page('adjustments', <Map<String, Object?>>[adjustmentRow()]),
      );

      final AdjustmentPage page = await AdjustmentsRepository(_dio(adapter))
          .list(status: AdjustmentStatus.draft, type: AdjustmentType.stocktake);

      expect(page.adjustments.single.docNo, 'ADJ-1');
      expect(adapter.requests.single.queryParameters, <String, Object?>{
        'status': 'DRAFT',
        'type': 'STOCKTAKE',
        'limit': 20,
        'offset': 0,
      });
    });

    test('one document is read by its id', () async {
      final adapter = MockDioAdapter.json(<String, Object?>{'adjustment': adjustmentRow()});

      final StockAdjustment document = await AdjustmentsRepository(_dio(adapter)).get('a-1');

      expect(document.docNo, 'ADJ-1');
      expect(adapter.requests.single.path, '/v1/stock-adjustments/a-1');
    });

    test('the writes carry their key and body', () async {
      final adapter = MockDioAdapter(
        (_) => jsonResponse(<String, Object?>{'adjustment': adjustmentRow()}),
      );
      final repository = AdjustmentsRepository(_dio(adapter));

      await repository.create(
        AdjustmentCreate(
          type: AdjustmentType.stocktake,
          businessDate: BusinessDate.parse('2026-12-01'),
          lines: <AdjustmentLineWrite>[
            AdjustmentLineWrite(itemId: 'i-1', lineNo: 1, countedQty: Quantity.parse('8')),
          ],
        ),
        idempotencyKey: 'key-0001',
      );
      await repository.update(
        'a-1',
        const AdjustmentUpdate(expectedVersion: 3, lines: <AdjustmentLineWrite>[]),
        idempotencyKey: 'key-0002',
      );
      await repository.confirm('a-1', idempotencyKey: 'key-0003');
      await repository.cancel('a-1', reason: 'wrong date', idempotencyKey: 'key-0004');

      expect(adapter.requests, hasLength(4));
      expect(adapter.requests[0].path, '/v1/stock-adjustments');
      _expectKey(adapter.requests[0], 'key-0001');
      expect((adapter.requests[0].data! as Map<String, Object?>)['type'], 'STOCKTAKE');
      expect(adapter.requests[1].path, '/v1/stock-adjustments/a-1');
      _expectKey(adapter.requests[1], 'key-0002');
      expect((adapter.requests[1].data! as Map<String, Object?>)['expectedVersion'], 3);
      expect(adapter.requests[2].path, '/v1/stock-adjustments/a-1/confirm');
      expect(adapter.requests[2].data, <String, Object?>{});
      _expectKey(adapter.requests[2], 'key-0003');
      expect(adapter.requests[3].path, '/v1/stock-adjustments/a-1/cancel');
      _expectKey(adapter.requests[3], 'key-0004');
      expect(adapter.requests[3].data, <String, Object?>{'reason': 'wrong date'});
    });

    test('a write without an adjustment is refused', () async {
      final dio = _dio(MockDioAdapter.json(<String, Object?>{}));
      await expectLater(
        AdjustmentsRepository(dio).confirm('a-1', idempotencyKey: 'k-000000'),
        throwsFormatException,
      );
    });
  });
}
