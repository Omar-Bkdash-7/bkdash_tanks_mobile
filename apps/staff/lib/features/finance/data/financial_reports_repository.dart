import 'dart:convert';
import 'dart:isolate';

import 'package:bkdash_core/bkdash_core.dart';
import 'package:dio/dio.dart';

import '../domain/financial_report.dart';

/// What the financial reports screen needs from the four report routes.
abstract interface class FinancialReportsSource {
  Future<ProfitLossReport> profitLoss({required BusinessDate from, required BusinessDate to});

  Future<CashFlowReport> cashFlow({required BusinessDate from, required BusinessDate to});

  Future<CategoryExpenseReport> expenses({required BusinessDate from, required BusinessDate to});

  Future<TankCostReport> tankCost({required BusinessDate from, required BusinessDate to});
}

/// `/v1/reports/*` for S8.5.
///
/// The gateway's strict Zod schema accepts only the inclusive business dates
/// `from` and `to` (`reportPeriodQuery = z.object({from, to}).strict()`), and
/// the reports always answer in the deployment's base currency; sending a
/// `currency` or any other parameter is a 400. Cash flow carries each
/// account's own currency and the base value of its net.
///
/// The body is read as text and decoded and parsed with [Isolate.run], so a
/// large report never blocks the frame loop. The models are plain Dart objects
/// and cross the isolate boundary unchanged.
final class FinancialReportsRepository implements FinancialReportsSource {
  FinancialReportsRepository(this._dio);

  final Dio _dio;

  @override
  Future<ProfitLossReport> profitLoss({required BusinessDate from, required BusinessDate to}) =>
      _report<ProfitLossReport>('profit-loss', from: from, to: to);

  @override
  Future<CashFlowReport> cashFlow({required BusinessDate from, required BusinessDate to}) =>
      _report<CashFlowReport>('cash-flow', from: from, to: to);

  @override
  Future<CategoryExpenseReport> expenses({required BusinessDate from, required BusinessDate to}) =>
      _report<CategoryExpenseReport>('expenses', from: from, to: to);

  @override
  Future<TankCostReport> tankCost({required BusinessDate from, required BusinessDate to}) =>
      _report<TankCostReport>('tank-cost', from: from, to: to);

  Future<T> _report<T>(
    String report, {
    required BusinessDate from,
    required BusinessDate to,
  }) async {
    final String route = 'GET /v1/reports/$report';
    final Response<String> response = await _dio.get<String>(
      '/v1/reports/$report',
      queryParameters: <String, Object?>{'from': from.iso8601, 'to': to.iso8601},
      options: Options(responseType: ResponseType.plain),
    );
    final String body = response.data ?? '';
    final Object? parsed = await Isolate.run(() => _parseFinancialReport(report, body, route));
    return parsed as T;
  }
}

/// Decodes and parses one financial report body in a worker isolate.
///
/// Kept top-level (not a closure) so [Isolate.run] can send the work to a
/// separate isolate. A parse failure names the route and never echoes the raw
/// body into the error or the log.
Object? _parseFinancialReport(String report, String body, String route) {
  final Map<String, Object?> json = _decodeFinancialReport(body, route);
  try {
    return switch (report) {
      'profit-loss' => ProfitLossReport.fromJson(json),
      'cash-flow' => CashFlowReport.fromJson(json),
      'expenses' => CategoryExpenseReport.fromJson(json),
      'tank-cost' => TankCostReport.fromJson(json),
      _ => throw ArgumentError.value(report, 'report'),
    };
  } on FormatException catch (error) {
    throw FormatException('$route: ${error.message}');
  }
}

/// A decode failure names the route and keeps the raw body out of the log.
Map<String, Object?> _decodeFinancialReport(String body, String route) {
  final Object? data;
  try {
    data = jsonDecode(body);
  } on FormatException {
    throw FormatException('$route did not answer valid JSON');
  }
  if (data is! Map<String, Object?>) {
    throw FormatException('$route must answer a JSON object');
  }
  return data;
}
