import 'dart:convert' as convert;

import 'package:dio/dio.dart' show Dio, Options, ResponseType, CancelToken;

import 'models/invoice_create_response.dart' as models show InvoiceCreateResponse;
import 'models/invoices_controller_cancel_request.dart'
    as models
    show InvoicesControllerCancelRequest;
import 'models/invoices_controller_confirm_request.dart'
    as models
    show InvoicesControllerConfirmRequest;
import 'models/invoices_controller_create_request.dart'
    as models
    show InvoicesControllerCreateRequest;
import 'models/invoices_list_response.dart' as models show InvoicesListResponse;

class InvoicesClient {
  InvoicesClient(this._transport);

  final Dio _transport;

  /// List invoices
  ///
  /// Cost fields are null without costs:read.
  Future<models.InvoicesListResponse> invoicesControllerList({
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
      "/v1/invoices",
      options: _options,
      cancelToken: cancelToken,
    );
    return models.InvoicesListResponse.fromJson(response.data as Map<String, Object?>);
  }

  /// Create a DRAFT invoice, direct or from an order
  ///
  /// Direct = customerId + lines (priced like an order line); from an order = orderId, whose remaining lines are copied.
  Future<models.InvoiceCreateResponse> invoicesControllerCreate({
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
    required models.InvoicesControllerCreateRequest body,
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
      "/v1/invoices",
      options: _options,
      data: convert.jsonEncode(body),
      cancelToken: cancelToken,
    );
    return models.InvoiceCreateResponse.fromJson(response.data as Map<String, Object?>);
  }

  /// One invoice with its lines
  ///
  /// cogsBase and unitCostBase are null without costs:read.
  Future<models.InvoiceCreateResponse> invoicesControllerGet({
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
    required String invoiceId,
  }) async {
    if (const {'', '.', '..'}.contains(Uri.encodeComponent(invoiceId))) {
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
      "/v1/invoices/" + Uri.encodeComponent(invoiceId),
      options: _options,
      cancelToken: cancelToken,
    );
    return models.InvoiceCreateResponse.fromJson(response.data as Map<String, Object?>);
  }

  /// Cancel with an INVOICE_CANCEL reversal and a restock event
  ///
  /// 409 payments_allocated / returns_exist while another document claims it.
  Future<models.InvoiceCreateResponse> invoicesControllerCancel({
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
    required String invoiceId,

    /// Same key + same body returns the first answer (409 key_conflict on a different body).
    required String idempotencyKey,
    required models.InvoicesControllerCancelRequest body,
  }) async {
    if (const {'', '.', '..'}.contains(Uri.encodeComponent(invoiceId))) {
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
        "Idempotency-Key": idempotencyKey,
      },
      validateStatus: (status) => status != null && (status == 200),
    );
    final response = await _transport.request<dynamic>(
      "/v1/invoices/" + Uri.encodeComponent(invoiceId) + "/cancel",
      options: _options,
      data: convert.jsonEncode(body),
      cancelToken: cancelToken,
    );
    return models.InvoiceCreateResponse.fromJson(response.data as Map<String, Object?>);
  }

  /// Confirm: CONFIRMING, the ledger debt and the inventory submission
  ///
  /// 409 credit_limit_exceeded carries the exposure; inventory answers later and the saga finalises. Needs sales:override-credit to override.
  Future<models.InvoiceCreateResponse> invoicesControllerConfirm({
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
    required String invoiceId,

    /// Same key + same body returns the first answer (409 key_conflict on a different body).
    required String idempotencyKey,
    required models.InvoicesControllerConfirmRequest body,
  }) async {
    if (const {'', '.', '..'}.contains(Uri.encodeComponent(invoiceId))) {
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
        "Idempotency-Key": idempotencyKey,
      },
      validateStatus: (status) => status != null && (status == 200),
    );
    final response = await _transport.request<dynamic>(
      "/v1/invoices/" + Uri.encodeComponent(invoiceId) + "/confirm",
      options: _options,
      data: convert.jsonEncode(body),
      cancelToken: cancelToken,
    );
    return models.InvoiceCreateResponse.fromJson(response.data as Map<String, Object?>);
  }
}
