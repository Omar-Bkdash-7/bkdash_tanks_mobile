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
  }) {
    return _parse(
      'waste',
      from: from,
      to: to,
      equipmentId: equipmentId,
      itemId: itemId,
      parse: WasteReport.fromJson,
      route: 'GET /v1/production-runs/reports/waste',
    );
  }

  @override
  Future<OutputReport> output({
    required BusinessDate from,
    required BusinessDate to,
    String? equipmentId,
    String? itemId,
  }) {
    return _parse(
      'output',
      from: from,
      to: to,
      equipmentId: equipmentId,
      itemId: itemId,
      parse: OutputReport.fromJson,
      route: 'GET /v1/production-runs/reports/output',
    );
  }

  @override
  Future<FuelReport> fuel({
    required BusinessDate from,
    required BusinessDate to,
    String? equipmentId,
    String? itemId,
  }) {
    return _parse(
      'fuel',
      from: from,
      to: to,
      equipmentId: equipmentId,
      itemId: itemId,
      parse: FuelReport.fromJson,
      route: 'GET /v1/production-runs/reports/fuel',
    );
  }

  Future<T> _parse<T>(
    String report, {
    required BusinessDate from,
    required BusinessDate to,
    required String? equipmentId,
    required String? itemId,
    required T Function(Map<String, Object?>) parse,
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
    return Isolate.run(() => parse(_decode(body, route)));
  }

  /// A parse failure names the route and keeps the raw body out of the log.
  static Map<String, Object?> _decode(String body, String route) {
    final Object? data = jsonDecode(body);
    if (data is! Map<String, Object?>) {
      throw FormatException('$route must answer a JSON object');
    }
    return data;
  }
}
