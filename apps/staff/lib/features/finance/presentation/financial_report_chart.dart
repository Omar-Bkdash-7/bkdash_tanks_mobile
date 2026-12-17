import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:decimal/decimal.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

/// One bar or grouped bar in a financial report chart.
final class FinancialReportChartBar {
  const FinancialReportChartBar({required this.label, required this.values});

  final String label;
  final List<Decimal> values;
}

/// Parses a server amount for charting; a malformed string charts as zero
/// while the table below still shows the server's own text.
Decimal reportDecimal(String raw) {
  try {
    return Decimal.parse(raw.trim());
  } on Object {
    return Decimal.zero;
  }
}

/// One bar or grouped bar chart. The chart is visual only; every figure is in
/// the totals and table below, and the chart carries a [Semantics] label that
/// names the series and the top rows, so a screen reader is not left with an
/// empty box.
final class FinancialReportChartCard extends StatelessWidget {
  const FinancialReportChartCard({
    super.key,
    required this.title,
    required this.semanticLabel,
    required this.emptyText,
    required this.bars,
    this.series = const <String>[],
  });

  final String title;
  final String semanticLabel;
  final String emptyText;
  final List<FinancialReportChartBar> bars;
  final List<String> series;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    if (bars.isEmpty) {
      return BkdCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(title, style: theme.textTheme.titleSmall),
            const SizedBox(height: BkdSpacing.xs),
            Text('$title · $emptyText'),
          ],
        ),
      );
    }

    final List<Color> palette = <Color>[scheme.primary, scheme.tertiary, scheme.secondary];
    final List<Color> colors = series.isEmpty
        ? <Color>[scheme.primary]
        : <Color>[
            for (var index = 0; index < series.length; index++) palette[index % palette.length],
          ];

    double minValue = 0;
    double maxValue = 0;
    for (final bar in bars) {
      for (final value in bar.values) {
        final double number = value.toDouble();
        if (number < minValue) minValue = number;
        if (number > maxValue) maxValue = number;
      }
    }
    if (minValue == 0 && maxValue == 0) maxValue = 1;
    final double minY = minValue < 0 ? minValue * 1.15 : 0;
    double maxY = maxValue > 0 ? maxValue * 1.15 : 1;
    if (maxY <= minY) maxY = minY + 1;

    final String summary = bars
        .take(3)
        .map((bar) => '${bar.label}: ${bar.values.map((value) => value.toString()).join(' / ')}')
        .join(', ');
    final String label = '$semanticLabel. $summary';

    return Padding(
      padding: const EdgeInsets.only(bottom: BkdSpacing.sm),
      child: BkdCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(title, style: theme.textTheme.titleSmall),
            if (series.length > 1) ...<Widget>[
              const SizedBox(height: BkdSpacing.xs),
              Wrap(
                spacing: BkdSpacing.sm,
                runSpacing: BkdSpacing.xxs,
                children: <Widget>[
                  for (var index = 0; index < series.length; index++)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Container(width: 10, height: 10, color: colors[index]),
                        const SizedBox(width: 4),
                        Text(series[index], style: theme.textTheme.bodySmall),
                      ],
                    ),
                ],
              ),
            ],
            const SizedBox(height: BkdSpacing.sm),
            Semantics(
              container: true,
              excludeSemantics: true,
              label: label,
              child: SizedBox(
                height: 220,
                child: BarChart(
                  BarChartData(
                    minY: minY,
                    maxY: maxY,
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
                                style: theme.textTheme.bodySmall,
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
                            for (
                              var seriesIndex = 0;
                              seriesIndex < bars[index].values.length;
                              seriesIndex++
                            )
                              BarChartRodData(
                                toY: bars[index].values[seriesIndex].toDouble(),
                                width: bars[index].values.length == 1 ? 14 : 8,
                                color: bars[index].values.length == 1
                                    ? (bars[index].values[seriesIndex] < Decimal.zero
                                          ? scheme.error
                                          : colors[0])
                                    : colors[seriesIndex % colors.length],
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
