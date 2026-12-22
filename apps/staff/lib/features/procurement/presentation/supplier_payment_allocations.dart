import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../sales/presentation/amount_text.dart';
import '../application/purchase_invoices_controller.dart';
import '../domain/purchase_invoice.dart';
import 'supplier_payment_form_controller.dart';

/// The open invoices of one supplier, each with an optional amount.
final class SupplierPaymentAllocations extends ConsumerWidget {
  const SupplierPaymentAllocations({
    super.key,
    required this.supplierId,
    required this.controller,
    required this.message,
  });

  final String? supplierId;
  final SupplierPaymentFormController controller;
  final String message;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final String? supplierId = this.supplierId;
    if (supplierId == null) return const SizedBox.shrink();

    final AsyncValue<PurchaseInvoicePage> page = ref.watch(
      openPurchaseInvoicesProvider(supplierId),
    );
    return switch (page) {
      AsyncData<PurchaseInvoicePage>(:final value) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          for (final invoice in value.invoices)
            Padding(
              padding: const EdgeInsets.only(bottom: BkdSpacing.sm),
              child: BkdTextField(
                key: Key('supplier_payment_allocate_${invoice.invoiceId}'),
                controller: controller.allocationController(invoice.invoiceId),
                label:
                    '${invoice.docNo} · '
                    '${formatAmountWithCurrency(ref, invoice.total, invoice.currency)}',
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: <TextInputFormatter>[
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                  LengthLimitingTextInputFormatter(18),
                ],
                validator: (value) => controller.validateAllocation(message, value),
              ),
            ),
        ],
      ),
      AsyncError<PurchaseInvoicePage>() => Padding(
        padding: const EdgeInsets.all(BkdSpacing.sm),
        child: Text(l10n.error_unexpected),
      ),
      _ => LinearProgressIndicator(semanticsLabel: l10n.common_loading),
    };
  }
}
