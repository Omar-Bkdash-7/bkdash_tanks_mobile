import 'package:dio/dio.dart';

import '../domain/dashboard_snapshot.dart';

/// `GET /v1/dashboard` in the app's types.
///
/// It reads the body through the session's own Dio, so the auth header, the
/// correlation id and the failure mapping apply exactly as they do to every
/// other call. The body is parsed by [DashboardSnapshot] rather than by the
/// generated client: the contract types each part as one of two objects, and
/// the generated union accessor would make a five-card screen read like a type
/// switch.
abstract interface class DashboardSource {
  Future<DashboardSnapshot> fetch();
}

final class DashboardRepository implements DashboardSource {
  DashboardRepository(this._dio);

  final Dio _dio;

  /// One dashboard. Throws [AppFailure] (from the HTTP stack) or a
  /// [FormatException] for a body that does not match the contract.
  @override
  Future<DashboardSnapshot> fetch() async {
    final Response<dynamic> response = await _dio.get<dynamic>('/v1/dashboard');
    final Object? data = response.data;
    if (data is! Map<String, Object?>) {
      throw const FormatException('GET /v1/dashboard must answer a JSON object');
    }
    return DashboardSnapshot.fromJson(data);
  }
}
