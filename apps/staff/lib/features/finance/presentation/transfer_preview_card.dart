import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../sales/presentation/amount_text.dart';
import '../domain/account.dart';
import '../domain/transfer.dart';
import 'finance_warning_bar.dart';

/// The transfer preview: the source and destination amounts, the rate and
/// implied rate for a cross-currency pair, and any rate warnings.
final class TransferPreviewCard extends ConsumerWidget {
  const TransferPreviewCard({
    super.key,
    required this.fromAccount,
    required this.toAccount,
    required this.amountText,
    required this.amountValid,
    required this.quote,
    required this.crossCurrency,
    required this.nonBaseCurrency,
    required this.baseCurrency,
    required this.rateDiffers,
  });

  final FinanceAccount fromAccount;
  final FinanceAccount toAccount;
  final String amountText;
  final bool amountValid;
  final TransferQuote? quote;
  final bool crossCurrency;
  final String? nonBaseCurrency;
  final String baseCurrency;
  final bool rateDiffers;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return BkdCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          BkdKeyValueRow(
            key: const Key('finance_transfer_preview_from'),
            label: l10n.finance_transferFromAmount,
            value: amountValid
                ? formatAmountWithCurrency(ref, amountText, fromAccount.currency)
                : '—',
          ),
          BkdKeyValueRow(
            key: const Key('finance_transfer_preview_to'),
            label: l10n.finance_transferToAmount,
            value: quote == null
                ? '—'
                : formatAmountWithCurrency(ref, quote!.toAmount, toAccount.currency),
            emphasized: true,
          ),
          if (crossCurrency && quote != null) ...<Widget>[
            BkdKeyValueRow(
              key: const Key('finance_transfer_preview_rate'),
              label: l10n.finance_transferRate,
              value: l10n.finance_transferRateValue(
                nonBaseCurrency ?? fromAccount.currency,
                quote!.rate,
                baseCurrency,
              ),
            ),
            BkdKeyValueRow(
              key: const Key('finance_transfer_preview_implied_rate'),
              label: l10n.finance_transferImpliedRate,
              value: l10n.finance_transferImpliedRateValue(
                fromAccount.currency,
                quote!.impliedRate,
                toAccount.currency,
              ),
            ),
          ],
          if (crossCurrency && nonBaseCurrency == null) ...<Widget>[
            const SizedBox(height: BkdSpacing.xs),
            FinanceWarningBar(
              key: const Key('finance_transfer_unsupported_warning'),
              message: l10n.finance_transferUnsupportedCurrency,
            ),
          ],
          if (rateDiffers) ...<Widget>[
            const SizedBox(height: BkdSpacing.sm),
            FinanceWarningBar(
              key: const Key('finance_transfer_rate_warning'),
              message: l10n.document_deviationWarning,
            ),
          ],
        ],
      ),
    );
  }
}
