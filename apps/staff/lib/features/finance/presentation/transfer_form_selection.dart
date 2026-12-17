import 'package:decimal/decimal.dart';

import '../../sales/application/sales_config.dart';
import '../../sales/data/exchange_rates_repository.dart';
import '../domain/account.dart';
import '../domain/transfer.dart';

/// The accounts a transfer can use: active accounts only.
List<FinanceAccount> activeTransferAccounts(List<FinanceAccount> accounts) {
  return accounts.where((account) => account.isActive).toList(growable: false);
}

/// The active account with [accountId], or null when it is missing or closed.
FinanceAccount? transferAccountById(List<FinanceAccount> activeAccounts, String accountId) {
  for (final account in activeAccounts) {
    if (account.accountId == accountId) return account;
  }
  return null;
}

/// The base currency the transfer form quotes against: the configured base,
/// else the official-rates base, else SYP.
String transferBaseCurrency(SalesConfig? config, OfficialRates rates) {
  if (config != null) return config.baseCurrency;
  if (rates.baseCurrency.isNotEmpty) return rates.baseCurrency;
  return 'SYP';
}

/// Whether a typed rate differs numerically from the official rate; malformed
/// text never counts as a deviation.
bool transferRateDiffers(String rate, String official) {
  try {
    return Decimal.parse(rate.trim()) != Decimal.parse(official.trim());
  } on FormatException {
    return false;
  }
}

/// Everything the transfer form derives from the chosen account pair and the
/// typed amount and rate: the cross-currency sides, the official rate, the
/// local quote and whether the typed rate deviates.
final class TransferFormSelection {
  const TransferFormSelection({
    required this.fromAccount,
    required this.toAccount,
    required this.baseCurrency,
    required this.crossCurrency,
    required this.nonBaseCurrency,
    required this.officialRate,
    required this.amountValid,
    required this.quote,
    required this.quoteError,
    required this.rateDiffers,
  });

  factory TransferFormSelection.resolve({
    required List<FinanceAccount> activeAccounts,
    required OfficialRates rates,
    required SalesConfig? config,
    required String fromAccountId,
    required String toAccountId,
    required String amountText,
    required String rateText,
  }) {
    final String baseCurrency = transferBaseCurrency(config, rates);
    final FinanceAccount? from = transferAccountById(activeAccounts, fromAccountId);
    final FinanceAccount? to = transferAccountById(activeAccounts, toAccountId);
    final bool crossCurrency = from != null && to != null && from.currency != to.currency;
    final String? nonBaseCurrency = !crossCurrency
        ? null
        : from.currency == baseCurrency
        ? to.currency
        : to.currency == baseCurrency
        ? from.currency
        : null;
    final String? officialRate = nonBaseCurrency == null ? null : rates.rateOf(nonBaseCurrency);
    final bool amountValid = TransferCreateWrite.amountPattern.hasMatch(amountText);

    TransferQuoteResult? quoteResult;
    if (from != null && to != null && from.accountId != to.accountId && amountValid) {
      if (!crossCurrency) {
        quoteResult = quoteTransfer(
          fromCurrency: from.currency,
          toCurrency: to.currency,
          fromAmount: amountText,
          baseCurrency: baseCurrency,
        );
      } else if (rateText.isNotEmpty) {
        try {
          quoteResult = quoteTransfer(
            fromCurrency: from.currency,
            toCurrency: to.currency,
            fromAmount: amountText,
            baseCurrency: baseCurrency,
            fxRate: rateText,
          );
        } on FormatException {
          quoteResult = null;
        }
      }
    }
    final TransferQuote? quote = quoteResult?.quote;
    final bool rateDiffers =
        crossCurrency &&
        quote != null &&
        officialRate != null &&
        transferRateDiffers(rateText, officialRate);
    return TransferFormSelection(
      fromAccount: from,
      toAccount: to,
      baseCurrency: baseCurrency,
      crossCurrency: crossCurrency,
      nonBaseCurrency: nonBaseCurrency,
      officialRate: officialRate,
      amountValid: amountValid,
      quote: quote,
      quoteError: quoteResult?.error,
      rateDiffers: rateDiffers,
    );
  }

  final FinanceAccount? fromAccount;
  final FinanceAccount? toAccount;
  final String baseCurrency;
  final bool crossCurrency;
  final String? nonBaseCurrency;
  final String? officialRate;
  final bool amountValid;
  final TransferQuote? quote;
  final TransferQuoteError? quoteError;
  final bool rateDiffers;

  String get fromId => fromAccount?.accountId ?? '';

  String get toId => toAccount?.accountId ?? '';
}
