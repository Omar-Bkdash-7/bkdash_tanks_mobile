import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../permissions/application/permissions_controller.dart';
import '../application/adjustments_controller.dart';
import '../application/stock_controllers.dart';
import '../domain/stock.dart';
import '../domain/stock_adjustment.dart';
import 'inventory_labels.dart';
import 'quantity_text.dart';

/// One adjustment document of S4.5, with the two actions a draft allows.
///
/// Confirming applies the count in one saga and is irreversible, so it asks for
/// a final confirmation and sends an idempotency key. Cancelling asks for a
/// reason for the same reason.
class AdjustmentDetailScreen extends ConsumerWidget {
  const AdjustmentDetailScreen({super.key, required this.adjustmentId});

  final String adjustmentId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final AsyncValue<StockAdjustment> adjustment = ref.watch(adjustmentProvider(adjustmentId));
    final bool canAdjust = ref.watch(permissionsProvider)?.can(Permission.inventoryAdjust) ?? false;

    return adjustment.when(
      loading: () => Scaffold(
        appBar: AppBar(title: Text(l10n.inventory_adjustmentTitle)),
        body: const BkdSkeletonList(itemCount: 5),
      ),
      error: (error, _) => Scaffold(
        appBar: AppBar(title: Text(l10n.inventory_adjustmentTitle)),
        body: error is NetworkFailure
            ? BkdOfflineState(onRetry: () => ref.invalidate(adjustmentProvider(adjustmentId)))
            : BkdErrorState(
                message: error is AppFailure ? error.message : null,
                supportCode: error is AppFailure ? error.correlationId : null,
                onRetry: () => ref.invalidate(adjustmentProvider(adjustmentId)),
              ),
      ),
      data: (document) {
        final Map<String, StockBalance> labels =
            ref.watch(balanceLabelsProvider).asData?.value ?? const <String, StockBalance>{};
        final bool draft = document.status == AdjustmentStatus.draft;

        return BkdDocumentScaffold(
          appBar: AppBar(title: Text(document.docNo)),
          number: document.docNo,
          status: adjustmentDocumentStatus(document.status),
          statusLabel: adjustmentStatusLabel(l10n, document.status),
          version: document.version,
          sections: <Widget>[
            BkdCard(
              child: Column(
                children: <Widget>[
                  BkdKeyValueRow(
                    label: l10n.inventory_adjustmentType,
                    value: adjustmentTypeLabel(l10n, document.type),
                  ),
                  BkdKeyValueRow(label: l10n.businessDate, value: document.businessDate.iso8601),
                  if (document.reason != null)
                    BkdKeyValueRow(label: l10n.inventory_reason, value: document.reason!),
                  if (document.cancelReason != null)
                    BkdKeyValueRow(
                      label: l10n.inventory_cancelReason,
                      value: document.cancelReason!,
                    ),
                ],
              ),
            ),
          ],
          lines: <Widget>[for (final line in document.lines) _LineCard(line: line, labels: labels)],
          totals: <BkdDocumentTotal>[
            BkdDocumentTotal(
              label: l10n.inventory_increases(document.increaseCount),
              value: '+${formatQuantity(document.totalIncrease)}',
            ),
            BkdDocumentTotal(
              label: l10n.inventory_decreases(document.decreaseCount),
              value: formatQuantity(document.totalDecrease),
            ),
          ],
          actions: canAdjust && draft
              ? <Widget>[
                  BkdButton(
                    key: const Key('adjustment_confirm'),
                    label: l10n.inventory_stocktakeConfirm,
                    icon: Icons.check_circle_outline,
                    expand: true,
                    onPressed: () => _confirm(context, ref, document),
                  ),
                  BkdButton(
                    key: const Key('adjustment_cancel'),
                    label: l10n.common_actionCancel,
                    variant: BkdButtonVariant.destructive,
                    expand: true,
                    onPressed: () => _cancel(context, ref, document),
                  ),
                ]
              : const <Widget>[],
        );
      },
    );
  }

  Future<void> _confirm(BuildContext context, WidgetRef ref, StockAdjustment document) async {
    final l10n = AppLocalizations.of(context);
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.inventory_stocktakeConfirmFinalTitle),
        content: Text(
          l10n.inventory_stocktakeConfirmFinalBodyFor(
            document.lines.length,
            formatQuantity(document.totalIncrease),
          ),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.common_actionCancel),
          ),
          FilledButton(
            key: const Key('adjustment_confirm_final'),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.inventory_stocktakeConfirm),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;

    try {
      final StockAdjustment result = await ref
          .read(adjustmentWritesProvider)
          .confirm(document.adjustmentId, idempotencyKey: BkdIdempotentIntent().key);
      if (!context.mounted) return;
      BkdSnackBars.success(context, l10n.inventory_stocktakeConfirmed(result.docNo));
      context.go(AppRoutes.stocktakes);
    } on AppFailure catch (failure) {
      if (!context.mounted) return;
      BkdSnackBars.error(context, ErrorMessageResolver(l10n).forFailure(failure));
    }
  }

  Future<void> _cancel(BuildContext context, WidgetRef ref, StockAdjustment document) async {
    final l10n = AppLocalizations.of(context);
    final String? reason = await showBkdReasonDialog(
      context: context,
      title: l10n.inventory_stocktakeCancelDraft,
      message: l10n.inventory_stocktakeCancelBody,
      confirmLabel: l10n.common_actionCancel,
    );
    if (reason == null || !context.mounted) return;

    try {
      final StockAdjustment result = await ref
          .read(adjustmentWritesProvider)
          .cancel(document.adjustmentId, reason: reason, idempotencyKey: BkdIdempotentIntent().key);
      if (!context.mounted) return;
      BkdSnackBars.success(context, l10n.inventory_stocktakeCancelled(result.docNo));
      context.go(AppRoutes.stocktakes);
    } on AppFailure catch (failure) {
      if (!context.mounted) return;
      BkdSnackBars.error(context, ErrorMessageResolver(l10n).forFailure(failure));
    }
  }
}

class _LineCard extends StatelessWidget {
  const _LineCard({required this.line, required this.labels});

  final AdjustmentLine line;
  final Map<String, StockBalance> labels;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final StockBalance? balance = labels[line.itemId];
    // UUIDs are 36 characters, but a test or a future id format may be shorter:
    // the fallback label must not read past the end of the id.
    final String shortId = line.itemId.length <= 8 ? line.itemId : line.itemId.substring(0, 8);
    final String name = balance?.name ?? shortId;

    return BkdCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  '$name${balance == null ? '' : ' · ${balance.sku}'}',
                  style: theme.textTheme.titleSmall,
                ),
              ),
              SignedQuantityText(line.deltaQty, emphasized: true),
            ],
          ),
          BkdKeyValueRow(label: l10n.inventory_systemQty, value: formatQuantity(line.systemQty)),
          BkdKeyValueRow(
            label: l10n.inventory_countedQty,
            value: line.countedQty == null ? '—' : formatQuantity(line.countedQty!),
          ),
          if (line.note != null && line.note!.isNotEmpty)
            Text(
              line.note!,
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
        ],
      ),
    );
  }
}
