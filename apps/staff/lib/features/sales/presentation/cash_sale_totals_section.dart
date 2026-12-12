import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'sales_currency_switch.dart';

/// The sale currency, both totals, the tender currency and the change.
final class CashSaleTotalsSection extends StatelessWidget {
  const CashSaleTotalsSection({
    super.key,
    required this.currencies,
    required this.currency,
    required this.onCurrencyChanged,
    required this.saleRate,
    required this.totalText,
    required this.baseTotalText,
    required this.tenderCurrency,
    required this.onTenderCurrencyChanged,
    required this.tender,
    required this.onTenderChanged,
    required this.changeText,
  });

  final List<String> currencies;
  final String currency;
  final ValueChanged<String> onCurrencyChanged;
  final String? saleRate;
  final String totalText;
  final String baseTotalText;
  final String tenderCurrency;
  final ValueChanged<String> onTenderCurrencyChanged;
  final TextEditingController tender;
  final VoidCallback onTenderChanged;
  final String changeText;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final String? rate = saleRate;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        BkdSectionHeader(title: l10n.cashSale_currency),
        const SizedBox(height: BkdSpacing.xs),
        SalesCurrencySwitch(
          currencies: currencies,
          selected: currency,
          onChanged: onCurrencyChanged,
        ),
        if (rate != null)
          Padding(
            padding: const EdgeInsets.only(top: BkdSpacing.xxs),
            child: Text(
              l10n.invoices_officialRate(rate),
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ),
        const SizedBox(height: BkdSpacing.md),
        BkdCard(
          child: Column(
            children: <Widget>[
              BkdKeyValueRow(label: l10n.cashSale_total, value: totalText, emphasized: true),
              BkdKeyValueRow(label: l10n.cashSale_totalBase, value: baseTotalText),
            ],
          ),
        ),
        const SizedBox(height: BkdSpacing.md),
        BkdSectionHeader(title: l10n.cashSale_tenderCurrency),
        const SizedBox(height: BkdSpacing.xs),
        SalesCurrencySwitch(
          currencies: currencies,
          selected: tenderCurrency,
          onChanged: onTenderCurrencyChanged,
        ),
        const SizedBox(height: BkdSpacing.sm),
        BkdTextField(
          key: const Key('cash_sale_tender_amount'),
          controller: tender,
          label: l10n.cashSale_tenderAmount,
          suffixText: tenderCurrency,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: <TextInputFormatter>[
            FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
            LengthLimitingTextInputFormatter(19),
          ],
          onChanged: (_) => onTenderChanged(),
        ),
        const SizedBox(height: BkdSpacing.sm),
        BkdKeyValueRow(label: l10n.cashSale_change, value: changeText, emphasized: true),
      ],
    );
  }
}
