import 'package:bkdash_api_client/bkdash_api_client.dart';
import 'package:dio/dio.dart';

import '../domain/worker.dart';

/// What the worker screens need from the network.
abstract interface class WorkersSource {
  Future<WorkerPage> list({
    String? search,
    WorkerStatus? status,
    PayType? payType,
    int limit,
    int offset,
  });

  Future<Worker> get(String workerId);

  /// `POST /v1/workers` — omits an absent optional field.
  Future<Worker> create(WorkerWrite write, {required String idempotencyKey});

  /// `PATCH /v1/workers/:id` — a present null clears an optional field and
  /// `code` is never sent.
  Future<Worker> update(String workerId, WorkerWrite write, {required String idempotencyKey});

  /// `GET /v1/workers/:id/rates` — newest period first.
  Future<List<WorkerRate>> rates(String workerId);

  /// `POST /v1/workers/:id/rates` — a new effective-dated period.
  Future<WorkerRate> addRate(
    String workerId,
    WorkerRateWrite write, {
    required String idempotencyKey,
  });
}

/// The worker routes in the app's types.
final class WorkersRepository implements WorkersSource {
  WorkersRepository(this._dio);

  final Dio _dio;

  static Options _keyed(String idempotencyKey) => Options(
    headers: <String, Object?>{Idempotency.header: idempotencyKey},
    extra: <String, Object?>{Idempotency.extraKey: idempotencyKey},
  );

  @override
  Future<WorkerPage> list({
    String? search,
    WorkerStatus? status,
    PayType? payType,
    int limit = 20,
    int offset = 0,
  }) async {
    final String trimmed = search?.trim() ?? '';
    final Response<dynamic> response = await _dio.get<dynamic>(
      '/v1/workers',
      queryParameters: <String, Object?>{
        'search': ?(trimmed.isEmpty ? null : trimmed),
        'status': ?status?.wireName,
        'payType': ?payType?.wireName,
        'limit': limit,
        'offset': offset,
      },
    );
    return WorkerPage.fromJson(_object(response, 'GET /v1/workers'));
  }

  @override
  Future<Worker> get(String workerId) async {
    final Response<dynamic> response = await _dio.get<dynamic>('/v1/workers/$workerId');
    return _worker(response, 'GET /v1/workers/:id');
  }

  @override
  Future<Worker> create(WorkerWrite write, {required String idempotencyKey}) async {
    final Response<dynamic> response = await _dio.post<dynamic>(
      '/v1/workers',
      data: write.toJson(includeNulls: false),
      options: _keyed(idempotencyKey),
    );
    return _worker(response, 'POST /v1/workers');
  }

  @override
  Future<Worker> update(
    String workerId,
    WorkerWrite write, {
    required String idempotencyKey,
  }) async {
    final Response<dynamic> response = await _dio.patch<dynamic>(
      '/v1/workers/$workerId',
      data: write.toJson(includeNulls: true),
      options: _keyed(idempotencyKey),
    );
    return _worker(response, 'PATCH /v1/workers/:id');
  }

  @override
  Future<List<WorkerRate>> rates(String workerId) async {
    final Response<dynamic> response = await _dio.get<dynamic>('/v1/workers/$workerId/rates');
    final Map<String, Object?> data = _object(response, 'GET /v1/workers/:id/rates');
    final Object? rows = data['rates'];
    if (rows is! List<Object?>) {
      throw const FormatException('GET /v1/workers/:id/rates must carry a rates list');
    }
    return <WorkerRate>[
      for (final row in rows)
        if (row is Map<String, Object?>)
          WorkerRate.fromJson(row)
        else
          throw const FormatException('a worker rate row must be an object'),
    ];
  }

  @override
  Future<WorkerRate> addRate(
    String workerId,
    WorkerRateWrite write, {
    required String idempotencyKey,
  }) async {
    final Response<dynamic> response = await _dio.post<dynamic>(
      '/v1/workers/$workerId/rates',
      data: write.toJson(),
      options: _keyed(idempotencyKey),
    );
    final Map<String, Object?> data = _object(response, 'POST /v1/workers/:id/rates');
    final Object? rate = data['rate'];
    if (rate is! Map<String, Object?>) {
      throw const FormatException('POST /v1/workers/:id/rates must carry a rate');
    }
    return WorkerRate.fromJson(rate);
  }

  Map<String, Object?> _object(Response<dynamic> response, String route) {
    final Object? data = response.data;
    if (data is! Map<String, Object?>) {
      throw FormatException('$route must answer a JSON object');
    }
    return data;
  }

  Worker _worker(Response<dynamic> response, String route) {
    final Map<String, Object?> data = _object(response, route);
    final Object? worker = data['worker'];
    if (worker is! Map<String, Object?>) {
      throw FormatException('$route must carry a worker');
    }
    return Worker.fromJson(worker);
  }
}
