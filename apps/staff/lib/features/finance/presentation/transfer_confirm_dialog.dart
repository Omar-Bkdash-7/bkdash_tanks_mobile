import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../sales/presentation/amount_text.dart';
import '../domain/account.dart';
import '../domain/transfer.dart';

/// The final confirmation before a transfer is posted: both amounts, the rate
/// pair and any deviation warning.
final class TransferConfirmDialog extends ConsumerWidget {
  const TransferConfirmDialog({
    super.key,
    required this.fromAccount,
    required this.toAccount,
    required this.fromAmount,
    required this.quote,
    required this.crossCurrency,
    required this.nonBaseCurrency,
    required this.baseCurrency,
    required this.rateDiffers,
  });

  final FinanceAccount fromAccount;
  final FinanceAccount toAccount;
  final String fromAmount;
  final TransferQuote quote;
  final bool crossCurrency;
  final String? nonBaseCurrency;
  final String baseCurrency;
  final bool rateDiffers;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.finance_transferConfirmTitle),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              '${fromAccount.label}: '
              '${formatAmountWithCurrency(ref, fromAmount, fromAccount.currency)}',
            ),
            const SizedBox(height: BkdSpacing.xxs),
            Text(
              '${toAccount.label}: '
              '${formatAmountWithCurrency(ref, quote.toAmount, toAccount.currency)}',
            ),
            if (crossCurrency && nonBaseCurrency != null) ...<Widget>[
              const SizedBox(height: BkdSpacing.xs),
              Text(l10n.finance_transferRateValue(nonBaseCurrency!, quote.rate, baseCurrency)),
              const SizedBox(height: BkdSpacing.xxs),
              Text(
                l10n.finance_transferImpliedRateValue(
                  fromAccount.currency,
                  quote.impliedRate,
                  toAccount.currency,
                ),
              ),
            ],
            if (rateDiffers) ...<Widget>[
              const SizedBox(height: BkdSpacing.sm),
              Text(l10n.document_deviationWarning),
            ],
          ],
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(l10n.common_actionCancel),
        ),
        TextButton(
          key: const Key('finance_transfer_confirm'),
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(l10n.finance_transferConfirm),
        ),
      ],
    );
  }
}
