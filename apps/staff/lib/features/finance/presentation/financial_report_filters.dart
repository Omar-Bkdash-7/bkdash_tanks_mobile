import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../sales/application/sales_config.dart';
import '../application/financial_reports_controller.dart';

/// The period presets, the exact range picker and the currency selector; one
/// window and display currency drive all four tabs.
final class FinancialReportFilters extends ConsumerWidget {
  const FinancialReportFilters({
    super.key,
    required this.period,
    required this.selectedCurrency,
    required this.currencies,
  });

  final FinancialReportPeriod period;

  /// The chosen display currency, or null for every currency.
  final String? selectedCurrency;
  final List<String> currencies;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final DateTime now = ref.read(clockProvider).now();

    return Padding(
      padding: const EdgeInsets.fromLTRB(BkdSpacing.md, BkdSpacing.xs, BkdSpacing.md, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: <Widget>[
                for (final preset in FinancialReportPreset.values)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: BkdSpacing.xxs),
                    child: FilterChip(
                      key: Key('finance_report_period_${preset.keyName}'),
                      label: Text(_presetLabel(l10n, preset)),
                      selected: period == preset.periodFor(now),
                      onSelected: (_) => ref
                          .read(financialReportPeriodProvider.notifier)
                          .set(preset.periodFor(now)),
                    ),
                  ),
                IconButton(
                  key: const Key('finance_report_range'),
                  tooltip: l10n.finance_reportChooseRange,
                  icon: const Icon(Icons.date_range_outlined),
                  onPressed: () => _pickRange(context, ref, now),
                ),
              ],
            ),
          ),
          Wrap(
            spacing: BkdSpacing.xs,
            runSpacing: BkdSpacing.xxs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              Text(
                l10n.finance_reportCurrency,
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
              ),
              ChoiceChip(
                key: const Key('finance_report_currency_all'),
                label: Text(l10n.finance_reportCurrencyAll),
                selected: selectedCurrency == null,
                onSelected: (_) => ref.read(financialReportCurrencyProvider.notifier).set(null),
              ),
              for (final code in currencies)
                ChoiceChip(
                  key: Key('finance_report_currency_$code'),
                  label: Text(code),
                  selected: code == selectedCurrency,
                  onSelected: (_) => ref.read(financialReportCurrencyProvider.notifier).set(code),
                ),
            ],
          ),
        ],
      ),
    );
  }

  String _presetLabel(AppLocalizations l10n, FinancialReportPreset preset) {
    return switch (preset) {
      FinancialReportPreset.thisMonth => l10n.finance_reportThisMonth,
      FinancialReportPreset.lastMonth => l10n.finance_reportLastMonth,
      FinancialReportPreset.thisYear => l10n.finance_reportThisYear,
    };
  }

  Future<void> _pickRange(BuildContext context, WidgetRef ref, DateTime now) async {
    final BusinessDate today = currentBusinessDate(now);
    final DateTime first = DateTime(2020);
    final DateTime last = DateTime(today.year + 1, 12, 31);
    DateTime start = DateTime(period.from.year, period.from.month, period.from.day);
    DateTime end = DateTime(period.to.year, period.to.month, period.to.day);
    if (start.isBefore(first)) start = first;
    if (start.isAfter(last)) start = last;
    if (end.isBefore(first)) end = first;
    if (end.isAfter(last)) end = last;
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: first,
      lastDate: last,
      initialDateRange: DateTimeRange(start: start, end: end),
    );
    if (picked == null || !context.mounted) return;
    ref
        .read(financialReportPeriodProvider.notifier)
        .set(
          FinancialReportPeriod(
            from: currentBusinessDate(picked.start),
            to: currentBusinessDate(picked.end),
          ),
        );
  }
}
