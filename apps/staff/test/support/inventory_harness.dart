import 'package:bkdash_auth/bkdash_auth.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:bkdash_staff/app/bootstrap.dart';
import 'package:bkdash_staff/features/inventory/application/inventory_providers.dart';
import 'package:bkdash_staff/features/inventory/application/item_image_picker.dart';
import 'package:bkdash_staff/features/inventory/domain/item.dart';
import 'package:bkdash_staff/features/inventory/domain/stock.dart';
import 'package:bkdash_staff/features/inventory/presentation/adjustment_detail_screen.dart';
import 'package:bkdash_staff/features/inventory/presentation/adjustments_screen.dart';
import 'package:bkdash_staff/features/inventory/presentation/availability_screen.dart';
import 'package:bkdash_staff/features/inventory/presentation/balances_screen.dart';
import 'package:bkdash_staff/features/inventory/presentation/categories_screen.dart';
import 'package:bkdash_staff/features/inventory/presentation/item_detail_screen.dart';
import 'package:bkdash_staff/features/inventory/presentation/items_screen.dart';
import 'package:bkdash_staff/features/inventory/presentation/ledger_screen.dart';
import 'package:bkdash_staff/features/inventory/presentation/units_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'inventory_fakes.dart';
import 'staff_harness.dart';

/// Mounts one inventory route over the real session, theme and router, so a
/// permission gate or a `context.push` behaves as it does in the app.
Future<GoRouter> pumpInventory(
  WidgetTester tester, {
  String location = '/inventory',
  FakeItems? items,
  FakeStock? stock,
  FakeReference? reference,
  FakeAdjustments? adjustments,
  ItemImagePick? pickImage,
  List<String> permissions = const <String>['inventory:read', 'inventory:adjust'],
  Size size = const Size(900, 2200),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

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
          GoRoute(path: 'balances', builder: (context, state) => const BalancesScreen()),
          GoRoute(
            path: 'ledger',
            builder: (context, state) =>
                LedgerScreen(initialItemId: state.uri.queryParameters['itemId']),
          ),
          GoRoute(path: 'availability', builder: (context, state) => const AvailabilityScreen()),
          GoRoute(path: 'categories', builder: (context, state) => const CategoriesScreen()),
          GoRoute(path: 'units', builder: (context, state) => const UnitsScreen()),
          GoRoute(path: 'stocktakes', builder: (context, state) => const AdjustmentsScreen()),
          GoRoute(
            path: 'stocktakes/new',
            builder: (context, state) => const Scaffold(body: Text('new stocktake')),
          ),
          GoRoute(
            path: 'stocktakes/:adjustmentId',
            builder: (context, state) =>
                AdjustmentDetailScreen(adjustmentId: state.pathParameters['adjustmentId']!),
          ),
          GoRoute(
            path: 'items/new',
            builder: (context, state) => const Scaffold(body: Text('new item')),
          ),
          GoRoute(
            path: 'items/:itemId',
            builder: (context, state) => ItemDetailScreen(
              itemId: state.pathParameters['itemId']!,
              item: state.extra is Item ? state.extra! as Item : null,
              row: state.extra is StockBalance ? state.extra! as StockBalance : null,
            ),
            routes: <RouteBase>[
              GoRoute(
                path: 'edit',
                builder: (context, state) => const Scaffold(body: Text('edit item')),
              ),
            ],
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
        itemsRepositoryProvider.overrideWithValue(items ?? FakeItems()),
        stockRepositoryProvider.overrideWithValue(stock ?? FakeStock()),
        referenceRepositoryProvider.overrideWithValue(reference ?? FakeReference()),
        adjustmentsRepositoryProvider.overrideWithValue(adjustments ?? FakeAdjustments()),
        if (pickImage != null) itemImagePickerProvider.overrideWithValue(pickImage),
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
