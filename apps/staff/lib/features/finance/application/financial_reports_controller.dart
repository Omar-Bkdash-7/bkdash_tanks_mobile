import 'package:bkdash_core/bkdash_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../sales/application/sales_config.dart';
import '../data/financial_reports_repository.dart';
import '../domain/financial_report.dart';

final financialReportsRepositoryProvider = Provider<FinancialReportsSource>((ref) {
  return FinancialReportsRepository(ref.watch(authStackProvider).http.dio);
});

/// The inclusive business-date window the reports screen shows.
final class FinancialReportPeriod {
  const FinancialReportPeriod({required this.from, required this.to});

  final BusinessDate from;
  final BusinessDate to;

  @override
  bool operator ==(Object other) =>
      other is FinancialReportPeriod && other.from == from && other.to == to;

  @override
  int get hashCode => Object.hash(from, to);
}

/// The three quick windows offered above the reports.
enum FinancialReportPreset {
  thisMonth('thisMonth'),
  lastMonth('lastMonth'),
  thisYear('thisYear');

  const FinancialReportPreset(this.keyName);

  /// The suffix of the preset chip's widget key.
  final String keyName;

  /// The period this preset covers on the device day of [now].
  FinancialReportPeriod periodFor(DateTime now) {
    final BusinessDate today = currentBusinessDate(now);
    final BusinessDate monthStart = BusinessDate(today.year, today.month, 1);
    return switch (this) {
      FinancialReportPreset.thisMonth => FinancialReportPeriod(from: monthStart, to: today),
      FinancialReportPreset.lastMonth => _lastMonth(today),
      FinancialReportPreset.thisYear => FinancialReportPeriod(
        from: BusinessDate(today.year, 1, 1),
        to: today,
      ),
    };
  }

  static FinancialReportPeriod _lastMonth(BusinessDate today) {
    final DateTime lastDay = DateTime(today.year, today.month, 0);
    final BusinessDate end = BusinessDate(lastDay.year, lastDay.month, lastDay.day);
    return FinancialReportPeriod(from: BusinessDate(end.year, end.month, 1), to: end);
  }
}

/// The window the reports screen shows; one value for all four tabs.
final financialReportPeriodProvider =
    NotifierProvider<FinancialReportPeriodController, FinancialReportPeriod>(
      FinancialReportPeriodController.new,
    );

/// Keeps the chosen window; the screen's presets and its date picker write it.
final class FinancialReportPeriodController extends Notifier<FinancialReportPeriod> {
  @override
  FinancialReportPeriod build() {
    return FinancialReportPreset.thisMonth.periodFor(ref.read(clockProvider).now());
  }

  void set(FinancialReportPeriod period) {
    if (period != state) state = period;
  }
}

/// The currency the cash-flow tab is narrowed to; null shows every currency.
///
/// It is deliberately not part of any request: the gateway's report routes
/// take only `from` and `to` and always answer base-currency amounts. The
/// selector only narrows rows the backend already returned in that currency;
/// it never converts or re-totals a report.
final financialReportCurrencyProvider =
    NotifierProvider<FinancialReportCurrencyController, String?>(
      FinancialReportCurrencyController.new,
    );

final class FinancialReportCurrencyController extends Notifier<String?> {
  @override
  String? build() => null;

  void set(String? currency) {
    if (currency != state) state = currency;
  }
}

/// A report plus the moment the app received it ("as of" stamp).
final class FinancialReportResult<T> {
  const FinancialReportResult({required this.report, required this.asOf});

  final T report;
  final DateTime asOf;
}

Future<FinancialReportResult<T>> _loadReport<T>(
  Ref ref,
  FinancialReportPeriod period,
  Future<T> Function(FinancialReportsSource source, FinancialReportPeriod period) fetch,
) async {
  final T report = await fetch(ref.watch(financialReportsRepositoryProvider), period);
  return FinancialReportResult<T>(report: report, asOf: ref.read(clockProvider).now());
}

/// Failures surface once in the frame's error state, which offers a manual
/// retry; Riverpod's automatic backoff retry would hide that and repeat a
/// failing request behind the user's back.
Duration? _noAutoRetry(int retryCount, Object error) => null;

final profitLossReportProvider = FutureProvider.autoDispose
    .family<FinancialReportResult<ProfitLossReport>, FinancialReportPeriod>(
      (ref, period) => _loadReport<ProfitLossReport>(
        ref,
        period,
        (source, value) => source.profitLoss(from: value.from, to: value.to),
      ),
      retry: _noAutoRetry,
    );

final cashFlowReportProvider = FutureProvider.autoDispose
    .family<FinancialReportResult<CashFlowReport>, FinancialReportPeriod>(
      (ref, period) => _loadReport<CashFlowReport>(
        ref,
        period,
        (source, value) => source.cashFlow(from: value.from, to: value.to),
      ),
      retry: _noAutoRetry,
    );

final categoryExpenseReportProvider = FutureProvider.autoDispose
    .family<FinancialReportResult<CategoryExpenseReport>, FinancialReportPeriod>(
      (ref, period) => _loadReport<CategoryExpenseReport>(
        ref,
        period,
        (source, value) => source.expenses(from: value.from, to: value.to),
      ),
      retry: _noAutoRetry,
    );

final tankCostReportProvider = FutureProvider.autoDispose
    .family<FinancialReportResult<TankCostReport>, FinancialReportPeriod>(
      (ref, period) => _loadReport<TankCostReport>(
        ref,
        period,
        (source, value) => source.tankCost(from: value.from, to: value.to),
      ),
      retry: _noAutoRetry,
    );
