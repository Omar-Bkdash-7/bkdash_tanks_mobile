import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// The invoice's discount, tax, delivery fee and note.
final class InvoiceTotalsSection extends StatelessWidget {
  const InvoiceTotalsSection({
    super.key,
    required this.discount,
    required this.tax,
    required this.deliveryFee,
    required this.note,
  });

  final TextEditingController discount;
  final TextEditingController tax;
  final TextEditingController deliveryFee;
  final TextEditingController note;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        BkdSectionHeader(title: l10n.invoices_totals),
        const SizedBox(height: BkdSpacing.xs),
        BkdTextField(
          key: const Key('invoice_discount'),
          controller: discount,
          label: l10n.invoices_discount,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: <TextInputFormatter>[
            FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
            LengthLimitingTextInputFormatter(19),
          ],
        ),
        const SizedBox(height: BkdSpacing.sm),
        BkdTextField(
          key: const Key('invoice_tax'),
          controller: tax,
          label: l10n.invoices_tax,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: <TextInputFormatter>[
            FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
            LengthLimitingTextInputFormatter(19),
          ],
        ),
        const SizedBox(height: BkdSpacing.sm),
        BkdTextField(
          key: const Key('invoice_delivery_fee'),
          controller: deliveryFee,
          label: l10n.invoices_deliveryFee,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: <TextInputFormatter>[
            FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
            LengthLimitingTextInputFormatter(19),
          ],
        ),
        const SizedBox(height: BkdSpacing.md),
        BkdTextField(
          key: const Key('invoice_note'),
          controller: note,
          label: l10n.invoices_note,
          maxLines: 3,
          minLines: 2,
          inputFormatters: <TextInputFormatter>[LengthLimitingTextInputFormatter(4000)],
        ),
      ],
    );
  }
}
