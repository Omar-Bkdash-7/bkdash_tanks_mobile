import 'dart:convert' as convert;

import 'package:dio/dio.dart' show Dio, Options, ResponseType, CancelToken;

import '../me/models/order_create_response.dart' as models show OrderCreateResponse;
import '../me/models/orders_list_response.dart' as models show OrdersListResponse;
import 'models/order_cancel_request.dart' as models show OrderCancelRequest;
import 'models/order_reject_request.dart' as models show OrderRejectRequest;
import 'models/orders_controller_create_request.dart' as models show OrdersControllerCreateRequest;

class OrdersClient {
  OrdersClient(this._transport);

  final Dio _transport;

  /// List orders
  Future<models.OrdersListResponse> ordersControllerList({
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
      "/v1/orders",
      options: _options,
      cancelToken: cancelToken,
    );
    return models.OrdersListResponse.fromJson(response.data as Map<String, Object?>);
  }

  /// Create a staff order (DRAFT, priced from the customer list)
  ///
  /// A manual unitPrice on a line is sales:override-price; without it the customer’s list (or the default one) prices the line.
  Future<models.OrderCreateResponse> ordersControllerCreate({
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

    /// Send one on every write: the same key replays the first answer instead of performing the transition twice (409 key_conflict for a different body).
    String? idempotencyKey,
    required models.OrdersControllerCreateRequest body,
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
      "/v1/orders",
      options: _options,
      data: convert.jsonEncode(body),
      cancelToken: cancelToken,
    );
    return models.OrderCreateResponse.fromJson(response.data as Map<String, Object?>);
  }

  /// One order with its lines
  Future<models.OrderCreateResponse> ordersControllerGet({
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
    required String orderId,
  }) async {
    if (const {'', '.', '..'}.contains(Uri.encodeComponent(orderId))) {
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
      "/v1/orders/" + Uri.encodeComponent(orderId),
      options: _options,
      cancelToken: cancelToken,
    );
    return models.OrderCreateResponse.fromJson(response.data as Map<String, Object?>);
  }

  /// Cancel and release the hold
  Future<models.OrderCreateResponse> ordersControllerCancel({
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
    required String orderId,

    /// Send one on every write: the same key replays the first answer instead of performing the transition twice (409 key_conflict for a different body).
    String? idempotencyKey,
    required models.OrderCancelRequest body,
  }) async {
    if (const {'', '.', '..'}.contains(Uri.encodeComponent(orderId))) {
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
      "/v1/orders/" + Uri.encodeComponent(orderId) + "/cancel",
      options: _options,
      data: convert.jsonEncode(body),
      cancelToken: cancelToken,
    );
    return models.OrderCreateResponse.fromJson(response.data as Map<String, Object?>);
  }

  /// Confirm: CONFIRMED + PENDING reservation + sales.order.confirmed
  ///
  /// Inventory answers later (M4.5); the order does not wait.
  Future<models.OrderCreateResponse> ordersControllerConfirm({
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
    required String orderId,

    /// Send one on every write: the same key replays the first answer instead of performing the transition twice (409 key_conflict for a different body).
    String? idempotencyKey,
  }) async {
    if (const {'', '.', '..'}.contains(Uri.encodeComponent(orderId))) {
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
      "/v1/orders/" + Uri.encodeComponent(orderId) + "/confirm",
      options: _options,
      cancelToken: cancelToken,
    );
    return models.OrderCreateResponse.fromJson(response.data as Map<String, Object?>);
  }

  /// Reject a REQUESTED order with a reason
  Future<models.OrderCreateResponse> ordersControllerReject({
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
    required String orderId,

    /// Send one on every write: the same key replays the first answer instead of performing the transition twice (409 key_conflict for a different body).
    String? idempotencyKey,
    required models.OrderRejectRequest body,
  }) async {
    if (const {'', '.', '..'}.contains(Uri.encodeComponent(orderId))) {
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
      "/v1/orders/" + Uri.encodeComponent(orderId) + "/reject",
      options: _options,
      data: convert.jsonEncode(body),
      cancelToken: cancelToken,
    );
    return models.OrderCreateResponse.fromJson(response.data as Map<String, Object?>);
  }
}
