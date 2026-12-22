import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../sales/application/sales_config.dart';
import '../application/reports_controller.dart';
import '../domain/production_report.dart';

/// The preset chips and the exact range; one window drives every tab.
final class ReportsPeriodBar extends ConsumerWidget {
  const ReportsPeriodBar({super.key, required this.period});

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
