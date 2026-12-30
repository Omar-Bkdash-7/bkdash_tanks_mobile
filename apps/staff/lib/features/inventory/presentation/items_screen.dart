import 'package:bkdash_auth/bkdash_auth.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../permissions/application/permissions_controller.dart';
import '../application/items_controller.dart';
import '../application/paged_list.dart';
import '../application/reference_controller.dart';
import '../domain/item.dart';
import '../domain/item_write.dart';
import 'inventory_labels.dart';

/// The items list of design/04 (S4.1): search, the kind and category chips,
/// paging, and the empty and forbidden states.
///
/// The screen owns only the search field; the query lives in [ItemsController],
/// so a chip and a new search can never race each other. A deep link may carry
/// `type` and `categoryId`, which the router parses and this screen applies
/// once, before the first read leaves.
class ItemsScreen extends ConsumerStatefulWidget {
  const ItemsScreen({super.key, this.initialType, this.initialCategoryId});

  /// The kind a `/inventory?type=` deep link named.
  final ItemType? initialType;

  /// The category a `/inventory?categoryId=` deep link named.
  final String? initialCategoryId;

  @override
  ConsumerState<ItemsScreen> createState() => _ItemsScreenState();
}

class _ItemsScreenState extends ConsumerState<ItemsScreen> {
  late final TextEditingController _search = TextEditingController(
    text: ref.read(itemsControllerProvider).query.search,
  );

  @override
  void initState() {
    super.initState();
    _applyRouteFiltersSoon();
  }

  @override
  void didUpdateWidget(covariant ItemsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialType != oldWidget.initialType ||
        widget.initialCategoryId != oldWidget.initialCategoryId) {
      _applyRouteFiltersSoon();
    }
  }

  /// Riverpod forbids touching a provider in initState; the microtask runs after
  /// the first frame, and the controller folds it into the queued first read.
  void _applyRouteFiltersSoon() {
    Future<void>.microtask(() {
      if (!mounted) return;
      ref
          .read(itemsControllerProvider.notifier)
          .applyRouteFilters(type: widget.initialType, categoryId: widget.initialCategoryId);
    });
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final Permissions? permissions = ref.watch(permissionsProvider);
    final PagedState<Item, ItemsQuery> state = ref.watch(itemsControllerProvider);
    final ItemsController controller = ref.read(itemsControllerProvider.notifier);
    final List<ItemCategory> categories =
        ref.watch(itemCategoriesProvider).asData?.value ?? const <ItemCategory>[];
    final bool canAdjust = permissions?.can(Permission.inventoryAdjust) ?? false;
    final bool canRead = permissions?.can(Permission.inventoryRead) ?? false;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.inventory_title),
        actions: <Widget>[
          if (canRead)
            IconButton(
              key: const Key('inventory_balances'),
              tooltip: l10n.inventory_balancesTitle,
              icon: const Icon(Icons.inventory_outlined),
              onPressed: () => context.push(AppRoutes.balances),
            ),
          if (canRead)
            IconButton(
              key: const Key('inventory_ledger'),
              tooltip: l10n.inventory_ledgerTitle,
              icon: const Icon(Icons.swap_vert),
              onPressed: () => context.push(AppRoutes.ledger),
            ),
          if (canRead)
            IconButton(
              key: const Key('inventory_availability'),
              tooltip: l10n.inventory_availabilityTitle,
              icon: const Icon(Icons.fact_check_outlined),
              onPressed: () => context.push(AppRoutes.availability),
            ),
          if (canRead || canAdjust)
            PopupMenuButton<String>(
              key: const Key('inventory_more'),
              onSelected: (value) => context.push(switch (value) {
                'categories' => AppRoutes.categories,
                'units' => AppRoutes.units,
                _ => AppRoutes.stocktakes,
              }),
              itemBuilder: (context) => <PopupMenuEntry<String>>[
                PopupMenuItem<String>(
                  value: 'categories',
                  child: Text(l10n.inventory_categoriesTitle),
                ),
                PopupMenuItem<String>(value: 'units', child: Text(l10n.inventory_unitsTitle)),
                PopupMenuItem<String>(
                  value: 'stocktakes',
                  child: Text(l10n.inventory_adjustmentsTitle),
                ),
              ],
            ),
        ],
      ),
      floatingActionButton: canAdjust
          ? FloatingActionButton.extended(
              key: const Key('inventory_item_new'),
              onPressed: () => context.push(AppRoutes.itemNew),
              icon: const Icon(Icons.add_box_outlined),
              label: Text(l10n.inventory_itemNew),
            )
          : null,
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: BkdPagedList<Item>(
              items: state.items,
              hasMore: state.hasMore,
              loadingMore: state.loadingMore,
              loadingFirstPage: state.loadingFirstPage,
              forbidden: state.forbidden || !canRead,
              errorMessage: state.errorMessage,
              errorSupportCode: state.failure?.correlationId,
              footerError: state.footerErrorMessage,
              searchController: _search,
              searchHint: l10n.inventory_searchHint,
              onSearchChanged: controller.search,
              filters: _filters(l10n, categories),
              selectedFilters: _selected(state.query),
              onFiltersChanged: controller.applyFilters,
              onRefresh: controller.refresh,
              onLoadMore: controller.loadMore,
              onRetryLoadMore: controller.loadMore,
              onRetryError: controller.refresh,
              empty: BkdEmptyState(
                title: l10n.inventory_itemsEmpty,
                message: l10n.inventory_itemsEmptyBody,
                icon: Icons.category_outlined,
              ),
              itemBuilder: (context, item) => _ItemRow(item: item),
            ),
          ),
        ),
      ),
    );
  }

  List<BkdFilterOption> _filters(AppLocalizations l10n, List<ItemCategory> categories) =>
      <BkdFilterOption>[
        for (final type in ItemType.values)
          BkdFilterOption(id: 'type:${type.wireName}', label: itemTypeLabel(l10n, type)),
        for (final category in categories)
          BkdFilterOption(id: 'category:${category.categoryId}', label: category.name),
      ];

  Set<String> _selected(ItemsQuery query) => <String>{
    if (query.type != null) 'type:${query.type!.wireName}',
    if (query.categoryId != null) 'category:${query.categoryId}',
  };
}

class _ItemRow extends StatelessWidget {
  const _ItemRow({required this.item});

  final Item item;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: BkdSpacing.xs),
      child: BkdCard(
        padding: EdgeInsets.zero,
        child: BkdListTile(
          leading: BkdItemImage(
            key: Key('item_image_${item.itemId}'),
            url: item.imageUrl,
            size: 44,
            fallbackIcon: _icon(item.type),
            semanticLabel: item.name,
          ),
          title: item.name,
          subtitle:
              '${item.sku} · ${itemTypeLabel(l10n, item.type)} · ${item.unitCode}'
              '${item.isActive ? '' : ' · ${l10n.inventory_itemArchived}'}',
          trailing: const Icon(Icons.chevron_right),
          onTap: () => context.go(AppRoutes.item(item.itemId), extra: item),
        ),
      ),
    );
  }

  static IconData _icon(ItemType type) => switch (type) {
    ItemType.rawMaterial => Icons.grain,
    ItemType.consumable => Icons.conveyor_belt,
    ItemType.finishedGood => Icons.widgets_outlined,
    ItemType.tradedGood => Icons.shopping_bag_outlined,
  };
}
