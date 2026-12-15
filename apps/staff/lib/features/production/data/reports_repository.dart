import 'dart:convert';
import 'dart:isolate';

import 'package:bkdash_core/bkdash_core.dart';
import 'package:dio/dio.dart';

import '../domain/production_report.dart';

/// What the reports screen needs from the three report routes.
abstract interface class ReportsSource {
  Future<WasteReport> waste({
    required BusinessDate from,
    required BusinessDate to,
    String? equipmentId,
    String? itemId,
  });

  Future<OutputReport> output({
    required BusinessDate from,
    required BusinessDate to,
    String? equipmentId,
    String? itemId,
  });

  Future<FuelReport> fuel({
    required BusinessDate from,
    required BusinessDate to,
    String? equipmentId,
    String? itemId,
  });
}

/// `/v1/production-runs/reports/*`.
///
/// A month of runs is hundreds of rows, and the JSON decode plus the model
/// construction is the slow part of opening the report. The body is read as
/// text and parsed in an isolate with [Isolate.run], so the frame loop keeps
/// running while the table is built. The models are plain Dart objects, so the
/// result crosses the isolate boundary unchanged.
final class ReportsRepository implements ReportsSource {
  ReportsRepository(this._dio);

  final Dio _dio;

  @override
  Future<WasteReport> waste({
    required BusinessDate from,
    required BusinessDate to,
    String? equipmentId,
    String? itemId,
  }) async {
    final Object? parsed = await _parse(
      'waste',
      from: from,
      to: to,
      equipmentId: equipmentId,
      itemId: itemId,
      route: 'GET /v1/production-runs/reports/waste',
    );
    return parsed as WasteReport;
  }

  @override
  Future<OutputReport> output({
    required BusinessDate from,
    required BusinessDate to,
    String? equipmentId,
    String? itemId,
  }) async {
    // The contract's output report has no item filter; only the waste report
    // accepts one, so the parameter is kept for the shared interface but
    // never sent here.
    final Object? parsed = await _parse(
      'output',
      from: from,
      to: to,
      equipmentId: equipmentId,
      itemId: null,
      route: 'GET /v1/production-runs/reports/output',
    );
    return parsed as OutputReport;
  }

  @override
  Future<FuelReport> fuel({
    required BusinessDate from,
    required BusinessDate to,
    String? equipmentId,
    String? itemId,
  }) async {
    // Fuel is reported per equipment; only the waste report filters by item.
    final Object? parsed = await _parse(
      'fuel',
      from: from,
      to: to,
      equipmentId: equipmentId,
      itemId: null,
      route: 'GET /v1/production-runs/reports/fuel',
    );
    return parsed as FuelReport;
  }

  Future<Object?> _parse(
    String report, {
    required BusinessDate from,
    required BusinessDate to,
    required String? equipmentId,
    required String? itemId,
    required String route,
  }) async {
    final Response<String> response = await _dio.get<String>(
      '/v1/production-runs/reports/$report',
      queryParameters: <String, Object?>{
        'from': from.iso8601,
        'to': to.iso8601,
        'equipmentId': ?equipmentId,
        'itemId': ?itemId,
      },
      options: Options(responseType: ResponseType.plain),
    );
    final String body = response.data ?? '';
    return Isolate.run(() => _parseReport(report, body, route));
  }
}

/// Decodes and parses one report body in a worker isolate.
///
/// A top-level function taking only strings crosses the isolate boundary; a
/// model tear-off (a generic closure over `T`) does not.
Object? _parseReport(String report, String body, String route) {
  final Map<String, Object?> json = _decodeReport(body, route);
  return switch (report) {
    'waste' => WasteReport.fromJson(json),
    'output' => OutputReport.fromJson(json),
    'fuel' => FuelReport.fromJson(json),
    _ => throw ArgumentError.value(report, 'report'),
  };
}

/// A parse failure names the route and keeps the raw body out of the log.
Map<String, Object?> _decodeReport(String body, String route) {
  final Object? data = jsonDecode(body);
  if (data is! Map<String, Object?>) {
    throw FormatException('$route must answer a JSON object');
  }
  return data;
}
