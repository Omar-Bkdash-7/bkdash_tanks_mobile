import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../application/invoices_controller.dart';
import '../domain/invoice.dart';
import 'amount_text.dart';
import 'invoice_labels.dart';
import 'order_labels.dart';

/// One invoice with its lines and totals (S2.5).
///
/// The screen is read-only: confirm and cancel are S2.6, and a `DRAFT` says so
/// instead of offering a button that would not finish the saga.
class InvoiceDetailScreen extends ConsumerWidget {
  const InvoiceDetailScreen({super.key, required this.invoiceId});

  final String invoiceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final AsyncValue<Invoice> invoice = ref.watch(invoiceProvider(invoiceId));

    return Scaffold(
      appBar: AppBar(
        title: Text(switch (invoice) {
          AsyncData<Invoice>(:final value) => value.invoiceNo,
          _ => l10n.invoices_title,
        }),
      ),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: switch (invoice) {
              AsyncData<Invoice>(:final value) => _Body(invoice: value),
              AsyncError<Invoice>(:final error) => BkdAsyncView<Invoice>(
                state: error is ForbiddenFailure
                    ? const BkdAsyncForbidden<Invoice>()
                    : BkdAsyncFailure<Invoice>(
                        error is AppFailure ? error : const UnknownFailure(),
                        onRetry: () => ref.invalidate(invoiceProvider(invoiceId)),
                      ),
                builder: (context, value) => _Body(invoice: value),
              ),
              _ => const BkdSkeletonList(itemCount: 8),
            },
          ),
        ),
      ),
    );
  }
}

final class _Body extends ConsumerWidget {
  const _Body({required this.invoice});

  final Invoice invoice;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return ListView(
      padding: const EdgeInsets.all(BkdSpacing.md),
      children: <Widget>[
        Text(invoice.customerName, style: theme.textTheme.headlineSmall),
        const SizedBox(height: BkdSpacing.xxs),
        Text(
          '${invoice.invoiceDate.iso8601} · ${invoice.currency} · '
          '${l10n.invoices_rate}: ${invoice.fxRate}',
          style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
        const SizedBox(height: BkdSpacing.sm),
        Wrap(
          spacing: BkdSpacing.xxs,
          runSpacing: BkdSpacing.xxs,
          children: <Widget>[
            BkdStatusChip(
              label: invoiceStatusLabel(l10n, invoice.status),
              tone: invoiceStatusTone(invoice.status),
            ),
            BkdStatusChip(
              label: invoicePaymentLabel(l10n, invoice.paymentStatus),
              tone: invoicePaymentTone(invoice.paymentStatus),
            ),
            BkdStatusChip(
              label: invoiceDeliveryLabel(l10n, invoice.deliveryStatus),
              tone: BkdTone.neutral,
            ),
          ],
        ),
        if (invoice.stockError != null) ...<Widget>[
          const SizedBox(height: BkdSpacing.sm),
          BkdCard(
            child: Row(
              children: <Widget>[
                Icon(Icons.warning_amber_rounded, color: theme.colorScheme.error),
                const SizedBox(width: BkdSpacing.xs),
                Expanded(child: Text(invoice.stockError!)),
              ],
            ),
          ),
        ],
        const SizedBox(height: BkdSpacing.md),
        BkdCard(
          child: Column(
            children: <Widget>[
              BkdKeyValueRow(
                label: l10n.invoices_deliveryMethod,
                value: deliveryMethodLabel(l10n, invoice.deliveryMethod),
              ),
              if (invoice.dueDate != null)
                BkdKeyValueRow(label: l10n.invoices_dueDate, value: invoice.dueDate!.iso8601),
              if (invoice.orderId != null)
                BkdKeyValueRow(label: l10n.invoices_order, value: invoice.orderId!),
            ],
          ),
        ),
        if (invoice.orderId != null) ...<Widget>[
          const SizedBox(height: BkdSpacing.xs),
          BkdButton(
            key: const Key('invoice_open_order'),
            label: l10n.invoices_openOrder,
            icon: Icons.receipt_long_outlined,
            variant: BkdButtonVariant.secondary,
            onPressed: () => context.go(AppRoutes.order(invoice.orderId!)),
          ),
        ],
        const SizedBox(height: BkdSpacing.lg),
        BkdSectionHeader(title: l10n.invoices_lines),
        const SizedBox(height: BkdSpacing.xs),
        for (final line in invoice.lines)
          Padding(
            padding: const EdgeInsets.only(bottom: BkdSpacing.xs),
            child: BkdCard(
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(line.itemName, style: theme.textTheme.titleSmall),
                        Text(
                          '${line.itemSku} · ${line.quantity.toApiString()} ${line.unitCode}'
                          ' · ${line.unitPrice.toApiString()}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text('${invoice.currency} ${line.lineTotal}'),
                ],
              ),
            ),
          ),
        const SizedBox(height: BkdSpacing.md),
        BkdCard(
          child: Column(
            children: <Widget>[
              BkdKeyValueRow(
                label: l10n.invoices_subtotal,
                value: '${invoice.currency} ${invoice.subtotal}',
              ),
              BkdKeyValueRow(
                label: l10n.invoices_discount,
                value: '${invoice.currency} ${invoice.discountAmount}',
              ),
              BkdKeyValueRow(
                label: l10n.invoices_tax,
                value: '${invoice.currency} ${invoice.taxAmount}',
              ),
              BkdKeyValueRow(
                label: l10n.invoices_deliveryFee,
                value: '${invoice.currency} ${invoice.deliveryFee}',
              ),
              BkdKeyValueRow(
                label: l10n.invoices_total,
                value: '${invoice.currency} ${invoice.total}',
              ),
              BkdKeyValueRow(
                label: l10n.invoices_totalBase,
                value: formatBaseAmount(ref, invoice.totalBase),
              ),
              BkdKeyValueRow(
                label: l10n.invoices_paid,
                value: '${invoice.currency} ${invoice.paidAmount}',
              ),
            ],
          ),
        ),
        if (invoice.note != null) ...<Widget>[
          const SizedBox(height: BkdSpacing.xs),
          BkdCard(child: Text('${l10n.invoices_note}: ${invoice.note}')),
        ],
        if (invoice.isDraft) ...<Widget>[
          const SizedBox(height: BkdSpacing.md),
          Text(
            l10n.invoices_draftNote,
            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
        ],
      ],
    );
  }
}
