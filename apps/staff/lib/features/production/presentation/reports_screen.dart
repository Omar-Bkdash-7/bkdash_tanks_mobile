import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:bkdash_money/bkdash_money.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../../../app/providers.dart';
import '../../permissions/application/permissions_controller.dart';
import '../../sales/application/sales_config.dart';
import '../../sales/presentation/amount_text.dart';
import '../application/reports_controller.dart';
import '../domain/production_report.dart';

/// The three reports of S6.5 over one date window: waste, output and fuel,
/// each as a bar chart, its totals, the rows and a CSV share.
///
/// The charts are visual only; every figure is also in the table below them,
/// and the chart itself carries a [Semantics] label that names the series and
/// the top figure, so a screen reader is not left with an empty box.
class ReportsScreen extends ConsumerWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final ReportPeriod period = ref.watch(reportPeriodProvider);

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.reports_title),
          bottom: TabBar(
            tabs: <Widget>[
              Tab(text: l10n.reports_waste),
              Tab(text: l10n.reports_output),
              Tab(text: l10n.reports_fuel),
            ],
          ),
        ),
        body: SafeArea(
          child: Column(
            children: <Widget>[
              _PeriodBar(period: period),
              Expanded(
                child: TabBarView(
                  children: <Widget>[
                    _WasteTab(period: period),
                    _OutputTab(period: period),
                    _FuelTab(period: period),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The preset chips and the exact range; one window drives every tab.
final class _PeriodBar extends ConsumerWidget {
  const _PeriodBar({required this.period});

  final ReportPeriod period;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final BusinessDate today = currentBusinessDate(ref.read(clockProvider).now());
    final BusinessDate monthStart = BusinessDate(today.year, today.month, 1);
    final DateTime lastMonthEnd = DateTime(today.year, today.month, 0);
    final BusinessDate lastMonthStart = BusinessDate(lastMonthEnd.year, lastMonthEnd.month, 1);
    final BusinessDate lastMonthEndDate = currentBusinessDate(lastMonthEnd);
    final BusinessDate weekStart = currentBusinessDate(
      DateTime(today.year, today.month, today.day).subtract(const Duration(days: 6)),
    );

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: BkdSpacing.md, vertical: BkdSpacing.xs),
      child: Row(
        children: <Widget>[
          for (final preset in <(String, ReportPeriod)>[
            (l10n.reports_thisWeek, ReportPeriod(from: weekStart, to: today)),
            (l10n.reports_thisMonth, ReportPeriod(from: monthStart, to: today)),
            (l10n.reports_lastMonth, ReportPeriod(from: lastMonthStart, to: lastMonthEndDate)),
          ])
            Padding(
              padding: const EdgeInsetsDirectional.only(end: BkdSpacing.xxs),
              child: FilterChip(
                label: Text(preset.$1),
                selected: period == preset.$2,
                onSelected: (_) => ref.read(reportPeriodProvider.notifier).set(preset.$2),
              ),
            ),
          IconButton(
            key: const Key('reports_range'),
            tooltip: l10n.reports_chooseRange,
            icon: const Icon(Icons.date_range_outlined),
            onPressed: () async {
              final DateTimeRange? range = await showDateRangePicker(
                context: context,
                firstDate: DateTime(2020),
                lastDate: DateTime(2100),
                initialDateRange: DateTimeRange(
                  start: DateTime(period.from.year, period.from.month, period.from.day),
                  end: DateTime(period.to.year, period.to.month, period.to.day),
                ),
              );
              if (range == null) return;
              ref
                  .read(reportPeriodProvider.notifier)
                  .set(
                    ReportPeriod(
                      from: currentBusinessDate(range.start),
                      to: currentBusinessDate(range.end),
                    ),
                  );
            },
          ),
        ],
      ),
    );
  }
}

final class _WasteTab extends ConsumerWidget {
  const _WasteTab({required this.period});

  final ReportPeriod period;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return _ReportView<WasteReport>(
      state: ref.watch(wasteReportProvider(period)),
      onRetry: () => ref.invalidate(wasteReportProvider(period)),
      builder: (report, share) => ListView(
        padding: const EdgeInsets.all(BkdSpacing.md),
        children: <Widget>[
          _ChartCard(
            title: l10n.reports_waste,
            semanticLabel: l10n.reports_chartWaste,
            bars: _plannedAgainstActual(
              report.rows.map((row) => (row.materialName, row.plannedQty ?? '0', row.actualQty)),
            ),
          ),
          BkdCard(
            child: Column(
              children: <Widget>[
                BkdKeyValueRow(label: l10n.reports_planned, value: report.totals.plannedQty),
                BkdKeyValueRow(label: l10n.reports_actual, value: report.totals.actualQty),
                BkdKeyValueRow(
                  label: l10n.reports_wasteQty,
                  value: report.totals.wasteQty,
                  emphasized: true,
                ),
                const SizedBox(height: BkdSpacing.xs),
                _ShareButton(onPressed: () => share(_wasteCsv(l10n, report))),
              ],
            ),
          ),
          BkdSectionHeader(title: l10n.reports_rows),
          BkdCard(
            child: Column(
              children: <Widget>[
                for (final row in report.rows)
                  BkdListTile(
                    title: '${row.runNo} · ${row.materialName}',
                    subtitle: <String>[
                      if (row.businessDate case final String date) date,
                      '${l10n.reports_planned}: ${row.plannedQty ?? '—'}',
                      '${l10n.reports_actual}: ${row.actualQty} ${row.unitCode}',
                      if (row.wastePercent case final String percent)
                        '${l10n.reports_wastePercent}: $percent %',
                    ].join(' · '),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

final class _OutputTab extends ConsumerWidget {
  const _OutputTab({required this.period});

  final ReportPeriod period;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final bool canSeeCosts = ref.watch(permissionsProvider)?.can(Permission.costsRead) ?? false;
    return _ReportView<OutputReport>(
      state: ref.watch(outputReportProvider(period)),
      onRetry: () => ref.invalidate(outputReportProvider(period)),
      builder: (report, share) => ListView(
        padding: const EdgeInsets.all(BkdSpacing.md),
        children: <Widget>[
          _ChartCard(
            title: l10n.reports_output,
            semanticLabel: l10n.reports_chartOutput,
            bars: _plannedAgainstActual(
              report.rows.map((row) => (row.itemName, row.goodQty, row.rejectQty)),
            ),
          ),
          BkdCard(
            child: Column(
              children: <Widget>[
                BkdKeyValueRow(label: l10n.reports_good, value: report.totals.goodQty),
                BkdKeyValueRow(label: l10n.reports_reject, value: report.totals.rejectQty),
                const SizedBox(height: BkdSpacing.xs),
                _ShareButton(
                  onPressed: () => share(_outputCsv(l10n, report, includeCosts: canSeeCosts)),
                ),
              ],
            ),
          ),
          BkdSectionHeader(title: l10n.reports_rows),
          BkdCard(
            child: Column(
              children: <Widget>[
                for (final row in report.rows)
                  BkdListTile(
                    title: row.itemName,
                    subtitle:
                        '${row.itemSku} · ${l10n.reports_good}: ${row.goodQty} · '
                        '${l10n.reports_reject}: ${row.rejectQty} · '
                        '${l10n.reports_runs}: ${row.runs}',
                    trailing: canSeeCosts ? Text(formatBaseAmount(ref, row.totalCostBase)) : null,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

final class _FuelTab extends ConsumerWidget {
  const _FuelTab({required this.period});

  final ReportPeriod period;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final bool canSeeCosts = ref.watch(permissionsProvider)?.can(Permission.costsRead) ?? false;
    return _ReportView<FuelReport>(
      state: ref.watch(fuelReportProvider(period)),
      onRetry: () => ref.invalidate(fuelReportProvider(period)),
      builder: (report, share) => ListView(
        padding: const EdgeInsets.all(BkdSpacing.md),
        children: <Widget>[
          _ChartCard(
            title: l10n.reports_fuel,
            semanticLabel: l10n.reports_chartFuel,
            bars: <_Bar>[
              for (final row in report.rows)
                _Bar(
                  label: row.equipmentName ?? row.equipmentCode ?? row.equipmentId,
                  first: _decimal(row.quantity),
                  second: null,
                ),
            ],
          ),
          BkdCard(
            child: Column(
              children: <Widget>[
                BkdKeyValueRow(label: l10n.reports_quantity, value: report.totals.quantity),
                if (canSeeCosts)
                  BkdKeyValueRow(
                    label: l10n.reports_cost,
                    value: formatBaseAmount(ref, report.totals.totalCostBase),
                  ),
                const SizedBox(height: BkdSpacing.xs),
                _ShareButton(
                  onPressed: () => share(_fuelCsv(l10n, report, includeCosts: canSeeCosts)),
                ),
              ],
            ),
          ),
          BkdSectionHeader(title: l10n.reports_rows),
          BkdCard(
            child: Column(
              children: <Widget>[
                for (final row in report.rows)
                  BkdListTile(
                    title: row.equipmentName ?? row.equipmentCode ?? row.equipmentId,
                    subtitle:
                        '${row.fuelSku} · ${row.quantity} ${row.unitCode} · '
                        '${l10n.reports_logs}: ${row.logs}',
                    trailing: canSeeCosts ? Text(formatBaseAmount(ref, row.totalCostBase)) : null,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The async frame every tab shares: skeleton, forbidden, failure and empty,
/// then the tab's own list.
final class _ReportView<T> extends StatelessWidget {
  const _ReportView({required this.state, required this.onRetry, required this.builder});

  final AsyncValue<T> state;
  final VoidCallback onRetry;
  final Widget Function(T report, Future<void> Function(String csv) share) builder;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return switch (state) {
      AsyncData<T>(:final value) => builder(value, (csv) => _share(l10n, csv)),
      AsyncError<T>(:final error) => Padding(
        padding: const EdgeInsets.all(BkdSpacing.lg),
        child: BkdAsyncView<T>(
          state: error is ForbiddenFailure
              ? BkdAsyncForbidden<T>()
              : BkdAsyncFailure<T>(
                  error is AppFailure ? error : const UnknownFailure(),
                  onRetry: onRetry,
                ),
          builder: (context, value) => const SizedBox.shrink(),
        ),
      ),
      _ => const BkdSkeletonList(itemCount: 8),
    };
  }

  Future<void> _share(AppLocalizations l10n, String csv) async {
    try {
      await SharePlus.instance.share(ShareParams(text: csv, subject: l10n.reports_title));
    } on Object {
      // The share sheet is a platform surface; a refused share is not a data
      // problem, and the CSV is still on screen for a copy.
    }
  }
}

final class _ShareButton extends StatelessWidget {
  const _ShareButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BkdButton(
      key: const Key('reports_share'),
      label: l10n.reports_share,
      icon: Icons.ios_share_outlined,
      variant: BkdButtonVariant.secondary,
      expand: true,
      onPressed: onPressed,
    );
  }
}

final class _Bar {
  const _Bar({required this.label, required this.first, this.second});

  final String label;
  final Decimal first;
  final Decimal? second;
}

/// Sums a series by its label so a chart stays readable on a month of runs.
List<_Bar> _plannedAgainstActual(Iterable<(String label, String first, String second)> rows) {
  final Map<String, (Decimal, Decimal)> sums = <String, (Decimal, Decimal)>{};
  for (final (label, first, second) in rows) {
    final (Decimal a, Decimal b) = sums[label] ?? (Decimal.zero, Decimal.zero);
    sums[label] = (a + _decimal(first), b + _decimal(second));
  }
  final List<MapEntry<String, (Decimal, Decimal)>> sorted = sums.entries.toList()
    ..sort((left, right) {
      final Decimal l = left.value.$1 + left.value.$2;
      final Decimal r = right.value.$1 + right.value.$2;
      return r.compareTo(l);
    });
  return <_Bar>[
    for (final entry in sorted.take(6))
      _Bar(label: entry.key, first: entry.value.$1, second: entry.value.$2),
  ];
}

Decimal _decimal(String? raw) {
  if (raw == null || raw.isEmpty) return Decimal.zero;
  try {
    return Quantity.parse(raw).value;
  } on Object {
    return Decimal.zero;
  }
}

/// One grouped bar chart: [first] and, when present, [second] side by side.
final class _ChartCard extends StatelessWidget {
  const _ChartCard({required this.title, required this.semanticLabel, required this.bars});

  final String title;
  final String semanticLabel;
  final List<_Bar> bars;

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

/// CSV is quoted per the RFC's simplest rule: a field with a separator, a quote
/// or a newline is wrapped, and its quotes are doubled.
String _csvLine(List<Object?> values) =>
    values.map((value) => _csvField('${value ?? ''}')).join(',');

String _csvField(String value) {
  if (!value.contains(RegExp('[,"\n]'))) return value;
  return '"${value.replaceAll('"', '""')}"';
}

String _wasteCsv(AppLocalizations l10n, WasteReport report) {
  return <String>[
    _csvLine(<Object?>[
      l10n.reports_run,
      l10n.reports_material,
      l10n.reports_planned,
      l10n.reports_actual,
      l10n.reports_wasteQty,
      l10n.reports_wastePercent,
    ]),
    for (final row in report.rows)
      _csvLine(<Object?>[
        row.runNo,
        row.materialName,
        row.plannedQty,
        row.actualQty,
        row.wasteQty,
        row.wastePercent,
      ]),
  ].join('\n');
}

String _outputCsv(AppLocalizations l10n, OutputReport report, {required bool includeCosts}) {
  return <String>[
    _csvLine(<Object?>[
      l10n.reports_item,
      l10n.reports_good,
      l10n.reports_reject,
      l10n.reports_runs,
      if (includeCosts) l10n.reports_cost,
    ]),
    for (final row in report.rows)
      _csvLine(<Object?>[
        row.itemName,
        row.goodQty,
        row.rejectQty,
        row.runs,
        if (includeCosts) row.totalCostBase,
      ]),
  ].join('\n');
}

String _fuelCsv(AppLocalizations l10n, FuelReport report, {required bool includeCosts}) {
  return <String>[
    _csvLine(<Object?>[
      l10n.reports_equipment,
      l10n.reports_quantity,
      if (includeCosts) l10n.reports_cost,
      l10n.reports_logs,
    ]),
    for (final row in report.rows)
      _csvLine(<Object?>[
        row.equipmentName ?? row.equipmentCode ?? row.equipmentId,
        row.quantity,
        if (includeCosts) row.totalCostBase,
        row.logs,
      ]),
  ].join('\n');
}
