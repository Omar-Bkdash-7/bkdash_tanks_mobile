import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../domain/sales_order.dart';
import 'order_labels.dart';
import 'sales_currency_switch.dart';

/// The invoice currency, its rate and the delivery method.
final class InvoiceSettingsSection extends StatelessWidget {
  const InvoiceSettingsSection({
    super.key,
    required this.currencies,
    required this.currency,
    required this.onCurrencyChanged,
    required this.fxRate,
    required this.officialRate,
    required this.delivery,
    required this.onDeliveryChanged,
  });

  final List<String> currencies;
  final String currency;
  final ValueChanged<String> onCurrencyChanged;
  final TextEditingController fxRate;
  final String? officialRate;
  final DeliveryMethod delivery;
  final ValueChanged<DeliveryMethod> onDeliveryChanged;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        BkdSectionHeader(title: l10n.invoices_currency),
        const SizedBox(height: BkdSpacing.xs),
        SalesCurrencySwitch(
          key: const Key('invoice_currency_switch'),
          currencies: currencies,
          selected: currency,
          onChanged: onCurrencyChanged,
        ),
        const SizedBox(height: BkdSpacing.sm),
        BkdTextField(
          key: const Key('invoice_fx_rate'),
          controller: fxRate,
          label: l10n.invoices_rate,
          helperText: officialRate == null
              ? l10n.invoices_rateHint
              : l10n.invoices_officialRate(officialRate!),
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: <TextInputFormatter>[
            FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
            LengthLimitingTextInputFormatter(19),
          ],
        ),
        const SizedBox(height: BkdSpacing.md),
        BkdSectionHeader(title: l10n.invoices_deliveryMethod),
        const SizedBox(height: BkdSpacing.xs),
        BkdSegmentedSwitch<DeliveryMethod>(
          segments: <BkdSegment<DeliveryMethod>>[
            for (final DeliveryMethod method in DeliveryMethod.values)
              BkdSegment<DeliveryMethod>(value: method, label: deliveryMethodLabel(l10n, method)),
          ],
          selected: delivery,
          onChanged: onDeliveryChanged,
        ),
      ],
    );
  }
}
