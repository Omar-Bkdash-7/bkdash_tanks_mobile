import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:bkdash_money/bkdash_money.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/cash_sale.dart';
import '../domain/invoice.dart';
import '../domain/payment.dart';
import 'amount_text.dart';
import 'receipt_screen.dart';
import 'sales_document.dart';

/// The posted sale: the invoice, the change and the printable receipt.
final class CashSaleResultBody extends ConsumerWidget {
  const CashSaleResultBody({
    super.key,
    required this.result,
    required this.change,
    required this.onNewSale,
    this.received,
  });

  final CashSaleResult result;
  final Money? change;

  /// What the clerk took at the counter, when it is not the settled amount
  /// (same-currency sales send the total so the server accepts the payment).
  final Money? received;
  final VoidCallback onNewSale;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final Invoice invoice = result.invoice;
    final Payment payment = result.payment;
    final String? warning = result.deviationWarning;

    return ListView(
      padding: const EdgeInsets.all(BkdSpacing.md),
      children: <Widget>[
        Text(invoice.invoiceNo, style: theme.textTheme.headlineSmall),
        const SizedBox(height: BkdSpacing.xs),
        BkdKeyValueRow(
          label: l10n.cashSale_total,
          value: formatAmountWithCurrency(ref, invoice.total, invoice.currency),
          emphasized: true,
        ),
        BkdKeyValueRow(
          label: l10n.cashSale_tenderAmount,
          value: formatAmountWithCurrency(
            ref,
            received?.toApiString() ?? payment.tenderAmount,
            payment.tenderCurrency,
          ),
        ),
        BkdKeyValueRow(
          label: l10n.cashSale_change,
          value: change == null
              ? '—'
              : formatAmountWithCurrency(ref, change!.toApiString(), payment.tenderCurrency),
          emphasized: true,
        ),
        if (warning != null) ...<Widget>[
          const SizedBox(height: BkdSpacing.sm),
          BkdCard(child: Text(warning)),
        ],
        const SizedBox(height: BkdSpacing.lg),
        BkdButton(
          key: const Key('cash_sale_receipt'),
          label: l10n.cashSale_receipt,
          icon: Icons.picture_as_pdf_outlined,
          expand: true,
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (context) => ReceiptScreen(
                content: cashSaleReceipt(ref, l10n, invoice, payment),
                fileName: receiptFileName('cash_sale', invoice.invoiceNo),
              ),
            ),
          ),
        ),
        const SizedBox(height: BkdSpacing.sm),
        BkdButton(
          key: const Key('cash_sale_new'),
          label: l10n.cashSale_newSale,
          variant: BkdButtonVariant.secondary,
          expand: true,
          onPressed: onNewSale,
        ),
      ],
    );
  }
}
