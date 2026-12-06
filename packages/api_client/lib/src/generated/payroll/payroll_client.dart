import 'dart:convert' as convert;

import 'package:dio/dio.dart' show Dio, Options, ResponseType, CancelToken;

import 'models/payroll_item_pay_request.dart' as models show PayrollItemPayRequest;
import 'models/payroll_item_pay_response.dart' as models show PayrollItemPayResponse;
import 'models/payroll_period_calculate_request.dart' as models show PayrollPeriodCalculateRequest;
import 'models/payroll_period_calculate_response.dart'
    as models
    show PayrollPeriodCalculateResponse;
import 'models/payroll_period_cancel_request.dart' as models show PayrollPeriodCancelRequest;
import 'models/payroll_period_create_request.dart' as models show PayrollPeriodCreateRequest;
import 'models/payroll_period_create_response.dart' as models show PayrollPeriodCreateResponse;
import 'models/payroll_period_get_response.dart' as models show PayrollPeriodGetResponse;
import 'models/payroll_periods_list_response.dart' as models show PayrollPeriodsListResponse;

class PayrollClient {
  PayrollClient(this._transport);

  final Dio _transport;

  /// List payroll periods
  Future<models.PayrollPeriodsListResponse> payrollControllerList({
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
      "/v1/payroll",
      options: _options,
      cancelToken: cancelToken,
    );
    return models.PayrollPeriodsListResponse.fromJson(response.data as Map<String, Object?>);
  }

  /// Open a payroll period
  ///
  /// Starts DRAFT; the document number is PRL-YYYY-NNNNNN.
  Future<models.PayrollPeriodCreateResponse> payrollControllerCreate({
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
    required models.PayrollPeriodCreateRequest body,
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
      "/v1/payroll",
      options: _options,
      data: convert.jsonEncode(body),
      cancelToken: cancelToken,
    );
    return models.PayrollPeriodCreateResponse.fromJson(response.data as Map<String, Object?>);
  }

  /// One period with its items
  Future<models.PayrollPeriodGetResponse> payrollControllerGet({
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
    required String periodId,
  }) async {
    if (const {'', '.', '..'}.contains(Uri.encodeComponent(periodId))) {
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
      "/v1/payroll/" + Uri.encodeComponent(periodId),
      options: _options,
      cancelToken: cancelToken,
    );
    return models.PayrollPeriodGetResponse.fromJson(response.data as Map<String, Object?>);
  }

  /// Approve a calculated period
  ///
  /// CALCULATED → APPROVED; the items are frozen from here.
  Future<models.PayrollPeriodCreateResponse> payrollControllerApprove({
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
    required String periodId,

    /// Send one on every write. The same key with the same body replays the first answer instead of performing the write twice; the same key with a different body is 409 key_conflict; an identical request still running is 409 request_in_progress. 8–100 characters, unique per user intent. Auth/session routes and the read-only stock-availability POST are exempt.
    String? idempotencyKey,
  }) async {
    if (const {'', '.', '..'}.contains(Uri.encodeComponent(periodId))) {
      throw ArgumentError('Invalid path segment.');
    }
    final _options = (options ?? Options()).copyWith(
      method: "POST",
      responseType: ResponseType.json,
      extra: {...?options?.extra, ...extra},
      headers: {
        ...?options?.headers,
        'Accept': "application/json",
        if (idempotencyKey != null) "Idempotency-Key": idempotencyKey,
      },
      validateStatus: (status) => status != null && (status == 200),
    );
    final response = await _transport.request<dynamic>(
      "/v1/payroll/" + Uri.encodeComponent(periodId) + "/approve",
      options: _options,
      cancelToken: cancelToken,
    );
    return models.PayrollPeriodCreateResponse.fromJson(response.data as Map<String, Object?>);
  }

  /// Calculate a DRAFT period
  ///
  /// Writes the snapshot and moves the period to CALCULATED. A period that is not DRAFT is 409 not_draft — the snapshot is final.
  Future<models.PayrollPeriodCalculateResponse> payrollControllerCalculate({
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
    required String periodId,

    /// Send one on every write. The same key with the same body replays the first answer instead of performing the write twice; the same key with a different body is 409 key_conflict; an identical request still running is 409 request_in_progress. 8–100 characters, unique per user intent. Auth/session routes and the read-only stock-availability POST are exempt.
    String? idempotencyKey,
    required models.PayrollPeriodCalculateRequest body,
  }) async {
    if (const {'', '.', '..'}.contains(Uri.encodeComponent(periodId))) {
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
      validateStatus: (status) => status != null && (status == 200),
    );
    final response = await _transport.request<dynamic>(
      "/v1/payroll/" + Uri.encodeComponent(periodId) + "/calculate",
      options: _options,
      data: convert.jsonEncode(body),
      cancelToken: cancelToken,
    );
    return models.PayrollPeriodCalculateResponse.fromJson(response.data as Map<String, Object?>);
  }

  /// Cancel an unpaid period
  ///
  /// Refused once any item was paid (409 already_paid).
  Future<models.PayrollPeriodCreateResponse> payrollControllerCancel({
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
    required String periodId,

    /// Send one on every write. The same key with the same body replays the first answer instead of performing the write twice; the same key with a different body is 409 key_conflict; an identical request still running is 409 request_in_progress. 8–100 characters, unique per user intent. Auth/session routes and the read-only stock-availability POST are exempt.
    String? idempotencyKey,
    required models.PayrollPeriodCancelRequest body,
  }) async {
    if (const {'', '.', '..'}.contains(Uri.encodeComponent(periodId))) {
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
      validateStatus: (status) => status != null && (status == 200),
    );
    final response = await _transport.request<dynamic>(
      "/v1/payroll/" + Uri.encodeComponent(periodId) + "/cancel",
      options: _options,
      data: convert.jsonEncode(body),
      cancelToken: cancelToken,
    );
    return models.PayrollPeriodCreateResponse.fromJson(response.data as Map<String, Object?>);
  }

  /// Pay one item
  ///
  /// One payment, one hr.wage.paid.v1 event; a second payment of the same item is 409 already_paid. The last payment closes the period as PAID.
  Future<models.PayrollItemPayResponse> payrollControllerPayItem({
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
    required String itemId,

    /// Send one on every write. The same key with the same body replays the first answer instead of performing the write twice; the same key with a different body is 409 key_conflict; an identical request still running is 409 request_in_progress. 8–100 characters, unique per user intent. Auth/session routes and the read-only stock-availability POST are exempt.
    String? idempotencyKey,
    required models.PayrollItemPayRequest body,
  }) async {
    if (const {'', '.', '..'}.contains(Uri.encodeComponent(itemId))) {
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
      validateStatus: (status) => status != null && (status == 200),
    );
    final response = await _transport.request<dynamic>(
      "/v1/payroll/items/" + Uri.encodeComponent(itemId) + "/pay",
      options: _options,
      data: convert.jsonEncode(body),
      cancelToken: cancelToken,
    );
    return models.PayrollItemPayResponse.fromJson(response.data as Map<String, Object?>);
  }
}
