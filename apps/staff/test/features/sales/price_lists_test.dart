import 'package:bkdash_auth/bkdash_auth.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:bkdash_money/bkdash_money.dart';
import 'package:bkdash_staff/app/bootstrap.dart';
import 'package:bkdash_staff/features/sales/application/price_lists_controller.dart';
import 'package:bkdash_staff/features/sales/data/catalogue_repository.dart';
import 'package:bkdash_staff/features/sales/data/price_lists_repository.dart';
import 'package:bkdash_staff/features/sales/domain/catalogue_item.dart';
import 'package:bkdash_staff/features/sales/domain/price_list.dart';
import 'package:bkdash_staff/features/sales/presentation/price_list_detail_screen.dart';
import 'package:bkdash_staff/features/sales/presentation/price_lists_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../support/staff_harness.dart';

Map<String, Object?> priceListBody({
  String id = 'pl-1',
  String code = 'WHOLESALE',
  String name = 'Wholesale',
  bool isDefault = false,
  bool isActive = true,
}) => <String, Object?>{
  'priceListId': id,
  'code': code,
  'name': name,
  'isDefault': isDefault,
  'isActive': isActive,
};

Map<String, Object?> tierBody({
  String itemId = 'i-1',
  String sku = 'CEM-1',
  String name = 'Cement',
  String currency = 'SYP',
  String minQty = '1',
  String unitPrice = '1250.500000',
}) => <String, Object?>{
  'itemId': itemId,
  'itemSku': sku,
  'itemName': name,
  'currency': currency,
  'minQty': minQty,
  'unitPrice': unitPrice,
  'updatedAt': '2026-01-01T00:00:00.000Z',
};

final class _FakePriceLists implements PriceListsSource {
  _FakePriceLists({List<Map<String, Object?>>? lists, List<Map<String, Object?>>? tiers})
    : lists = lists ?? <Map<String, Object?>>[priceListBody()],
      tiers = tiers ?? <Map<String, Object?>>[tierBody()];

  final List<Map<String, Object?>> lists;
  final List<Map<String, Object?>> tiers;

  PriceListItemInput? lastTier;
  String? lastRemove;
  String? lastCreateCode;
  String? lastUpdateName;
  AppFailure? failNext;
  int calls = 0;

  PriceListDetail _detail() =>
      PriceListDetail.fromJson(<String, Object?>{...priceListBody(), 'items': tiers});

  @override
  Future<PriceListPage> list({
    String? search,
    bool includeInactive = false,
    int limit = 20,
    int offset = 0,
  }) async {
    calls++;
    return PriceListPage.fromJson(<String, Object?>{
      'priceLists': lists.skip(offset).take(limit).toList(),
      'total': lists.length,
      'limit': limit,
      'offset': offset,
    });
  }

  @override
  Future<PriceListDetail> get(String priceListId) async => _detail();

  @override
  Future<PriceListDetail> create({
    required String code,
    required String name,
    bool isDefault = false,
    bool isActive = true,
    required String idempotencyKey,
  }) async {
    lastCreateCode = code;
    if (failNext != null) throw failNext!;
    return _detail();
  }

  @override
  Future<PriceListDetail> update(
    String priceListId, {
    String? code,
    String? name,
    bool? isDefault,
    bool? isActive,
    required String idempotencyKey,
  }) async {
    lastUpdateName = name;
    if (failNext != null) throw failNext!;
    return _detail();
  }

  @override
  Future<PriceListDetail> upsertItems(
    String priceListId,
    List<PriceListItemInput> items, {
    required String idempotencyKey,
  }) async {
    lastTier = items.single;
    return _detail();
  }

  @override
  Future<PriceListDetail> removeItem(
    String priceListId, {
    required String itemId,
    required String currency,
    required String minQty,
    required String idempotencyKey,
  }) async {
    lastRemove = '$itemId|$currency|$minQty';
    return _detail();
  }
}

final class _FakeCatalogue implements CatalogueSource {
  @override
  Future<CataloguePage> list({String? search, int limit = 50, int offset = 0}) async {
    return CataloguePage.fromJson(<String, Object?>{
      'items': <Object?>[
        <String, Object?>{
          'itemId': 'i-1',
          'sku': 'CEM-1',
          'name': 'Cement',
          'unitCode': 'bag',
          'isActive': true,
        },
      ],
      'total': 1,
      'limit': limit,
      'offset': offset,
    });
  }
}

Future<GoRouter> _pump(
  WidgetTester tester,
  _FakePriceLists source, {
  String initialLocation = '/sales/price-lists',
  List<String> permissions = const <String>['sales:read'],
}) async {
  final AuthModule module = staffAuthModule(session: staffSession(permissions: permissions));
  addTearDown(module.dispose);
  await module.controller.restore();

  final GoRouter router = GoRouter(
    initialLocation: initialLocation,
    routes: <RouteBase>[
      GoRoute(
        path: '/sales/price-lists',
        builder: (context, state) => const PriceListsScreen(),
        routes: <RouteBase>[
          GoRoute(
            path: ':priceListId',
            builder: (context, state) =>
                PriceListDetailScreen(priceListId: state.pathParameters['priceListId']!),
          ),
        ],
      ),
    ],
  );
  addTearDown(router.dispose);

  await tester.pumpWidget(
    ProviderScope(
      overrides: <Override>[
        authModuleProvider.overrideWithValue(module),
        priceListsRepositoryProvider.overrideWithValue(source),
        catalogueRepositoryProvider.overrideWithValue(_FakeCatalogue()),
        systemConfigProvider.overrideWith((ref) async => staffTestConfig()),
      ],
      child: MaterialApp.router(
        theme: BkdTheme.light(brand: BkdBrand.staff),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        routerConfig: router,
      ),
    ),
  );
  await tester.pumpAndSettle();
  return router;
}

void main() {
  group('PriceListDetail', () {
    test('orders the tiers by SKU, currency and quantity', () {
      final PriceListDetail detail = PriceListDetail.fromJson(<String, Object?>{
        ...priceListBody(),
        'items': <Object?>[
          tierBody(minQty: '10'),
          tierBody(minQty: '1'),
          tierBody(sku: 'AAA-1', minQty: '5'),
        ],
      });

      expect(
        detail.orderedItems.map((tier) => '${tier.itemSku}:${tier.minQty.toApiString()}'),
        <String>['AAA-1:5', 'CEM-1:1', 'CEM-1:10'],
      );
    });

    test('the highest tier at or below the quantity is the price', () {
      final PriceListDetail detail = PriceListDetail.fromJson(<String, Object?>{
        ...priceListBody(),
        'items': <Object?>[
          tierBody(minQty: '1', unitPrice: '10.000000'),
          tierBody(minQty: '10', unitPrice: '9.500000'),
        ],
      });

      expect(
        detail.priceAt('i-1', 'SYP', Quantity.parse('9'))?.unitPrice.toApiString(),
        '10.000000',
      );
      expect(
        detail.priceAt('i-1', 'SYP', Quantity.parse('12'))?.unitPrice.toApiString(),
        '9.500000',
      );
      expect(detail.priceAt('i-2', 'SYP', Quantity.parse('1')), isNull);
    });

    test('a six-decimal price round-trips as the string the server sent', () {
      final PriceListItem tier = PriceListItem.fromJson(tierBody(unitPrice: '1234.123456'));

      expect(tier.unitPrice.toApiString(), '1234.123456');
    });
  });

  group('PriceListsScreen', () {
    testWidgets('lists the price lists and opens the tiers', (tester) async {
      final _FakePriceLists source = _FakePriceLists();
      await _pump(tester, source);

      expect(find.text('Wholesale'), findsOneWidget);
      expect(find.text('WHOLESALE'), findsOneWidget);

      await tester.tap(find.text('Wholesale'));
      await tester.pumpAndSettle();

      expect(find.text('Tiers'), findsOneWidget);
      expect(find.textContaining('CEM-1'), findsOneWidget);
      expect(find.textContaining('1250.500000'), findsOneWidget);
    });

    testWidgets('a new tier is posted with the currency and the price', (tester) async {
      final _FakePriceLists source = _FakePriceLists();
      await _pump(
        tester,
        source,
        initialLocation: '/sales/price-lists/pl-1',
        permissions: const <String>['sales:read', 'sales:write'],
      );

      await tester.tap(find.byKey(const Key('price_list_add_tier')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('tier_search')), 'CEM');
      await tester.tap(find.text('Search'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('tier_item_i-1')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('tier_min_qty')), '10');
      await tester.enterText(find.byKey(const Key('tier_unit_price')), '900.250000');
      await tester.ensureVisible(find.byKey(const Key('tier_save')));
      await tester.tap(find.byKey(const Key('tier_save')));
      await tester.pumpAndSettle();

      expect(source.lastTier?.itemId, 'i-1');
      expect(source.lastTier?.currency, 'SYP');
      expect(source.lastTier?.minQty.toApiString(), '10');
      expect(source.lastTier?.unitPrice.toApiString(), '900.250000');
    });

    testWidgets('a new price list is created from the sheet', (tester) async {
      final _FakePriceLists source = _FakePriceLists();
      await _pump(tester, source, permissions: const <String>['sales:read', 'sales:write']);

      await tester.tap(find.byKey(const Key('price_list_new')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('price_list_code')), 'RETAIL');
      await tester.enterText(find.byKey(const Key('price_list_name')), 'Retail');
      await tester.tap(find.byKey(const Key('price_list_save')));
      await tester.pumpAndSettle();

      expect(source.lastCreateCode, 'RETAIL');
    });

    testWidgets('the sheet refuses an empty code and name', (tester) async {
      final _FakePriceLists source = _FakePriceLists();
      await _pump(tester, source, permissions: const <String>['sales:read', 'sales:write']);

      await tester.tap(find.byKey(const Key('price_list_new')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('price_list_save')));
      await tester.pumpAndSettle();

      expect(find.text('Required'), findsWidgets);
      expect(source.lastCreateCode, isNull);
    });

    testWidgets('the edit sheet renames the list', (tester) async {
      final _FakePriceLists source = _FakePriceLists();
      await _pump(
        tester,
        source,
        initialLocation: '/sales/price-lists/pl-1',
        permissions: const <String>['sales:read', 'sales:write'],
      );

      await tester.tap(find.byKey(const Key('price_list_edit')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('price_list_name')), 'Retail 2026');
      await tester.tap(find.byKey(const Key('price_list_save')));
      await tester.pumpAndSettle();

      expect(source.lastUpdateName, 'Retail 2026');
    });

    testWidgets('a failed save keeps the sheet open and says so', (tester) async {
      final _FakePriceLists source = _FakePriceLists()
        ..failNext = const ServerFailure(message: 'boom');
      await _pump(tester, source, permissions: const <String>['sales:read', 'sales:write']);

      await tester.tap(find.byKey(const Key('price_list_new')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('price_list_code')), 'RETAIL');
      await tester.enterText(find.byKey(const Key('price_list_name')), 'Retail');
      await tester.tap(find.byKey(const Key('price_list_save')));
      await tester.pumpAndSettle();

      expect(source.lastCreateCode, 'RETAIL');
      expect(find.byKey(const Key('price_list_save')), findsOneWidget);
    });
  });
}
