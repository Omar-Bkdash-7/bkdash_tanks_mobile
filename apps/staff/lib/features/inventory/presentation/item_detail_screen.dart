import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:bkdash_money/bkdash_money.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../permissions/application/permissions_controller.dart';
import '../application/inventory_providers.dart';
import '../application/stock_controllers.dart';
import '../domain/item.dart';
import '../domain/item_write.dart';
import '../domain/stock.dart';
import 'inventory_labels.dart';
import 'item_actions.dart';
import 'quantity_text.dart';

/// One item with its three quantities (S4.1).
///
/// The contract has no `GET /v1/items/:id` and no `itemId` filter on
/// `GET /v1/stock/balances`, so the screen needs two sources:
///
/// - the row the caller opened (an [Item] from the list, or a [StockBalance]
///   from the balances view), which carries the identity;
/// - `POST /v1/stock/availability`, which carries the live quantities for an id.
///
/// A balance row also carries the unit, the minimum level and the cost, so it is
/// the only entry point that can edit the item (the form needs that baseline).
/// A cold link has neither row: it shows the SKU and the quantities.
class ItemDetailScreen extends ConsumerWidget {
  const ItemDetailScreen({super.key, required this.itemId, this.item, this.row});

  final String itemId;
  final Item? item;
  final StockBalance? row;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final AsyncValue<AvailabilityLine> live = ref.watch(itemAvailabilityProvider(itemId));
    final StockBalance? row = this.row;
    final Item? item = this.item;
    final bool canAdjust = ref.watch(permissionsProvider)?.can(Permission.inventoryAdjust) ?? false;
    final String title =
        row?.name ?? item?.name ?? live.asData?.value.sku ?? l10n.inventory_itemTitle;

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: <Widget>[
          IconButton(
            key: const Key('item_ledger'),
            tooltip: l10n.inventory_ledgerTitle,
            icon: const Icon(Icons.swap_vert),
            onPressed: () => context.push(AppRoutes.ledgerFor(itemId)),
          ),
          if (canAdjust && row != null)
            IconButton(
              key: const Key('item_actions'),
              tooltip: l10n.common_more,
              icon: const Icon(Icons.more_vert),
              onPressed: () => showItemActions(
                context: context,
                ref: ref,
                itemId: itemId,
                identity: ItemIdentity.ofBalance(row),
                row: row,
              ),
            ),
        ],
      ),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: live.when(
              loading: () => const BkdSkeletonList(itemCount: 4),
              error: (error, _) => error is NetworkFailure
                  ? BkdOfflineState(onRetry: () => ref.invalidate(itemAvailabilityProvider(itemId)))
                  : BkdErrorState(
                      message: error is AppFailure ? error.message : null,
                      supportCode: error is AppFailure ? error.correlationId : null,
                      onRetry: () => ref.invalidate(itemAvailabilityProvider(itemId)),
                    ),
              data: (live) => _Body(itemId: itemId, item: item, row: row, live: live),
            ),
          ),
        ),
      ),
    );
  }
}

class _Body extends ConsumerWidget {
  const _Body({required this.itemId, required this.item, required this.row, required this.live});

  final String itemId;
  final Item? item;
  final StockBalance? row;
  final AvailabilityLine live;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final StockBalance? row = this.row;
    final Item? item = this.item;
    final ItemType? type = row?.type ?? item?.type;
    final String sku = row?.sku ?? item?.sku ?? live.sku;
    final String? unitCode = row?.unitCode ?? item?.unitCode;
    final String subtitle = <String>[
      sku,
      if (row != null) '${row.unitName} (${row.unitCode})',
    ].join(' · ');

    final String? imageUrl = row?.imageUrl ?? item?.imageUrl;
    return ListView(
      padding: const EdgeInsets.all(BkdSpacing.md),
      children: <Widget>[
        if (imageUrl != null) ...<Widget>[
          BkdItemImage(
            key: const Key('item_detail_image'),
            url: imageUrl,
            width: double.infinity,
            height: 200,
            borderRadius: 16,
            fallbackIcon: Icons.inventory_2_outlined,
            semanticLabel: row?.name ?? item?.name ?? live.sku,
          ),
          const SizedBox(height: BkdSpacing.md),
        ],
        Row(
          children: <Widget>[
            Expanded(
              child: Text(
                row?.name ?? item?.name ?? live.sku,
                style: theme.textTheme.headlineSmall,
              ),
            ),
            if (type != null) BkdStatusChip(label: itemTypeLabel(l10n, type), tone: BkdTone.info),
          ],
        ),
        if (row?.nameEn != null)
          Text(
            row!.nameEn!,
            style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
        const SizedBox(height: BkdSpacing.xs),
        Text(
          subtitle,
          style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
        if (row == null) ...<Widget>[
          const SizedBox(height: BkdSpacing.xs),
          Text(
            l10n.inventory_itemOpenFromList,
            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
        ],
        const SizedBox(height: BkdSpacing.md),
        BkdSectionHeader(title: l10n.inventory_balancesTitle),
        BkdCard(
          child: Column(
            children: <Widget>[
              _QuantityRow(label: l10n.inventory_onHand, quantity: live.onHand, unit: unitCode),
              _QuantityRow(label: l10n.inventory_reserved, quantity: live.reserved, unit: unitCode),
              _QuantityRow(
                label: l10n.inventory_available,
                quantity: live.available,
                unit: unitCode,
                emphasized: true,
              ),
              if (row?.minStockLevel != null)
                BkdKeyValueRow(
                  label: l10n.inventory_minStockLevel,
                  value: '${row!.minStockLevel} ${row.unitCode}',
                ),
              if (row?.lowStock ?? false)
                Padding(
                  padding: const EdgeInsets.only(top: BkdSpacing.xs),
                  child: BkdStatusChip(label: l10n.inventory_lowStock, tone: BkdTone.warning),
                ),
              if (row?.valueBase != null) ...<Widget>[
                BkdKeyValueRow(
                  label: l10n.inventory_avgCost,
                  value: _cost(ref, row!.avgCostBase) ?? '—',
                ),
                BkdKeyValueRow(
                  label: l10n.inventory_stockValue,
                  value: _cost(ref, row.valueBase) ?? '—',
                  emphasized: true,
                ),
              ],
            ],
          ),
        ),
        if (row?.lastMovementAt != null) ...<Widget>[
          const SizedBox(height: BkdSpacing.sm),
          Text(
            l10n.inventory_lastMovement(_date(row!.lastMovementAt!)),
            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
        ],
        const SizedBox(height: BkdSpacing.lg),
        BkdButton(
          key: const Key('item_open_ledger'),
          label: l10n.inventory_ledgerForItem,
          icon: Icons.swap_vert,
          variant: BkdButtonVariant.secondary,
          expand: true,
          onPressed: () => context.push(AppRoutes.ledgerFor(itemId)),
        ),
      ],
    );
  }

  static String _date(DateTime instant) {
    final local = instant.toLocal();
    final month = local.month.toString().padLeft(2, '0');
    final day = local.day.toString().padLeft(2, '0');
    return '${local.year}-$month-$day';
  }

  static String? _cost(WidgetRef ref, String? amount) {
    if (amount == null) return null;
    return formatBaseAmount(ref, amount);
  }
}

class _QuantityRow extends StatelessWidget {
  const _QuantityRow({
    required this.label,
    required this.quantity,
    required this.unit,
    this.emphasized = false,
  });

  final String label;
  final Quantity quantity;

  /// Known from the row the caller opened; a cold link shows the number only.
  final String? unit;
  final bool emphasized;

  @override
  Widget build(BuildContext context) {
    final String amount = formatQuantity(quantity);
    return BkdKeyValueRow(
      label: label,
      value: unit == null ? amount : '$amount $unit',
      emphasized: emphasized,
    );
  }
}
