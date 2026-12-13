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
import '../application/supplier_payments_controller.dart';
import '../application/suppliers_controller.dart';
import '../domain/supplier.dart';
import '../domain/supplier_payment.dart';
import 'purchase_labels.dart';

/// One supplier payment (S5.3): the amounts, the account, the allocations and
/// the void.
///
/// The void route takes no body, so the screen asks for a confirmation and
/// sends nothing else; the server's own record carries who voided it and when.
class SupplierPaymentDetailScreen extends ConsumerWidget {
  const SupplierPaymentDetailScreen({super.key, required this.paymentId});

  final String paymentId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final AsyncValue<SupplierPayment> payment = ref.watch(supplierPaymentProvider(paymentId));

    return Scaffold(
      appBar: AppBar(title: Text(l10n.supplierPayments_title)),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: switch (payment) {
              AsyncData<SupplierPayment>(:final value) => _Body(payment: value),
              AsyncError<SupplierPayment>(:final error) => Padding(
                padding: const EdgeInsets.all(BkdSpacing.lg),
                child: BkdAsyncView<SupplierPayment>(
                  state: error is ForbiddenFailure
                      ? const BkdAsyncForbidden<SupplierPayment>()
                      : BkdAsyncFailure<SupplierPayment>(
                          error is AppFailure ? error : const UnknownFailure(),
                          onRetry: () => ref.invalidate(supplierPaymentProvider(paymentId)),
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
  const _Body({required this.payment});

  final SupplierPayment payment;

  @override
  ConsumerState<_Body> createState() => _BodyState();
}

class _BodyState extends ConsumerState<_Body> {
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final SupplierPayment payment = widget.payment;
    final Permissions? permissions = ref.watch(permissionsProvider);
    final bool canPay = permissions?.can(Permission.procurementPay) ?? false;
    final String? supplierName = switch (ref.watch(supplierProvider(payment.supplierId))) {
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
                    child: Text(payment.docNo, style: Theme.of(context).textTheme.titleMedium),
                  ),
                  BkdStatusChip(
                    label: supplierPaymentStatusLabel(l10n, payment.status),
                    tone: supplierPaymentStatusTone(payment.status),
                  ),
                ],
              ),
              const SizedBox(height: BkdSpacing.sm),
              BkdKeyValueRow(
                label: l10n.purchase_supplier,
                value: supplierName ?? payment.supplierId,
              ),
              BkdKeyValueRow(label: l10n.supplierPayments_date, value: payment.paymentDate.iso8601),
              BkdKeyValueRow(
                label: l10n.supplierPayments_method,
                value: supplierPaymentMethodLabel(l10n, payment.method),
              ),
              if (payment.accountId case final String account)
                BkdKeyValueRow(label: l10n.supplierPayments_account, value: account),
              BkdKeyValueRow(
                label: l10n.supplierPayments_tender,
                value: formatAmountWithCurrency(ref, payment.tenderAmount, payment.tenderCurrency),
                emphasized: true,
              ),
              BkdKeyValueRow(
                label: l10n.supplierPayments_settle,
                value: formatAmountWithCurrency(ref, payment.settleAmount, payment.settleCurrency),
              ),
              BkdKeyValueRow(label: l10n.purchase_fxRate, value: payment.fxRate),
              if (payment.unallocated != '0.00')
                BkdKeyValueRow(
                  label: l10n.supplierPayments_unallocated,
                  value: formatAmountWithCurrency(ref, payment.unallocated, payment.settleCurrency),
                ),
              if (payment.reference case final String reference)
                BkdKeyValueRow(label: l10n.supplierPayments_reference, value: reference),
              if (payment.note case final String note)
                BkdKeyValueRow(label: l10n.purchase_note, value: note),
              if (payment.voidReason case final String reason)
                BkdKeyValueRow(label: l10n.supplierPayments_void, value: reason),
            ],
          ),
        ),
        if (payment.allocations.isNotEmpty) ...<Widget>[
          BkdSectionHeader(title: l10n.supplierPayments_allocations),
          BkdCard(
            child: Column(
              children: <Widget>[
                for (final allocation in payment.allocations)
                  BkdListTile(
                    key: Key('supplier_payment_allocation_${allocation.allocationId}'),
                    title: allocation.invoiceId,
                    trailing: Text(
                      formatAmountWithCurrency(ref, allocation.amount, payment.settleCurrency),
                      style: BkdTextStyles.of(context).numericMedium,
                    ),
                    onTap: () => context.go(AppRoutes.purchaseInvoice(allocation.invoiceId)),
                  ),
              ],
            ),
          ),
        ],
        if (canPay && !payment.isVoided) ...<Widget>[
          const SizedBox(height: BkdSpacing.lg),
          BkdButton(
            key: const Key('supplier_payment_void'),
            label: l10n.supplierPayments_void,
            icon: Icons.undo_outlined,
            variant: BkdButtonVariant.secondary,
            expand: true,
            onPressed: _busy ? null : _void,
          ),
        ],
      ],
    );
  }

  Future<void> _void() async {
    final l10n = AppLocalizations.of(context);
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.supplierPayments_voidTitle),
        content: Text(l10n.supplierPayments_voidBody),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.suppliers_cancel),
          ),
          TextButton(
            key: const Key('supplier_payment_void_yes'),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.suppliers_confirm),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _busy = true);
    try {
      final BkdIdempotentIntent intent = BkdIdempotentIntent();
      await intent.run((key) {
        return ref
            .read(supplierPaymentWritesProvider)
            .voidPayment(widget.payment.paymentId, idempotencyKey: key);
      });
      if (!mounted) return;
      BkdSnackBars.success(context, l10n.supplierPayments_voided);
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
}
