import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:bkdash_money/bkdash_money.dart';
import 'package:flutter/material.dart';

import '../domain/statement.dart';

/// One ledger line: what happened, the signed amount and the balance after it.
final class StatementEntryRow extends StatelessWidget {
  const StatementEntryRow({
    super.key,
    required this.entry,
    required this.currency,
    required this.scale,
    required this.running,
    required this.formatter,
    required this.dates,
  });

  final StatementEntry entry;
  final String currency;
  final MoneyScale scale;
  final Money? running;
  final MoneyFormatter formatter;
  final DateFormatter dates;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final String date = dates.businessDate(entry.businessDate);
    final String? note = entry.note;
    final Money amount = Money.parse(entry.amount, currency, scale);
    final bool negative = amount.isNegative;

    return BkdCard(
      padding: const EdgeInsets.symmetric(horizontal: BkdSpacing.sm, vertical: BkdSpacing.xs),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(_typeLabel(l10n, entry.entryType), style: theme.textTheme.bodyMedium),
                    const SizedBox(height: BkdSpacing.xxs),
                    Text(
                      note == null ? date : '$date · $note',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: BkdSpacing.xs),
              Text(
                '${formatter.format(amount)} $currency',
                textAlign: TextAlign.end,
                style: BkdTextStyles.of(context).numericMedium
                    .copyWith(color: negative ? theme.colorScheme.error : null),
              ),
            ],
          ),
          if (running != null) ...<Widget>[
            const SizedBox(height: BkdSpacing.xxs),
            // A full-width line: the label is long in Arabic and at large text
            // scales, and it must not compete with the amount for the row.
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: Text(
                '${l10n.statement_runningBalance}: '
                '${formatter.format(running!)} $currency',
                textAlign: TextAlign.end,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  /// The document-type label of the shared ledger vocabulary.
  static String _typeLabel(AppLocalizations l10n, StatementEntryType type) {
    return switch (type) {
      StatementEntryType.openingBalance => l10n.customers_entryOpening,
      StatementEntryType.invoice => l10n.customers_entryInvoice,
      StatementEntryType.invoiceCancel => l10n.customers_entryInvoiceCancel,
      StatementEntryType.payment => l10n.customers_entryPayment,
      StatementEntryType.paymentVoid => l10n.customers_entryPaymentVoid,
      StatementEntryType.returnCredit => l10n.customers_entryReturnCredit,
      StatementEntryType.adjustment => l10n.customers_entryAdjustment,
      StatementEntryType.writeOff => l10n.customers_entryWriteOff,
      StatementEntryType.unknown => l10n.statement_entryOther,
    };
  }
}
