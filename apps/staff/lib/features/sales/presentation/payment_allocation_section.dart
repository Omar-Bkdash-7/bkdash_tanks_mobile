import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/invoice.dart';
import 'amount_text.dart';

/// The open invoices of a manual allocation and one amount field per row.
///
/// The section keeps the progress and the previous rows in place while a new
/// customer's invoices load, so the form never jumps back to an empty list.
final class PaymentAllocationSection extends ConsumerWidget {
  const PaymentAllocationSection({
    super.key,
    required this.invoices,
    required this.loading,
    required this.error,
    required this.amounts,
    required this.onChanged,
  });

  final List<Invoice> invoices;
  final bool loading;
  final String? error;
  final Map<String, TextEditingController> amounts;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (loading) LinearProgressIndicator(semanticsLabel: l10n.common_loading),
        if (error != null) Text(error!, style: TextStyle(color: theme.colorScheme.error)),
        if (!loading && error == null && invoices.isEmpty)
          Text(
            l10n.payments_noInvoices,
            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
        for (final Invoice invoice in invoices)
          Padding(
            padding: const EdgeInsets.only(bottom: BkdSpacing.xs),
            child: BkdCard(
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(invoice.invoiceNo, style: theme.textTheme.titleSmall),
                        Text(
                          '${invoice.invoiceDate.iso8601} · '
                          '${formatAmountWithCurrency(ref, invoice.total, invoice.currency)}'
                          ' · ${formatAmountWithCurrency(ref, invoice.paidAmount, invoice.currency)}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(
                    width: 120,
                    child: BkdTextField(
                      key: Key('payment_allocation_${invoice.invoiceId}'),
                      controller: amounts[invoice.invoiceId],
                      label: l10n.payments_amount,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      inputFormatters: <TextInputFormatter>[
                        FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                        LengthLimitingTextInputFormatter(19),
                      ],
                      onChanged: (_) => onChanged(),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
