import 'package:bkdash_api_client/bkdash_api_client.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:dio/dio.dart';

import '../domain/attendance.dart';

/// What the attendance roll-call needs from the network.
abstract interface class AttendanceSource {
  Future<AttendancePage> list({
    String? workerId,
    BusinessDate? from,
    BusinessDate? to,
    AttendanceStatus? status,
    int limit,
    int offset,
  });

  /// `POST /v1/attendance` — one worker-day; a duplicate is 409.
  Future<AttendanceRecord> record(AttendanceRecordWrite write, {required String idempotencyKey});

  /// `POST /v1/attendance/bulk` — all or nothing; returns the count written.
  Future<int> submitBulk(AttendanceBulkWrite write, {required String idempotencyKey});
}

/// The attendance routes in the app's types.
final class AttendanceRepository implements AttendanceSource {
  AttendanceRepository(this._dio);

  final Dio _dio;

  static Options _keyed(String idempotencyKey) => Options(
    headers: <String, Object?>{Idempotency.header: idempotencyKey},
    extra: <String, Object?>{Idempotency.extraKey: idempotencyKey},
  );

  @override
  Future<AttendancePage> list({
    String? workerId,
    BusinessDate? from,
    BusinessDate? to,
    AttendanceStatus? status,
    int limit = 20,
    int offset = 0,
  }) async {
    final Response<dynamic> response = await _dio.get<dynamic>(
      '/v1/attendance',
      queryParameters: <String, Object?>{
        'workerId': ?workerId,
        'from': ?from?.iso8601,
        'to': ?to?.iso8601,
        'status': ?status?.wireName,
        'limit': limit,
        'offset': offset,
      },
    );
    final Object? data = response.data;
    if (data is! Map<String, Object?>) {
      throw const FormatException('GET /v1/attendance must answer a JSON object');
    }
    return AttendancePage.fromJson(data);
  }

  @override
  Future<AttendanceRecord> record(
    AttendanceRecordWrite write, {
    required String idempotencyKey,
  }) async {
    final Response<dynamic> response = await _dio.post<dynamic>(
      '/v1/attendance',
      data: write.toJson(),
      options: _keyed(idempotencyKey),
    );
    final Object? data = response.data;
    if (data is! Map<String, Object?>) {
      throw const FormatException('POST /v1/attendance must answer a JSON object');
    }
    final Object? record = data['record'];
    if (record is! Map<String, Object?>) {
      throw const FormatException('POST /v1/attendance must carry a record');
    }
    return AttendanceRecord.fromJson(record);
  }

  @override
  Future<int> submitBulk(AttendanceBulkWrite write, {required String idempotencyKey}) async {
    final Response<dynamic> response = await _dio.post<dynamic>(
      '/v1/attendance/bulk',
      data: write.toJson(),
      options: _keyed(idempotencyKey),
    );
    final Object? data = response.data;
    if (data is! Map<String, Object?>) {
      throw const FormatException('POST /v1/attendance/bulk must answer a JSON object');
    }
    final Object? recorded = data['recorded'];
    if (recorded is! int) {
      throw const FormatException('POST /v1/attendance/bulk must carry a recorded count');
    }
    return recorded;
  }
}
