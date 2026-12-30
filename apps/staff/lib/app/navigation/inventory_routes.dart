import 'package:go_router/go_router.dart';

import '../../features/inventory/domain/item.dart';
import '../../features/inventory/domain/stock.dart';
import '../../features/inventory/presentation/adjustment_detail_screen.dart';
import '../../features/inventory/presentation/adjustments_screen.dart';
import '../../features/inventory/presentation/availability_screen.dart';
import '../../features/inventory/presentation/balances_screen.dart';
import '../../features/inventory/presentation/categories_screen.dart';
import '../../features/inventory/presentation/item_detail_screen.dart';
import '../../features/inventory/presentation/item_form_screen.dart';
import '../../features/inventory/presentation/items_screen.dart';
import '../../features/inventory/presentation/ledger_screen.dart';
import '../../features/inventory/presentation/stocktake_screen.dart';
import '../../features/inventory/presentation/units_screen.dart';
import '../routes.dart';

/// The inventory branch: items, balances, the ledger, availability, categories
/// and the stocktake documents.
StatefulShellBranch inventoryBranch() => StatefulShellBranch(
  routes: <RouteBase>[
    GoRoute(
      path: AppRoutes.inventory,
      builder: (context, state) => state.uri.queryParameters['action'] == 'stock-check'
          ? const AvailabilityScreen()
          : ItemsScreen(
              initialType: ItemType.tryParse(state.uri.queryParameters['type']),
              initialCategoryId: state.uri.queryParameters['categoryId'],
            ),
      routes: <RouteBase>[
        // The static segments come before the `:itemId` route that
        // would otherwise swallow them.
        GoRoute(path: 'items/new', builder: (context, state) => const ItemFormScreen()),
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
              builder: (context, state) => ItemFormScreen(
                itemId: state.pathParameters['itemId']!,
                initialRow: state.extra is StockBalance ? state.extra! as StockBalance : null,
              ),
            ),
          ],
        ),
        GoRoute(path: 'balances', builder: (context, state) => const BalancesScreen()),
        GoRoute(
          path: 'ledger',
          builder: (context, state) =>
              LedgerScreen(initialItemId: state.uri.queryParameters['itemId']),
        ),
        GoRoute(path: 'availability', builder: (context, state) => const AvailabilityScreen()),
        GoRoute(path: 'categories', builder: (context, state) => const CategoriesScreen()),
        GoRoute(path: 'units', builder: (context, state) => const UnitsScreen()),
        GoRoute(
          path: 'stocktakes',
          builder: (context, state) => const AdjustmentsScreen(),
          routes: <RouteBase>[
            GoRoute(path: 'new', builder: (context, state) => const StocktakeScreen()),
            GoRoute(
              path: ':adjustmentId',
              builder: (context, state) =>
                  AdjustmentDetailScreen(adjustmentId: state.pathParameters['adjustmentId']!),
            ),
          ],
        ),
      ],
    ),
  ],
);
