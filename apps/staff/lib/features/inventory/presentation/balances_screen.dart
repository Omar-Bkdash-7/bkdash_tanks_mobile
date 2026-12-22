import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../permissions/application/permissions_controller.dart';
import '../application/inventory_providers.dart';
import '../application/paged_list.dart';
import '../application/stock_controllers.dart';
import '../domain/stock.dart';
import 'quantity_text.dart';

/// The balances view of S4.2: on hand, reserved and available per item, a
/// low-stock mark on the rows that need it, and the base-currency cost when the
/// server includes it.
///
/// Cost fields are rendered only when the answer says `costsVisible`; the app
/// never guesses from a permission, so a caller without `costs:read` sees no
/// empty money column.
class BalancesScreen extends ConsumerWidget {
  const BalancesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final PagedState<StockBalance, BalancesQuery> state = ref.watch(balancesControllerProvider);
    final BalancesController controller = ref.read(balancesControllerProvider.notifier);
    final bool canRead = ref.watch(permissionsProvider)?.can(Permission.inventoryRead) ?? false;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.inventory_balancesTitle)),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: BkdPagedList<StockBalance>(
              items: state.items,
              hasMore: state.hasMore,
              loadingMore: state.loadingMore,
              loadingFirstPage: state.loadingFirstPage,
              forbidden: state.forbidden || !canRead,
              errorMessage: state.errorMessage,
              errorSupportCode: state.failure?.correlationId,
              footerError: state.footerErrorMessage,
              filters: <BkdFilterOption>[
                BkdFilterOption(id: 'low', label: l10n.inventory_lowStockOnly),
              ],
              selectedFilters: <String>{if (state.query.lowStockOnly) 'low'},
              onFiltersChanged: (ids) => controller.setLowStockOnly(ids.contains('low')),
              onRefresh: controller.refresh,
              onLoadMore: controller.loadMore,
              onRetryLoadMore: controller.loadMore,
              onRetryError: controller.refresh,
              empty: BkdEmptyState(
                title: l10n.inventory_balancesEmpty,
                message: l10n.inventory_balancesEmptyBody,
                icon: Icons.inventory_outlined,
              ),
              itemBuilder: (context, balance) =>
                  _BalanceRow(balance: balance, showCost: state.costsVisible),
            ),
          ),
        ),
      ),
    );
  }
}

class _BalanceRow extends ConsumerWidget {
  const _BalanceRow({required this.balance, required this.showCost});

  final StockBalance balance;
  final bool showCost;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final String? value = showCost && balance.valueBase != null
        ? formatBaseAmount(ref, balance.valueBase!)
        : null;

    return Padding(
      padding: const EdgeInsets.only(bottom: BkdSpacing.xs),
      child: BkdCard(
        child: InkWell(
          onTap: () => context.push(AppRoutes.item(balance.itemId), extra: balance),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  BkdItemImage(
                    key: Key('balance_image_${balance.itemId}'),
                    url: balance.imageUrl,
                    size: 44,
                    semanticLabel: balance.name,
                  ),
                  const SizedBox(width: BkdSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(balance.name, style: theme.textTheme.titleSmall),
                        Text(
                          '${balance.sku} · ${balance.unitCode}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (balance.lowStock)
                    BkdStatusChip(label: l10n.inventory_lowStock, tone: BkdTone.warning),
                ],
              ),
              const SizedBox(height: BkdSpacing.xs),
              BkdKeyValueRow(
                label: l10n.inventory_onHand,
                value: '${formatQuantity(balance.onHand)} ${balance.unitCode}',
              ),
              BkdKeyValueRow(
                label: l10n.inventory_reserved,
                value: '${formatQuantity(balance.reserved)} ${balance.unitCode}',
              ),
              BkdKeyValueRow(
                label: l10n.inventory_available,
                value: '${formatQuantity(balance.available)} ${balance.unitCode}',
                emphasized: true,
              ),
              if (value != null) BkdKeyValueRow(label: l10n.inventory_stockValue, value: value),
            ],
          ),
        ),
      ),
    );
  }
}
