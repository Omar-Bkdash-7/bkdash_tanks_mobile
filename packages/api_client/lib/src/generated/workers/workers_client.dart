import 'dart:convert' as convert;

import 'package:dio/dio.dart' show Dio, Options, ResponseType, CancelToken;

import 'models/worker_create_request.dart' as models show WorkerCreateRequest;
import 'models/worker_create_response.dart' as models show WorkerCreateResponse;
import 'models/worker_rate_add_request.dart' as models show WorkerRateAddRequest;
import 'models/worker_rate_add_response.dart' as models show WorkerRateAddResponse;
import 'models/worker_rates_list_response.dart' as models show WorkerRatesListResponse;
import 'models/worker_update_request.dart' as models show WorkerUpdateRequest;
import 'models/workers_list_response.dart' as models show WorkersListResponse;

class WorkersClient {
  WorkersClient(this._transport);

  final Dio _transport;

  /// List workers
  Future<models.WorkersListResponse> workersControllerList({
    Map<String, Object?> extra = const {
      "openapi.servers": [
        {
          "url": "http://localhost:3000",
          "description": "The local development origin: this document was generated without GATEWAY_PUBLIC_URL(S). Paths already include /v1.",
        },
      ],
      "openapi.security": [
        {"authAccessToken": []},
      ],
      "openapi.securitySchemes": {
        "authAccessToken": {"type": "http", "scheme": "bearer", "bearerFormat": "JWT"},
      },
    },
    CancelToken? cancelToken,
    Options? options,
  }) async {
    final _options = (options ?? Options()).copyWith(
      method: "GET",
      responseType: ResponseType.json,
      extra: {...?options?.extra, ...extra},
      headers: {...?options?.headers, 'Accept': "application/json"},
      validateStatus: (status) => status != null && (status == 200),
    );
    final response = await _transport.request<dynamic>(
      "/v1/workers",
      options: _options,
      cancelToken: cancelToken,
    );
    return models.WorkersListResponse.fromJson(response.data as Map<String, Object?>);
  }

  /// Create a worker
  ///
  /// The pay type and currency are the hiring decision.
  Future<models.WorkerCreateResponse> workersControllerCreate({
    Map<String, Object?> extra = const {
      "openapi.servers": [
        {
          "url": "http://localhost:3000",
          "description": "The local development origin: this document was generated without GATEWAY_PUBLIC_URL(S). Paths already include /v1.",
        },
      ],
      "openapi.security": [
        {"authAccessToken": []},
      ],
      "openapi.securitySchemes": {
        "authAccessToken": {"type": "http", "scheme": "bearer", "bearerFormat": "JWT"},
      },
    },
    CancelToken? cancelToken,
    Options? options,

    /// Send one on every write. The same key with the same body replays the first answer instead of performing the write twice; the same key with a different body is 409 key_conflict; an identical request still running is 409 request_in_progress. 8–100 characters, unique per user intent. Auth/session routes and the read-only stock-availability POST are exempt.
    String? idempotencyKey,
    required models.WorkerCreateRequest body,
  }) async {
    final _options = (options ?? Options()).copyWith(
      method: "POST",
      responseType: ResponseType.json,
      extra: {...?options?.extra, ...extra},
      contentType: "application/json",
      headers: {
        for (final entry in (options?.headers ?? const <String, Object?>{}).entries)
          if (entry.key.toLowerCase() != 'content-type') entry.key: entry.value,
        'Accept': "application/json",
        if (idempotencyKey != null) "Idempotency-Key": idempotencyKey,
      },
      validateStatus: (status) => status != null && (status == 201),
    );
    final response = await _transport.request<dynamic>(
      "/v1/workers",
      options: _options,
      data: convert.jsonEncode(body),
      cancelToken: cancelToken,
    );
    return models.WorkerCreateResponse.fromJson(response.data as Map<String, Object?>);
  }

  /// One worker
  Future<models.WorkerCreateResponse> workersControllerGet({
    Map<String, Object?> extra = const {
      "openapi.servers": [
        {
          "url": "http://localhost:3000",
          "description": "The local development origin: this document was generated without GATEWAY_PUBLIC_URL(S). Paths already include /v1.",
        },
      ],
      "openapi.security": [
        {"authAccessToken": []},
      ],
      "openapi.securitySchemes": {
        "authAccessToken": {"type": "http", "scheme": "bearer", "bearerFormat": "JWT"},
      },
    },
    CancelToken? cancelToken,
    Options? options,
    required String workerId,
  }) async {
    if (const {'', '.', '..'}.contains(Uri.encodeComponent(workerId))) {
      throw ArgumentError('Invalid path segment.');
    }
    final _options = (options ?? Options()).copyWith(
      method: "GET",
      responseType: ResponseType.json,
      extra: {...?options?.extra, ...extra},
      headers: {...?options?.headers, 'Accept': "application/json"},
      validateStatus: (status) => status != null && (status == 200),
    );
    final response = await _transport.request<dynamic>(
      "/v1/workers/" + Uri.encodeComponent(workerId),
      options: _options,
      cancelToken: cancelToken,
    );
    return models.WorkerCreateResponse.fromJson(response.data as Map<String, Object?>);
  }

  /// Edit a worker
  ///
  /// Absent = unchanged, null clears. A pay change is written to the audit trail.
  Future<models.WorkerCreateResponse> workersControllerUpdate({
    Map<String, Object?> extra = const {
      "openapi.servers": [
        {
          "url": "http://localhost:3000",
          "description": "The local development origin: this document was generated without GATEWAY_PUBLIC_URL(S). Paths already include /v1.",
        },
      ],
      "openapi.security": [
        {"authAccessToken": []},
      ],
      "openapi.securitySchemes": {
        "authAccessToken": {"type": "http", "scheme": "bearer", "bearerFormat": "JWT"},
      },
    },
    CancelToken? cancelToken,
    Options? options,
    required String workerId,

    /// Send one on every write. The same key with the same body replays the first answer instead of performing the write twice; the same key with a different body is 409 key_conflict; an identical request still running is 409 request_in_progress. 8–100 characters, unique per user intent. Auth/session routes and the read-only stock-availability POST are exempt.
    String? idempotencyKey,
    required models.WorkerUpdateRequest body,
  }) async {
    if (const {'', '.', '..'}.contains(Uri.encodeComponent(workerId))) {
      throw ArgumentError('Invalid path segment.');
    }
    final _options = (options ?? Options()).copyWith(
      method: "PATCH",
      responseType: ResponseType.json,
      extra: {...?options?.extra, ...extra},
      contentType: "application/json",
      headers: {
        for (final entry in (options?.headers ?? const <String, Object?>{}).entries)
          if (entry.key.toLowerCase() != 'content-type') entry.key: entry.value,
        'Accept': "application/json",
        if (idempotencyKey != null) "Idempotency-Key": idempotencyKey,
      },
      validateStatus: (status) => status != null && (status == 200),
    );
    final response = await _transport.request<dynamic>(
      "/v1/workers/" + Uri.encodeComponent(workerId),
      options: _options,
      data: convert.jsonEncode(body),
      cancelToken: cancelToken,
    );
    return models.WorkerCreateResponse.fromJson(response.data as Map<String, Object?>);
  }

  /// The pay history of one worker, newest first
  Future<models.WorkerRatesListResponse> workersControllerRates({
    Map<String, Object?> extra = const {
      "openapi.servers": [
        {
          "url": "http://localhost:3000",
          "description": "The local development origin: this document was generated without GATEWAY_PUBLIC_URL(S). Paths already include /v1.",
        },
      ],
      "openapi.security": [
        {"authAccessToken": []},
      ],
      "openapi.securitySchemes": {
        "authAccessToken": {"type": "http", "scheme": "bearer", "bearerFormat": "JWT"},
      },
    },
    CancelToken? cancelToken,
    Options? options,
    required String workerId,
  }) async {
    if (const {'', '.', '..'}.contains(Uri.encodeComponent(workerId))) {
      throw ArgumentError('Invalid path segment.');
    }
    final _options = (options ?? Options()).copyWith(
      method: "GET",
      responseType: ResponseType.json,
      extra: {...?options?.extra, ...extra},
      headers: {...?options?.headers, 'Accept': "application/json"},
      validateStatus: (status) => status != null && (status == 200),
    );
    final response = await _transport.request<dynamic>(
      "/v1/workers/" + Uri.encodeComponent(workerId) + "/rates",
      options: _options,
      cancelToken: cancelToken,
    );
    return models.WorkerRatesListResponse.fromJson(response.data as Map<String, Object?>);
  }

  /// Add a pay period
  ///
  /// Periods may not overlap (409 duplicate_period); the last period in force on a payroll date is the one paid.
  Future<models.WorkerRateAddResponse> workersControllerAddRate({
    Map<String, Object?> extra = const {
      "openapi.servers": [
        {
          "url": "http://localhost:3000",
          "description": "The local development origin: this document was generated without GATEWAY_PUBLIC_URL(S). Paths already include /v1.",
        },
      ],
      "openapi.security": [
        {"authAccessToken": []},
      ],
      "openapi.securitySchemes": {
        "authAccessToken": {"type": "http", "scheme": "bearer", "bearerFormat": "JWT"},
      },
    },
    CancelToken? cancelToken,
    Options? options,
    required String workerId,

    /// Send one on every write. The same key with the same body replays the first answer instead of performing the write twice; the same key with a different body is 409 key_conflict; an identical request still running is 409 request_in_progress. 8–100 characters, unique per user intent. Auth/session routes and the read-only stock-availability POST are exempt.
    String? idempotencyKey,
    required models.WorkerRateAddRequest body,
  }) async {
    if (const {'', '.', '..'}.contains(Uri.encodeComponent(workerId))) {
      throw ArgumentError('Invalid path segment.');
    }
    final _options = (options ?? Options()).copyWith(
      method: "POST",
      responseType: ResponseType.json,
      extra: {...?options?.extra, ...extra},
      contentType: "application/json",
      headers: {
        for (final entry in (options?.headers ?? const <String, Object?>{}).entries)
          if (entry.key.toLowerCase() != 'content-type') entry.key: entry.value,
        'Accept': "application/json",
        if (idempotencyKey != null) "Idempotency-Key": idempotencyKey,
      },
      validateStatus: (status) => status != null && (status == 201),
    );
    final response = await _transport.request<dynamic>(
      "/v1/workers/" + Uri.encodeComponent(workerId) + "/rates",
      options: _options,
      data: convert.jsonEncode(body),
      cancelToken: cancelToken,
    );
    return models.WorkerRateAddResponse.fromJson(response.data as Map<String, Object?>);
  }
}
