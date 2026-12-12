import 'package:bkdash_auth/bkdash_auth.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../permissions/application/permissions_controller.dart';
import '../application/payments_controller.dart';
import '../domain/payment.dart';
import 'amount_text.dart';
import 'payment_labels.dart';
import 'receipt_screen.dart';
import 'sales_document.dart';

/// One receipt with its allocations (S3.2).
///
/// Voiding is a destructive write, so it opens a sheet that shows the
/// consequences and asks for a typed reason before the final confirmation. A
/// `payments_allocated`-style refusal from the server is shown with its
/// localised message and support code; the receipt stays as it was.
class PaymentDetailScreen extends ConsumerWidget {
  const PaymentDetailScreen({super.key, required this.paymentId});

  final String paymentId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final AsyncValue<Payment> payment = ref.watch(paymentProvider(paymentId));

    return Scaffold(
      appBar: AppBar(
        title: Text(switch (payment) {
          AsyncData<Payment>(:final value) => value.receiptNo,
          _ => l10n.payments_detailTitle,
        }),
      ),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: switch (payment) {
              AsyncData<Payment>(:final value) => _Body(payment: value),
              AsyncError<Payment>(:final error) => BkdAsyncView<Payment>(
                state: error is ForbiddenFailure
                    ? const BkdAsyncForbidden<Payment>()
                    : BkdAsyncFailure<Payment>(
                        error is AppFailure ? error : const UnknownFailure(),
                        onRetry: () => ref.invalidate(paymentProvider(paymentId)),
                      ),
                builder: (context, value) => _Body(payment: value),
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
  const _Body({required this.payment});

  final Payment payment;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final Permissions? permissions = ref.watch(permissionsProvider);
    final bool canPay = permissions?.can(Permission.salesPay) ?? false;

    return ListView(
      padding: const EdgeInsets.all(BkdSpacing.md),
      children: <Widget>[
        Text(payment.receiptNo, style: theme.textTheme.headlineSmall),
        const SizedBox(height: BkdSpacing.xxs),
        Text(
          '${payment.paymentDate.iso8601} · ${payment.customerId}',
          style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
        const SizedBox(height: BkdSpacing.sm),
        Wrap(
          spacing: BkdSpacing.xxs,
          runSpacing: BkdSpacing.xxs,
          children: <Widget>[
            BkdStatusChip(
              label: paymentStatusLabel(l10n, payment.status),
              tone: paymentStatusTone(payment.status),
            ),
            BkdStatusChip(label: paymentMethodLabel(l10n, payment.method), tone: BkdTone.neutral),
          ],
        ),
        if (payment.voidReason != null) ...<Widget>[
          const SizedBox(height: BkdSpacing.sm),
          BkdCard(child: Text('${l10n.payments_void}: ${payment.voidReason}')),
        ],
        const SizedBox(height: BkdSpacing.md),
        BkdCard(
          child: Column(
            children: <Widget>[
              BkdKeyValueRow(label: l10n.payments_tenderCurrency, value: payment.tenderCurrency),
              BkdKeyValueRow(
                label: l10n.payments_tenderAmount,
                value: formatAmountWithCurrency(ref, payment.tenderAmount, payment.tenderCurrency),
                emphasized: true,
              ),
              BkdKeyValueRow(label: l10n.payments_settleCurrency, value: payment.settleCurrency),
              BkdKeyValueRow(
                label: l10n.payments_settleAmount,
                value: formatAmountWithCurrency(ref, payment.settleAmount, payment.settleCurrency),
                emphasized: true,
              ),
              BkdKeyValueRow(label: l10n.payments_rate, value: payment.fxRate),
              BkdKeyValueRow(
                label: l10n.payments_baseAmount,
                value: formatBaseAmount(ref, payment.baseAmount),
              ),
              BkdKeyValueRow(
                label: l10n.payments_unallocated,
                value: formatAmountWithCurrency(ref, payment.unallocated, payment.settleCurrency),
              ),
              if (payment.reference != null)
                BkdKeyValueRow(label: l10n.payments_reference, value: payment.reference!),
              BkdKeyValueRow(label: l10n.payments_receivedBy, value: payment.receivedBy),
              if (payment.note != null)
                BkdKeyValueRow(label: l10n.payments_note, value: payment.note!),
            ],
          ),
        ),
        const SizedBox(height: BkdSpacing.lg),
        BkdSectionHeader(title: l10n.payments_allocations),
        const SizedBox(height: BkdSpacing.xs),
        if (payment.allocations.isEmpty)
          Text(
            l10n.payments_unallocated,
            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          )
        else
          for (final allocation in payment.allocations)
            Padding(
              padding: const EdgeInsets.only(bottom: BkdSpacing.xs),
              child: BkdCard(
                padding: EdgeInsets.zero,
                child: BkdListTile(
                  key: Key('payment_allocation_${allocation.invoiceId}'),
                  title: allocation.invoiceNo,
                  trailing: Text(
                    formatAmountWithCurrency(ref, allocation.amount, payment.settleCurrency),
                  ),
                  onTap: () => context.go(AppRoutes.invoice(allocation.invoiceId)),
                ),
              ),
            ),
        const SizedBox(height: BkdSpacing.md),
        BkdButton(
          key: const Key('payment_share'),
          label: l10n.payments_shareReceipt,
          icon: Icons.picture_as_pdf_outlined,
          variant: BkdButtonVariant.secondary,
          onPressed: () => _openReceipt(context, ref),
        ),
        if (canPay && payment.status == PaymentStatus.confirmed) ...<Widget>[
          const SizedBox(height: BkdSpacing.sm),
          BkdButton(
            key: const Key('payment_void'),
            label: l10n.payments_void,
            icon: Icons.cancel_outlined,
            variant: BkdButtonVariant.destructive,
            onPressed: () => _void(context, ref),
          ),
        ],
      ],
    );
  }

  void _openReceipt(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => ReceiptScreen(
          content: paymentReceipt(ref, l10n, payment),
          fileName: receiptFileName('payment', payment.receiptNo),
        ),
      ),
    );
  }

  Future<void> _void(BuildContext context, WidgetRef ref) async {
    final bool? voided = await showBkdBottomSheet<bool>(
      context: context,
      builder: (context) => _VoidSheet(payment: payment),
    );
    if (voided != true || !context.mounted) return;
    BkdSnackBars.success(context, AppLocalizations.of(context).payments_voided);
  }
}

/// The consequences, the reason and the final confirmation of a void.
final class _VoidSheet extends ConsumerStatefulWidget {
  const _VoidSheet({required this.payment});

  final Payment payment;

  @override
  ConsumerState<_VoidSheet> createState() => _VoidSheetState();
}

class _VoidSheetState extends ConsumerState<_VoidSheet> {
  final TextEditingController _reason = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final String reason = _reason.text.trim();

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(BkdSpacing.md, 0, BkdSpacing.md, BkdSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(l10n.payments_void, style: theme.textTheme.titleLarge),
          const SizedBox(height: BkdSpacing.xs),
          Text(
            l10n.payments_voidBody,
            style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: BkdSpacing.md),
          BkdSectionHeader(title: l10n.payments_voidConsequences),
          const SizedBox(height: BkdSpacing.xs),
          BkdCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text('• ${l10n.payments_voidConsequenceReversal}'),
                const SizedBox(height: BkdSpacing.xxs),
                if (widget.payment.allocations.isNotEmpty)
                  Text('• ${l10n.payments_voidConsequenceInvoices}'),
              ],
            ),
          ),
          const SizedBox(height: BkdSpacing.md),
          BkdTextField(
            key: const Key('payment_void_reason'),
            controller: _reason,
            label: l10n.payments_voidReason,
            hint: l10n.common_reasonHint,
            maxLines: 3,
            minLines: 2,
            inputFormatters: <TextInputFormatter>[LengthLimitingTextInputFormatter(4000)],
            errorText: _error,
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: BkdSpacing.md),
          BkdIdempotentButton(
            key: const Key('payment_void_confirm'),
            label: l10n.payments_void,
            icon: Icons.cancel_outlined,
            variant: BkdButtonVariant.destructive,
            expand: true,
            onSubmit: reason.length >= 3 ? _void : null,
          ),
        ],
      ),
    );
  }

  Future<void> _void(String idempotencyKey) async {
    final l10n = AppLocalizations.of(context);
    final String reason = _reason.text.trim();
    if (reason.length < 3) {
      setState(() => _error = l10n.common_reasonRequired(3));
      throw const _InvalidReason();
    }
    setState(() => _error = null);
    try {
      await ref
          .read(paymentWritesProvider)
          .voidPayment(widget.payment.paymentId, reason: reason, idempotencyKey: idempotencyKey);
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } on Object catch (error) {
      if (!mounted) return;
      // `payments_allocated` and its neighbours reach the user with the
      // catalogue's localised sentence and the server's support code (S3.2).
      final String message = error is AppFailure
          ? ErrorMessageResolver(l10n).forFailure(error)
          : l10n.error_unexpected;
      setState(() => _error = message);
      rethrow;
    }
  }
}

/// The sheet failed its own check; the button must not look completed.
final class _InvalidReason implements Exception {
  const _InvalidReason();
}
