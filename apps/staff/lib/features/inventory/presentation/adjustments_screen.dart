import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../permissions/application/permissions_controller.dart';
import '../application/adjustments_controller.dart';
import '../application/paged_list.dart';
import '../domain/stock_adjustment.dart';
import 'inventory_labels.dart';

/// The adjustment documents of S4.5, filtered by status.
class AdjustmentsScreen extends ConsumerWidget {
  const AdjustmentsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final PagedState<StockAdjustment, AdjustmentsQuery> state = ref.watch(
      adjustmentsControllerProvider,
    );
    final AdjustmentsController controller = ref.read(adjustmentsControllerProvider.notifier);
    final bool canAdjust = ref.watch(permissionsProvider)?.can(Permission.inventoryAdjust) ?? false;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.inventory_adjustmentsTitle)),
      floatingActionButton: canAdjust
          ? FloatingActionButton.extended(
              key: const Key('stocktake_new'),
              onPressed: () => context.push(AppRoutes.stocktakeNew),
              icon: const Icon(Icons.playlist_add_check),
              label: Text(l10n.inventory_stocktakeNew),
            )
          : null,
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: BkdPagedList<StockAdjustment>(
              items: state.items,
              hasMore: state.hasMore,
              loadingMore: state.loadingMore,
              loadingFirstPage: state.loadingFirstPage,
              forbidden: state.forbidden || !canAdjust,
              errorMessage: state.errorMessage,
              errorSupportCode: state.failure?.correlationId,
              footerError: state.footerErrorMessage,
              filters: <BkdFilterOption>[
                for (final status in AdjustmentStatus.values)
                  BkdFilterOption(id: status.wireName, label: adjustmentStatusLabel(l10n, status)),
              ],
              selectedFilters: <String>{
                if (state.query.status != null) state.query.status!.wireName,
              },
              onFiltersChanged: (ids) =>
                  controller.setStatus(ids.isEmpty ? null : AdjustmentStatus.tryParse(ids.first)),
              onRefresh: controller.refresh,
              onLoadMore: controller.loadMore,
              onRetryLoadMore: controller.loadMore,
              onRetryError: controller.refresh,
              empty: BkdEmptyState(
                title: l10n.inventory_adjustmentsEmpty,
                message: l10n.inventory_adjustmentsEmptyBody,
                icon: Icons.playlist_add_check,
              ),
              itemBuilder: (context, adjustment) => _AdjustmentRow(adjustment: adjustment),
            ),
          ),
        ),
      ),
    );
  }
}

class _AdjustmentRow extends StatelessWidget {
  const _AdjustmentRow({required this.adjustment});

  final StockAdjustment adjustment;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: BkdSpacing.xs),
      child: BkdCard(
        padding: EdgeInsets.zero,
        child: BkdListTile(
          key: Key('adjustment_${adjustment.adjustmentId}'),
          title: adjustment.docNo,
          subtitle:
              '${adjustmentTypeLabel(l10n, adjustment.type)}'
              ' · ${adjustment.businessDate.iso8601}'
              ' · ${l10n.inventory_adjustmentLineCount(adjustment.lines.length)}',
          trailing: BkdStatusChip(
            label: adjustmentStatusLabel(l10n, adjustment.status),
            tone: adjustmentStatusTone(adjustment.status),
          ),
          onTap: () => context.push(AppRoutes.stocktake(adjustment.adjustmentId)),
        ),
      ),
    );
  }
}
