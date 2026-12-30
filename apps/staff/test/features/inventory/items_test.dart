import 'package:bkdash_auth/bkdash_auth.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:bkdash_staff/app/bootstrap.dart';
import 'package:bkdash_staff/features/inventory/application/inventory_providers.dart';
import 'package:bkdash_staff/features/inventory/application/items_controller.dart';
import 'package:bkdash_staff/features/inventory/application/paged_list.dart';
import 'package:bkdash_staff/features/inventory/application/reference_controller.dart';
import 'package:bkdash_staff/features/inventory/domain/item.dart';
import 'package:bkdash_staff/features/inventory/domain/item_write.dart';
import 'package:bkdash_staff/features/inventory/presentation/item_detail_screen.dart';
import 'package:bkdash_staff/features/inventory/presentation/items_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../support/inventory_fakes.dart';
import '../../support/staff_harness.dart';

ProviderContainer _container(FakeItems items, {FakeStock? stock, FakeReference? reference}) {
  final container = ProviderContainer(
    overrides: <Override>[
      itemsRepositoryProvider.overrideWithValue(items),
      stockRepositoryProvider.overrideWithValue(stock ?? FakeStock()),
      referenceRepositoryProvider.overrideWithValue(reference ?? FakeReference()),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

/// Mounts the items screen with the real session, so the permission gate
/// behaves as it does in the app.
Future<GoRouter> _pumpItems(
  WidgetTester tester,
  FakeItems items, {
  FakeStock? stock,
  FakeReference? reference,
  String location = '/inventory',
  List<String> permissions = const <String>['inventory:read', 'inventory:adjust'],
}) async {
  final AuthModule module = staffAuthModule(session: staffSession(permissions: permissions));
  addTearDown(module.dispose);
  await module.controller.restore();

  final GoRouter router = GoRouter(
    initialLocation: location,
    routes: <RouteBase>[
      GoRoute(
        path: '/inventory',
        builder: (context, state) => ItemsScreen(
          initialType: ItemType.tryParse(state.uri.queryParameters['type']),
          initialCategoryId: state.uri.queryParameters['categoryId'],
        ),
        routes: <RouteBase>[
          GoRoute(
            path: 'items/:itemId',
            builder: (context, state) => ItemDetailScreen(
              itemId: state.pathParameters['itemId']!,
              item: state.extra is Item ? state.extra! as Item : null,
            ),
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
        itemsRepositoryProvider.overrideWithValue(items),
        stockRepositoryProvider.overrideWithValue(stock ?? FakeStock()),
        referenceRepositoryProvider.overrideWithValue(reference ?? FakeReference()),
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
  group('Item', () {
    test('reads a list row and names the kind', () {
      final Item item = Item.fromJson(itemRow());
      expect(item.sku, 'TANK-1000');
      expect(item.type, ItemType.finishedGood);
      expect(item.unitCode, 'PCS');
      expect(item.isActive, isTrue);
    });

    test('reads the image key and signed link from a list row', () {
      final Item item = Item.fromJson(
        itemRow(
          imageKey: 'items/tank.png',
          imageUrl: 'https://media.example/items/tank.png?signature=x',
        ),
      );
      expect(item.imageKey, 'items/tank.png');
      expect(item.imageUrl, 'https://media.example/items/tank.png?signature=x');
    });

    test('an unknown kind fails loudly instead of guessing', () {
      expect(() => Item.fromJson(itemRow(type: 'PACKAGING')), throwsFormatException);
    });
  });

  group('ItemsController', () {
    test('pages with the contract limit and appends the next page', () async {
      final items = FakeItems(
        rows: <Map<String, Object?>>[
          for (var index = 0; index < 25; index++) itemRow(id: 'i-$index', sku: 'S-$index'),
        ],
      );
      final container = _container(items);
      container.listen(itemsControllerProvider, (_, _) {});
      await Future<void>.delayed(Duration.zero);

      expect(container.read(itemsControllerProvider).items, hasLength(20));
      expect(container.read(itemsControllerProvider).hasMore, isTrue);

      await container.read(itemsControllerProvider.notifier).loadMore();

      expect(container.read(itemsControllerProvider).items, hasLength(25));
      expect(container.read(itemsControllerProvider).hasMore, isFalse);
      expect(items.lastOffset, 20);
    });

    test('a search restarts at the first page and sends the trimmed term', () async {
      final items = FakeItems();
      final container = _container(items);
      container.listen(itemsControllerProvider, (_, _) {});
      await Future<void>.delayed(Duration.zero);

      container.read(itemsControllerProvider.notifier).search('  tank ');
      await Future<void>.delayed(Duration.zero);

      expect(items.lastSearch, 'tank');
      expect(items.lastOffset, 0);
    });

    test('the kind and category chips become one request', () async {
      final items = FakeItems();
      final container = _container(items);
      container.listen(itemsControllerProvider, (_, _) {});
      await Future<void>.delayed(Duration.zero);

      final PagedState<Item, ItemsQuery> before = container.read(itemsControllerProvider);
      container.read(itemsControllerProvider.notifier).applyFilters(<String>{
        'type:RAW_MATERIAL',
        'category:cat-1',
      });
      await Future<void>.delayed(Duration.zero);

      expect(items.lastType, ItemType.rawMaterial);
      expect(items.lastCategoryId, 'cat-1');
      expect(container.read(itemsControllerProvider).items, isNot(same(before.items)));
    });

    test('a 403 is the forbidden state, not an error with a retry', () async {
      final items = FakeItems(failure: const ForbiddenFailure(message: 'no inventory:read'));
      final container = _container(items);
      container.listen(itemsControllerProvider, (_, _) {});
      await Future<void>.delayed(Duration.zero);

      expect(container.read(itemsControllerProvider).forbidden, isTrue);
      expect(container.read(itemsControllerProvider).errorMessage, isNull);
    });

    test('a duplicate row across two pages appears once', () async {
      // A new item lands between the pages, so page two repeats one row.
      final items = _ShiftingItems();
      final container = _container(items);
      container.listen(itemsControllerProvider, (_, _) {});
      await Future<void>.delayed(Duration.zero);

      await container.read(itemsControllerProvider.notifier).loadMore();

      final List<Item> loaded = container.read(itemsControllerProvider).items;
      expect(loaded.map((item) => item.itemId).toSet(), hasLength(loaded.length));
    });
  });

  group('ItemsScreen', () {
    testWidgets('renders a row per item and opens the detail', (tester) async {
      final items = FakeItems(
        rows: <Map<String, Object?>>[
          itemRow(id: 'i-1', name: 'Tank 1000 L'),
          itemRow(id: 'i-2', name: 'Valve 2 inch', type: 'TRADED_GOOD'),
        ],
      );
      await _pumpItems(tester, items);

      expect(find.text('Inventory'), findsOneWidget);
      expect(find.text('Tank 1000 L'), findsOneWidget);
      expect(find.text('Valve 2 inch'), findsOneWidget);

      await tester.tap(find.text('Tank 1000 L'));
      await tester.pumpAndSettle();

      // The detail's balance card is the item's snapshot.
      expect(find.text('On hand'), findsOneWidget);
      expect(find.text('Available'), findsOneWidget);
      expect(find.text('10 PCS'), findsWidgets);
    });

    testWidgets('a row and its detail show the picture when the link is present', (tester) async {
      final items = FakeItems(
        rows: <Map<String, Object?>>[
          itemRow(
            id: 'i-1',
            name: 'Tank 1000 L',
            imageKey: 'items/tank.png',
            imageUrl: 'https://media.example/items/tank.png',
          ),
        ],
      );
      await _pumpItems(tester, items);

      expect(find.byKey(const Key('item_image_i-1')), findsOneWidget);
      await tester.tap(find.text('Tank 1000 L'));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('item_detail_image')), findsOneWidget);
    });

    testWidgets('a kind deep link filters the first read only once', (tester) async {
      final items = FakeItems();
      await _pumpItems(tester, items, location: '/inventory?type=RAW_MATERIAL');

      expect(items.lastType, ItemType.rawMaterial);
      expect(items.calls, 1, reason: 'the route filter must not cause a second read');
    });

    testWidgets('the list without inventory:read shows the forbidden state', (tester) async {
      await _pumpItems(tester, FakeItems(), permissions: const <String>['sales:read']);

      expect(find.text('Tank 1000 L'), findsNothing);
      expect(find.text('You do not have permission for this action'), findsOneWidget);
    });

    testWidgets('the new-item action needs inventory:adjust', (tester) async {
      await _pumpItems(tester, FakeItems(), permissions: const <String>['inventory:read']);
      expect(find.byKey(const Key('inventory_item_new')), findsNothing);

      await _pumpItems(tester, FakeItems());
      expect(find.byKey(const Key('inventory_item_new')), findsOneWidget);
    });
  });

  group('categories', () {
    test('the reference list keeps the active categories only', () async {
      final reference = FakeReference();
      final container = _container(FakeItems(), reference: reference);
      final List<ItemCategory> categories = await container.read(itemCategoriesProvider.future);

      expect(categories.map((category) => category.categoryId), <String>['cat-1', 'cat-3']);
    });
  });
}

/// Page two repeats the last row of page one, like an insert between reads.
final class _ShiftingItems extends FakeItems {
  _ShiftingItems()
    : super(
        rows: <Map<String, Object?>>[
          for (var index = 0; index < 21; index++) itemRow(id: 'i-$index'),
        ],
      );

  @override
  Future<ItemPage> list({
    String? search,
    ItemType? type,
    String? categoryId,
    bool includeArchived = false,
    int limit = 20,
    int offset = 0,
  }) async {
    calls++;
    final List<Map<String, Object?>> page = <Map<String, Object?>>[
      if (offset > 0) rows[offset - 1],
      ...rows.skip(offset).take(limit),
    ];
    return ItemPage.fromJson(<String, Object?>{
      'items': page,
      'total': rows.length,
      'limit': limit,
      'offset': offset,
    });
  }
}
