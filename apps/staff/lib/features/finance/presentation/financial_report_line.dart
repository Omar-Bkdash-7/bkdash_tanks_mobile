import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:bkdash_money/bkdash_money.dart';
import 'package:flutter/material.dart';

/// Formats a tank-cost unit cost, which the server sends at six decimal
/// places: as a rate, so the screen does not round it to a currency amount.
/// Empty is a dash; a malformed string keeps the server text with its code.
String formatReportUnitCost(String? raw, String currency) {
  if (raw == null || raw.trim().isEmpty) return '—';
  try {
    return '$currency ${MoneyFormatter().formatRate(Rate.parse(raw.trim()))}';
  } on Object {
    return '$currency $raw';
  }
}

/// One labelled amount, already formatted with its currency, shared by a
/// report's totals card and printed page.
final class FinancialReportLine {
  const FinancialReportLine({required this.label, required this.value, this.emphasized = false});

  final String label;
  final String value;
  final bool emphasized;
}

/// A card listing [lines] as key/value rows.
final class FinancialReportLinesCard extends StatelessWidget {
  const FinancialReportLinesCard({super.key, required this.lines});

  final List<FinancialReportLine> lines;

  @override
  Widget build(BuildContext context) {
    return BkdCard(
      child: Column(
        children: <Widget>[
          for (final line in lines)
            BkdKeyValueRow(label: line.label, value: line.value, emphasized: line.emphasized),
        ],
      ),
    );
  }
}
