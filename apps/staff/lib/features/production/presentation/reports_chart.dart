import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:bkdash_money/bkdash_money.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

final class ProductionReportBar {
  const ProductionReportBar({required this.label, required this.first, this.second});

  final String label;
  final Decimal first;
  final Decimal? second;
}

/// Sums a series by its label so a chart stays readable on a month of runs.
List<ProductionReportBar> plannedAgainstActual(
  Iterable<(String label, String first, String second)> rows,
) {
  final Map<String, (Decimal, Decimal)> sums = <String, (Decimal, Decimal)>{};
  for (final (label, first, second) in rows) {
    final (Decimal a, Decimal b) = sums[label] ?? (Decimal.zero, Decimal.zero);
    sums[label] = (a + productionReportDecimal(first), b + productionReportDecimal(second));
  }
  final List<MapEntry<String, (Decimal, Decimal)>> sorted = sums.entries.toList()
    ..sort((left, right) {
      final Decimal l = left.value.$1 + left.value.$2;
      final Decimal r = right.value.$1 + right.value.$2;
      return r.compareTo(l);
    });
  return <ProductionReportBar>[
    for (final entry in sorted.take(6))
      ProductionReportBar(label: entry.key, first: entry.value.$1, second: entry.value.$2),
  ];
}

Decimal productionReportDecimal(String? raw) {
  if (raw == null || raw.isEmpty) return Decimal.zero;
  try {
    return Quantity.parse(raw).value;
  } on Object {
    return Decimal.zero;
  }
}

/// One grouped bar chart: [first] and, when present, [second] side by side.
final class ProductionReportChartCard extends StatelessWidget {
  const ProductionReportChartCard({
    super.key,
    required this.title,
    required this.semanticLabel,
    required this.bars,
  });

  final String title;
  final String semanticLabel;
  final List<ProductionReportBar> bars;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (bars.isEmpty) {
      return BkdCard(child: Text('$title · ${l10n.reports_emptyBody}'));
    }
    final double max = bars.fold<double>(0, (value, bar) {
      final double a = bar.first.abs().toDouble();
      final double b = bar.second?.abs().toDouble() ?? 0;
      return <double>[value, a, b].reduce((x, y) => x > y ? x : y);
    });
    final String summary = bars.take(3).map((bar) => '${bar.label}: ${bar.first}').join(', ');

    return Padding(
      padding: const EdgeInsets.only(bottom: BkdSpacing.sm),
      child: BkdCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(title, style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: BkdSpacing.sm),
            Semantics(
              label: '$semanticLabel. $summary',
              child: SizedBox(
                height: 200,
                child: BarChart(
                  BarChartData(
                    maxY: max <= 0 ? 1 : max * 1.15,
                    alignment: BarChartAlignment.spaceAround,
                    barTouchData: BarTouchData(enabled: false),
                    gridData: const FlGridData(show: false),
                    borderData: FlBorderData(show: false),
                    titlesData: FlTitlesData(
                      topTitles: const AxisTitles(),
                      rightTitles: const AxisTitles(),
                      leftTitles: const AxisTitles(),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 42,
                          getTitlesWidget: (value, meta) {
                            final int index = value.toInt();
                            if (index < 0 || index >= bars.length) {
                              return const SizedBox.shrink();
                            }
                            return Padding(
                              padding: const EdgeInsets.only(top: BkdSpacing.xxs),
                              child: Text(
                                bars[index].label,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.center,
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    barGroups: <BarChartGroupData>[
                      for (var index = 0; index < bars.length; index++)
                        BarChartGroupData(
                          x: index,
                          barRods: <BarChartRodData>[
                            BarChartRodData(
                              toY: bars[index].first.toDouble(),
                              width: bars[index].second == null ? 14 : 8,
                              color: Theme.of(context).colorScheme.primary,
                              borderRadius: BorderRadius.circular(2),
                            ),
                            if (bars[index].second case final Decimal second)
                              BarChartRodData(
                                toY: second.toDouble(),
                                width: 8,
                                color: Theme.of(context).colorScheme.error,
                                borderRadius: BorderRadius.circular(2),
                              ),
                          ],
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
