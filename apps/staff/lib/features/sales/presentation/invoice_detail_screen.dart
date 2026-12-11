import 'package:bkdash_auth/bkdash_auth.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../permissions/application/permissions_controller.dart';
import '../application/invoice_transitions.dart';
import '../application/invoices_controller.dart';
import '../domain/invoice.dart';
import 'amount_text.dart';
import 'invoice_labels.dart';
import 'order_labels.dart';

/// One invoice with its lines, totals and the S2.6 transitions.
///
/// Confirm and cancel are offered only from the states the contract allows; a
/// `CONFIRMING` invoice shows the saga banner instead of a second confirm, and
/// a `DRAFT` says what the next step is instead of offering a button that would
/// not finish the saga.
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
        if (invoice.status == InvoiceStatus.confirming) ...<Widget>[
          const SizedBox(height: BkdSpacing.sm),
          _ConfirmingBanner(invoice: invoice),
        ],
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
                  Text(formatAmountWithCurrency(ref, line.lineTotal, invoice.currency)),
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
                value: formatAmountWithCurrency(ref, invoice.subtotal, invoice.currency),
              ),
              BkdKeyValueRow(
                label: l10n.invoices_discount,
                value: formatAmountWithCurrency(ref, invoice.discountAmount, invoice.currency),
              ),
              BkdKeyValueRow(
                label: l10n.invoices_tax,
                value: formatAmountWithCurrency(ref, invoice.taxAmount, invoice.currency),
              ),
              BkdKeyValueRow(
                label: l10n.invoices_deliveryFee,
                value: formatAmountWithCurrency(ref, invoice.deliveryFee, invoice.currency),
              ),
              BkdKeyValueRow(
                label: l10n.invoices_total,
                value: formatAmountWithCurrency(ref, invoice.total, invoice.currency),
              ),
              BkdKeyValueRow(
                label: l10n.invoices_totalBase,
                value: formatBaseAmount(ref, invoice.totalBase),
              ),
              BkdKeyValueRow(
                label: l10n.invoices_paid,
                value: formatAmountWithCurrency(ref, invoice.paidAmount, invoice.currency),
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
        _Actions(invoice: invoice),
      ],
    );
  }
}

/// The saga banner of design/08: it polls the invoice until the status is
/// terminal, and the screen never offers a second submit while it runs.
final class _ConfirmingBanner extends ConsumerStatefulWidget {
  const _ConfirmingBanner({required this.invoice});

  final Invoice invoice;

  @override
  ConsumerState<_ConfirmingBanner> createState() => _ConfirmingBannerState();
}

class _ConfirmingBannerState extends ConsumerState<_ConfirmingBanner> {
  late final SagaPollController _poller = SagaPollController(check: _check);

  @override
  void initState() {
    super.initState();
    _poller.start();
  }

  @override
  void dispose() {
    _poller.dispose();
    super.dispose();
  }

  /// True once the invoice left `CONFIRMING`; the detail is re-read then.
  Future<bool> _check() async {
    final Invoice invoice = await ref
        .read(invoicesRepositoryProvider)
        .get(widget.invoice.invoiceId);
    if (invoice.status == InvoiceStatus.confirming) return false;
    ref.invalidate(invoiceProvider(widget.invoice.invoiceId));
    return true;
  }

  @override
  Widget build(BuildContext context) {
    return BkdProcessingBanner.saga(controller: _poller);
  }
}

/// Confirm and cancel (S2.6), gated by `sales:write` and `sales:override-credit`.
final class _Actions extends ConsumerStatefulWidget {
  const _Actions({required this.invoice});

  final Invoice invoice;

  @override
  ConsumerState<_Actions> createState() => _ActionsState();
}

class _ActionsState extends ConsumerState<_Actions> {
  final BkdIdempotentIntent _cancelIntent = BkdIdempotentIntent();
  bool _overrideCredit = false;

  Invoice get _invoice => widget.invoice;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final Permissions? permissions = ref.watch(permissionsProvider);
    final bool canWrite = permissions?.can(Permission.salesWrite) ?? false;
    final bool canOverrideCredit = permissions?.can(Permission.salesOverrideCredit) ?? false;
    final bool canConfirm = _invoice.status == InvoiceStatus.draft;
    final bool canCancel =
        _invoice.status == InvoiceStatus.draft || _invoice.status == InvoiceStatus.confirmed;

    if (!canWrite || (!canConfirm && !canCancel && !_invoice.isRejected)) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const SizedBox(height: BkdSpacing.lg),
        if (_invoice.isRejected) ...<Widget>[
          BkdCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(l10n.invoices_rejectedHint),
                const SizedBox(height: BkdSpacing.xxs),
                Text(l10n.invoices_rejectedFix, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
          const SizedBox(height: BkdSpacing.sm),
        ],
        if (canConfirm && canOverrideCredit)
          SwitchListTile(
            key: const Key('invoice_override_credit'),
            contentPadding: EdgeInsets.zero,
            value: _overrideCredit,
            title: Text(l10n.invoices_creditOverride),
            subtitle: Text(l10n.invoices_creditOverrideHint),
            onChanged: (value) => setState(() => _overrideCredit = value),
          ),
        if (canConfirm)
          BkdIdempotentButton(
            key: const Key('invoice_confirm'),
            label: l10n.invoices_confirm,
            icon: Icons.check_circle_outline,
            expand: true,
            onSubmit: _confirm,
          ),
        if (canCancel) ...<Widget>[
          const SizedBox(height: BkdSpacing.sm),
          BkdButton(
            key: const Key('invoice_cancel'),
            label: l10n.invoices_cancel,
            icon: Icons.cancel_outlined,
            variant: BkdButtonVariant.destructive,
            onPressed: _askReasonThenCancel,
          ),
        ],
      ],
    );
  }

  Future<void> _confirm(String idempotencyKey) async {
    final l10n = AppLocalizations.of(context);
    try {
      await ref
          .read(invoiceTransitionsProvider)
          .confirm(
            _invoice.invoiceId,
            title: '${l10n.invoices_title} ${_invoice.invoiceNo}',
            amountLabel: formatAmountWithCurrency(ref, _invoice.total, _invoice.currency),
            overrideCredit: _overrideCredit,
            expectedVersion: _invoice.version,
            idempotencyKey: idempotencyKey,
          );
      if (!mounted) return;
      BkdSnackBars.success(context, l10n.invoices_confirming);
    } on Object catch (error) {
      if (!mounted) return;
      BkdSnackBars.error(context, _failureText(l10n, error));
      rethrow;
    }
  }

  Future<void> _askReasonThenCancel() async {
    final l10n = AppLocalizations.of(context);
    final String? reason = await showBkdReasonDialog(
      context: context,
      title: l10n.invoices_cancel,
      message: l10n.invoices_cancelBody,
      confirmLabel: l10n.invoices_cancel,
    );
    if (reason == null || !mounted) return;

    try {
      await _cancelIntent.run((key) async {
        await ref
            .read(invoiceTransitionsProvider)
            .cancel(
              _invoice.invoiceId,
              reason: reason,
              expectedVersion: _invoice.version,
              idempotencyKey: key,
            );
      });
      if (!mounted) return;
      BkdSnackBars.success(context, l10n.invoices_cancelled);
    } on Object catch (error) {
      if (!mounted) return;
      BkdSnackBars.error(context, _failureText(l10n, error));
    }
  }

  String _failureText(AppLocalizations l10n, Object error) =>
      error is AppFailure && error.message != null ? error.message! : l10n.error_unexpected;
}
