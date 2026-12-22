import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../application/reports_controller.dart';
import '../domain/production_report.dart';
import 'fuel_report_tab.dart';
import 'output_report_tab.dart';
import 'reports_period_bar.dart';
import 'waste_report_tab.dart';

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
              ReportsPeriodBar(period: period),
              Expanded(
                child: TabBarView(
                  children: <Widget>[
                    WasteReportTab(period: period),
                    OutputReportTab(period: period),
                    FuelReportTab(period: period),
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
