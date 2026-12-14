import 'package:bkdash_auth/bkdash_auth.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../permissions/application/permissions_controller.dart';
import '../../sales/presentation/amount_text.dart';
import '../application/purchase_invoice_transitions.dart';
import '../application/purchase_invoices_controller.dart';
import '../application/suppliers_controller.dart';
import '../domain/purchase_invoice.dart';
import '../domain/supplier.dart';
import 'purchase_labels.dart';

/// One purchase invoice (S5.2): its totals, its lines, and the confirm, cancel,
/// retry and edit actions its state allows.
///
/// The unit costs and the base total appear only to a caller with `costs:read`:
/// the server hides the numbers, and the screen must not invent them from the
/// document total.
class PurchaseInvoiceDetailScreen extends ConsumerWidget {
  const PurchaseInvoiceDetailScreen({super.key, required this.invoiceId});

  final String invoiceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final AsyncValue<PurchaseInvoice> invoice = ref.watch(purchaseInvoiceProvider(invoiceId));

    return Scaffold(
      appBar: AppBar(title: Text(l10n.purchase_title)),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: switch (invoice) {
              AsyncData<PurchaseInvoice>(:final value) => _Body(invoice: value),
              AsyncError<PurchaseInvoice>(:final error) => Padding(
                padding: const EdgeInsets.all(BkdSpacing.lg),
                child: BkdAsyncView<PurchaseInvoice>(
                  state: error is ForbiddenFailure
                      ? const BkdAsyncForbidden<PurchaseInvoice>()
                      : BkdAsyncFailure<PurchaseInvoice>(
                          error is AppFailure ? error : const UnknownFailure(),
                          onRetry: () => ref.invalidate(purchaseInvoiceProvider(invoiceId)),
                        ),
                  builder: (context, value) => const SizedBox.shrink(),
                ),
              ),
              _ => const BkdSkeletonList(itemCount: 6),
            },
          ),
        ),
      ),
    );
  }
}

final class _Body extends ConsumerStatefulWidget {
  const _Body({required this.invoice});

  final PurchaseInvoice invoice;

  @override
  ConsumerState<_Body> createState() => _BodyState();
}

class _BodyState extends ConsumerState<_Body> {
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final PurchaseInvoice invoice = widget.invoice;
    final Permissions? permissions = ref.watch(permissionsProvider);
    final bool canWrite = permissions?.can(Permission.procurementWrite) ?? false;
    final bool canSeeCosts = permissions?.can(Permission.costsRead) ?? false;
    final String? supplierName = switch (ref.watch(supplierProvider(invoice.supplierId))) {
      AsyncData<Supplier>(:final value) => value.name,
      _ => null,
    };

    return ListView(
      padding: const EdgeInsets.all(BkdSpacing.md),
      children: <Widget>[
        BkdCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(invoice.docNo, style: Theme.of(context).textTheme.titleMedium),
                  ),
                  BkdStatusChip(
                    label: purchaseStatusLabel(l10n, invoice.status),
                    tone: purchaseStatusTone(invoice.status),
                  ),
                ],
              ),
              const SizedBox(height: BkdSpacing.xs),
              Wrap(
                spacing: BkdSpacing.xxs,
                runSpacing: BkdSpacing.xxs,
                children: <Widget>[
                  BkdStatusChip(
                    label: purchaseInventoryLabel(l10n, invoice.inventoryStatus),
                    tone: purchaseInventoryTone(invoice.inventoryStatus),
                  ),
                  BkdStatusChip(
                    label: purchasePaymentLabel(l10n, invoice.paymentStatus),
                    tone: purchasePaymentTone(invoice.paymentStatus),
                  ),
                ],
              ),
              const SizedBox(height: BkdSpacing.sm),
              BkdKeyValueRow(
                label: l10n.purchase_supplier,
                value: supplierName ?? invoice.supplierId,
              ),
              BkdKeyValueRow(label: l10n.purchase_date, value: invoice.invoiceDate.iso8601),
              if (invoice.dueDate case final BusinessDate due)
                BkdKeyValueRow(label: l10n.purchase_dueDate, value: due.iso8601),
              if (invoice.supplierInvoiceNo case final String number)
                BkdKeyValueRow(label: l10n.purchase_supplierInvoiceNo, value: number),
              BkdKeyValueRow(label: l10n.purchase_currency, value: invoice.currency),
              BkdKeyValueRow(label: l10n.purchase_fxRate, value: invoice.fxRate),
              BkdKeyValueRow(
                label: l10n.purchase_subtotal,
                value: formatAmountWithCurrency(ref, invoice.subtotal, invoice.currency),
              ),
              BkdKeyValueRow(
                label: l10n.purchase_tax,
                value: formatAmountWithCurrency(ref, invoice.taxAmount, invoice.currency),
              ),
              BkdKeyValueRow(
                label: l10n.purchase_total,
                value: formatAmountWithCurrency(ref, invoice.total, invoice.currency),
                emphasized: true,
              ),
              if (canSeeCosts)
                BkdKeyValueRow(
                  label: l10n.purchase_totalBase,
                  value: formatBaseAmount(ref, invoice.totalBase),
                ),
              BkdKeyValueRow(
                label: l10n.purchase_paid,
                value: formatAmountWithCurrency(ref, invoice.paidAmount, invoice.currency),
              ),
              if (invoice.note case final String note)
                BkdKeyValueRow(label: l10n.purchase_note, value: note),
            ],
          ),
        ),
        if (invoice.inventoryError case final String reason) ...<Widget>[
          const SizedBox(height: BkdSpacing.sm),
          BkdCard(
            child: BkdKeyValueRow(label: l10n.purchase_stockError, value: reason),
          ),
        ],
        BkdSectionHeader(title: l10n.purchase_lines),
        BkdCard(
          child: Column(
            children: <Widget>[
              for (final line in invoice.lines)
                BkdListTile(
                  key: Key('purchase_line_${line.lineId}'),
                  title: line.itemName,
                  subtitle:
                      '${line.itemSku} · '
                      '${line.quantity.toApiString()} ${line.unitCode}'
                      '${canSeeCosts ? ' · ${line.unitCost}' : ''}',
                  trailing: Text(
                    formatAmountWithCurrency(ref, line.lineTotal, invoice.currency),
                    style: BkdTextStyles.of(context).numericMedium,
                  ),
                ),
            ],
          ),
        ),
        if (canWrite) ...<Widget>[
          const SizedBox(height: BkdSpacing.lg),
          if (invoice.isDraft)
            BkdButton(
              key: const Key('purchase_edit'),
              label: l10n.purchase_edit,
              icon: Icons.edit_outlined,
              variant: BkdButtonVariant.secondary,
              expand: true,
              onPressed: _busy
                  ? null
                  : () => context.push(AppRoutes.purchaseInvoiceEdit(invoice.invoiceId)),
            ),
          if (invoice.isDraft) const SizedBox(height: BkdSpacing.xs),
          if (invoice.isDraft)
            BkdButton(
              key: const Key('purchase_confirm'),
              label: l10n.purchase_confirm,
              icon: Icons.check_circle_outline,
              expand: true,
              onPressed: _busy ? null : _confirm,
            ),
          if (invoice.canRetry) ...<Widget>[
            const SizedBox(height: BkdSpacing.xs),
            BkdButton(
              key: const Key('purchase_retry'),
              label: l10n.purchase_retry,
              icon: Icons.replay_outlined,
              expand: true,
              onPressed: _busy ? null : _retry,
            ),
          ],
          if (!invoice.isDraft && invoice.status != PurchaseInvoiceStatus.cancelled) ...<Widget>[
            const SizedBox(height: BkdSpacing.xs),
            BkdButton(
              key: const Key('purchase_cancel'),
              label: l10n.purchase_cancel,
              icon: Icons.cancel_outlined,
              variant: BkdButtonVariant.secondary,
              expand: true,
              onPressed: _busy ? null : _cancel,
            ),
          ],
        ],
      ],
    );
  }

  /// Confirms after one confirmation; the key is stored in the tray before the
  /// request leaves, so a kill mid-flight leaves a record to check or retry.
  Future<void> _confirm() async {
    final l10n = AppLocalizations.of(context);
    final bool? confirmed = await _ask(
      title: l10n.purchase_confirmTitle,
      body: l10n.purchase_confirmBody,
      confirmKey: const Key('purchase_confirm_yes'),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _busy = true);
    final BkdIdempotentIntent intent = BkdIdempotentIntent();
    try {
      await intent.run((key) {
        return ref
            .read(purchaseInvoiceTransitionsProvider)
            .confirm(
              widget.invoice.invoiceId,
              title: widget.invoice.docNo,
              amountLabel: widget.invoice.total,
              idempotencyKey: key,
            );
      });
      if (!mounted) return;
      BkdSnackBars.success(context, l10n.purchase_confirmed);
    } on AppFailure catch (failure) {
      if (!mounted) return;
      BkdSnackBars.error(
        context,
        ErrorMessageResolver(l10n).forFailure(failure, includeSupportCode: false),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _cancel() async {
    final l10n = AppLocalizations.of(context);
    // The contract's route accepts an optional reason, so the destructive
    // action asks for one exactly like the sales invoice cancel does.
    final String? reason = await showBkdReasonDialog(
      context: context,
      title: l10n.purchase_cancelTitle,
      message: l10n.purchase_cancelBody,
      confirmLabel: l10n.purchase_cancel,
    );
    if (reason == null || !mounted) return;

    setState(() => _busy = true);
    try {
      final BkdIdempotentIntent intent = BkdIdempotentIntent();
      await intent.run((key) {
        return ref
            .read(purchaseInvoiceTransitionsProvider)
            .cancel(widget.invoice.invoiceId, reason: reason, idempotencyKey: key);
      });
      if (!mounted) return;
      BkdSnackBars.success(context, l10n.purchase_cancelled);
    } on AppFailure catch (failure) {
      if (!mounted) return;
      BkdSnackBars.error(
        context,
        ErrorMessageResolver(l10n).forFailure(failure, includeSupportCode: false),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _retry() async {
    final l10n = AppLocalizations.of(context);
    setState(() => _busy = true);
    try {
      final BkdIdempotentIntent intent = BkdIdempotentIntent();
      await intent.run((key) {
        return ref
            .read(purchaseInvoiceTransitionsProvider)
            .retry(widget.invoice.invoiceId, idempotencyKey: key);
      });
      if (!mounted) return;
      BkdSnackBars.success(context, l10n.purchase_retried);
    } on AppFailure catch (failure) {
      if (!mounted) return;
      BkdSnackBars.error(
        context,
        ErrorMessageResolver(l10n).forFailure(failure, includeSupportCode: false),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<bool?> _ask({required String title, required String body, required Key confirmKey}) {
    final l10n = AppLocalizations.of(context);
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.suppliers_cancel),
          ),
          TextButton(
            key: confirmKey,
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.suppliers_confirm),
          ),
        ],
      ),
    );
  }
}
