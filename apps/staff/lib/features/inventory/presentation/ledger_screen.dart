import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../permissions/application/permissions_controller.dart';
import '../application/inventory_providers.dart';
import '../application/paged_list.dart';
import '../application/stock_controllers.dart';
import '../domain/stock.dart';
import 'inventory_labels.dart';
import 'quantity_text.dart';

/// The stock ledger of S4.2: a signed quantity per movement, filtered by item,
/// kind and a date window.
///
/// A movement's quantity keeps its sign, and the sign is rendered as text on a
/// left-to-right run, so `-3` reads as minus three in Arabic too.
class LedgerScreen extends ConsumerStatefulWidget {
  const LedgerScreen({super.key, this.initialItemId});

  /// The item a deep link named; it scopes the whole ledger.
  final String? initialItemId;

  @override
  ConsumerState<LedgerScreen> createState() => _LedgerScreenState();
}

class _LedgerScreenState extends ConsumerState<LedgerScreen> {
  @override
  void initState() {
    super.initState();
    _applySoon();
  }

  @override
  void didUpdateWidget(covariant LedgerScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialItemId != oldWidget.initialItemId) _applySoon();
  }

  void _applySoon() {
    Future<void>.microtask(() {
      if (!mounted) return;
      final LedgerController controller = ref.read(ledgerControllerProvider.notifier);
      controller.apply(
        ref
            .read(ledgerControllerProvider)
            .query
            .copyWith(itemId: widget.initialItemId ?? '', clearFrom: true, clearTo: true),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final PagedState<StockMovement, LedgerQuery> state = ref.watch(ledgerControllerProvider);
    final LedgerController controller = ref.read(ledgerControllerProvider.notifier);
    final bool canRead = ref.watch(permissionsProvider)?.can(Permission.inventoryRead) ?? false;
    final LedgerQuery query = state.query;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.inventory_ledgerTitle)),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Column(
              children: <Widget>[
                _FilterBar(query: query, onChanged: controller.apply),
                Expanded(
                  child: BkdPagedList<StockMovement>(
                    items: state.items,
                    hasMore: state.hasMore,
                    loadingMore: state.loadingMore,
                    loadingFirstPage: state.loadingFirstPage,
                    forbidden: state.forbidden || !canRead,
                    errorMessage: state.errorMessage,
                    errorSupportCode: state.failure?.correlationId,
                    footerError: state.footerErrorMessage,
                    onRefresh: controller.refresh,
                    onLoadMore: controller.loadMore,
                    onRetryLoadMore: controller.loadMore,
                    onRetryError: controller.refresh,
                    empty: BkdEmptyState(
                      title: l10n.inventory_ledgerEmpty,
                      message: l10n.inventory_ledgerEmptyBody,
                      icon: Icons.swap_vert,
                    ),
                    itemBuilder: (context, movement) =>
                        _MovementRow(movement: movement, showCost: state.costsVisible),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FilterBar extends StatelessWidget {
  const _FilterBar({required this.query, required this.onChanged});

  final LedgerQuery query;
  final ValueChanged<LedgerQuery> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final String window = query.from == null && query.to == null
        ? l10n.inventory_anyDate
        : '${query.from?.iso8601 ?? '…'} → ${query.to?.iso8601 ?? '…'}';

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: BkdSpacing.md, vertical: BkdSpacing.xs),
      child: Row(
        children: <Widget>[
          ActionChip(
            key: const Key('ledger_dates'),
            avatar: const Icon(Icons.date_range, size: 18),
            label: Text(window),
            onPressed: () async {
              final DateTimeRange? range = await showDateRangePicker(
                context: context,
                firstDate: DateTime(2020),
                lastDate: DateTime(2100),
                initialDateRange: query.from != null && query.to != null
                    ? DateTimeRange(start: query.from!.asUtcInstant, end: query.to!.asUtcInstant)
                    : null,
              );
              if (range == null) return;
              onChanged(
                query.copyWith(
                  from: BusinessDate.fromDateTime(range.start),
                  to: BusinessDate.fromDateTime(range.end),
                ),
              );
            },
          ),
          if (query.from != null || query.to != null)
            Padding(
              padding: const EdgeInsetsDirectional.only(start: BkdSpacing.xxs),
              child: TextButton(
                onPressed: () => onChanged(query.copyWith(clearFrom: true, clearTo: true)),
                child: Text(l10n.inventory_anyDate),
              ),
            ),
          for (final type in MovementType.values)
            Padding(
              padding: const EdgeInsetsDirectional.only(start: BkdSpacing.xxs),
              child: FilterChip(
                key: Key('ledger_type_${type.wireName}'),
                label: Text(movementTypeLabel(l10n, type)),
                selected: query.type == type,
                onSelected: (selected) =>
                    onChanged(query.copyWith(type: selected ? type : null, clearType: !selected)),
              ),
            ),
          if (query.itemId != null && query.itemId!.isNotEmpty)
            Padding(
              padding: const EdgeInsetsDirectional.only(start: BkdSpacing.xxs),
              child: InputChip(
                label: Text(l10n.inventory_oneItem),
                onDeleted: () =>
                    onChanged(LedgerQuery(type: query.type, from: query.from, to: query.to)),
                deleteIcon: const Icon(Icons.close, size: 18),
              ),
            ),
          const SizedBox(width: BkdSpacing.md),
        ],
      ),
    );
  }
}

class _MovementRow extends ConsumerWidget {
  const _MovementRow({required this.movement, required this.showCost});

  final StockMovement movement;
  final bool showCost;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final String? value = showCost && movement.valueBase != null
        ? formatBaseAmount(ref, movement.valueBase!)
        : null;

    return Padding(
      padding: const EdgeInsets.only(bottom: BkdSpacing.xs),
      child: BkdCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(movement.name, style: theme.textTheme.titleSmall),
                      Text(
                        '${movement.sku} · ${movement.businessDate.iso8601}'
                        ' · ${movementTypeLabel(l10n, movement.type)}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                SignedQuantityText(movement.quantity, emphasized: true),
              ],
            ),
            const SizedBox(height: BkdSpacing.xxs),
            BkdKeyValueRow(
              label: l10n.inventory_balanceAfter,
              value: formatQuantity(movement.balanceAfter),
            ),
            if (value != null) BkdKeyValueRow(label: l10n.inventory_value, value: value),
            if (movement.note != null && movement.note!.isNotEmpty)
              Text(
                movement.note!,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
