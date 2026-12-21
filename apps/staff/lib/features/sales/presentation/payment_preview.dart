import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:bkdash_money/bkdash_money.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/payment.dart';
import 'amount_text.dart';

/// The settlement the server would post: the typed amount, or the tender
/// amount when both codes name the same currency.
String? paymentSettleAmountText({
  required String typedSettle,
  required String tender,
  required String tenderCurrency,
  required String settleCurrency,
}) {
  final String settle = typedSettle.trim();
  if (settle.isNotEmpty) return settle;
  final String received = tender.trim();
  if (received.isEmpty) return null;
  return PaymentRules.sameCurrency(tenderCurrency, settleCurrency) ? received : null;
}

/// The sum of the manual allocation fields, or null when one is not a number.
Money? paymentAllocatedTotal({
  required Iterable<String> invoiceIds,
  required String Function(String invoiceId) allocationAmount,
  required String currency,
  required MoneyScale? scale,
}) {
  if (scale == null) return null;
  Money total = Money.zero(currency, scale);
  try {
    for (final String invoiceId in invoiceIds) {
      final String raw = allocationAmount(invoiceId).trim();
      if (raw.isEmpty) continue;
      total = total.add(Money.parse(raw, currency, scale));
    }
    return total;
  } on MoneyException {
    return null;
  } on FormatException {
    return null;
  }
}

/// The tender, settlement, rate and unallocated remainder, before the write.
final class PaymentPreview extends ConsumerWidget {
  const PaymentPreview({
    super.key,
    required this.tenderCurrency,
    required this.tenderAmount,
    required this.settleCurrency,
    required this.settleAmount,
    required this.rate,
    required this.allocated,
  });

  final String tenderCurrency;
  final String tenderAmount;
  final String settleCurrency;
  final String? settleAmount;
  final String rate;
  final Money? allocated;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Money? remaining = _remaining(ref);
    return BkdCard(
      child: Column(
        children: <Widget>[
          BkdKeyValueRow(
            label: l10n.payments_previewTender,
            value: formatAmountWithCurrency(
              ref,
              tenderAmount.isEmpty ? null : tenderAmount,
              tenderCurrency,
            ),
          ),
          BkdKeyValueRow(
            label: l10n.payments_previewSettle,
            value: formatAmountWithCurrency(ref, settleAmount, settleCurrency),
            emphasized: true,
          ),
          BkdKeyValueRow(label: l10n.payments_previewRate, value: rate.isEmpty ? '—' : rate),
          BkdKeyValueRow(
            label: l10n.payments_previewUnallocated,
            value: remaining == null ? '—' : MoneyFormatter().format(remaining),
          ),
        ],
      ),
    );
  }

  /// Settlement minus the manual allocations; null while either is unknown.
  Money? _remaining(WidgetRef ref) {
    final Money? settle = _settleMoney(ref);
    if (settle == null || allocated == null) return null;
    try {
      return settle.subtract(allocated!);
    } on MoneyException {
      return null;
    }
  }

  Money? _settleMoney(WidgetRef ref) {
    final String? raw = settleAmount;
    if (raw == null || raw.isEmpty) return null;
    final MoneyScale? scale = moneyScaleOf(ref);
    if (scale == null) return null;
    try {
      return Money.parse(raw, settleCurrency, scale);
    } on MoneyException {
      return null;
    } on FormatException {
      return null;
    }
  }
}
