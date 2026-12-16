import 'package:bkdash_core/bkdash_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../sales/application/sales_config.dart';
import '../data/reports_repository.dart';
import '../domain/production_report.dart';

final reportsRepositoryProvider = Provider<ReportsSource>((ref) {
  return ReportsRepository(ref.watch(authStackProvider).http.dio);
});

/// The window the reports screen shows; one value for all three tabs.
final reportPeriodProvider = NotifierProvider<ReportPeriodController, ReportPeriod>(
  ReportPeriodController.new,
);

/// Keeps the chosen window; the screen's presets and its date picker write it.
final class ReportPeriodController extends Notifier<ReportPeriod> {
  @override
  ReportPeriod build() {
    final BusinessDate today = currentBusinessDate(ref.read(clockProvider).now());
    return ReportPeriod(from: BusinessDate(today.year, today.month, 1), to: today);
  }

  void set(ReportPeriod period) => state = period;
}

final wasteReportProvider = FutureProvider.autoDispose.family<WasteReport, ReportPeriod>(
  (ref, period) => ref.watch(reportsRepositoryProvider).waste(from: period.from, to: period.to),
);

final outputReportProvider = FutureProvider.autoDispose.family<OutputReport, ReportPeriod>(
  (ref, period) => ref.watch(reportsRepositoryProvider).output(from: period.from, to: period.to),
);

final fuelReportProvider = FutureProvider.autoDispose.family<FuelReport, ReportPeriod>(
  (ref, period) => ref.watch(reportsRepositoryProvider).fuel(from: period.from, to: period.to),
);
