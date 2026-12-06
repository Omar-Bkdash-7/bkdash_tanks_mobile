import 'dart:convert' as convert;

import 'package:dio/dio.dart' show Dio, Options, ResponseType, CancelToken;

import 'models/purchase_invoice_create_response.dart' as models show PurchaseInvoiceCreateResponse;
import 'models/purchase_invoices_controller_create_request.dart'
    as models
    show PurchaseInvoicesControllerCreateRequest;
import 'models/purchase_invoices_controller_update_request.dart'
    as models
    show PurchaseInvoicesControllerUpdateRequest;
import 'models/purchase_invoices_list_response.dart' as models show PurchaseInvoicesListResponse;

class PurchaseInvoicesClient {
  PurchaseInvoicesClient(this._transport);

  final Dio _transport;

  /// List purchase invoices
  Future<models.PurchaseInvoicesListResponse> purchaseInvoicesControllerList({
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
      "/v1/purchase-invoices",
      options: _options,
      cancelToken: cancelToken,
    );
    return models.PurchaseInvoicesListResponse.fromJson(response.data as Map<String, Object?>);
  }

  /// Create a DRAFT invoice
  ///
  /// Line snapshots come from inventory.items.resolve; money is computed with libs/money (lineTotal, total, totalBase, unitCostBase).
  Future<models.PurchaseInvoiceCreateResponse> purchaseInvoicesControllerCreate({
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
    required models.PurchaseInvoicesControllerCreateRequest body,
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
      "/v1/purchase-invoices",
      options: _options,
      data: convert.jsonEncode(body),
      cancelToken: cancelToken,
    );
    return models.PurchaseInvoiceCreateResponse.fromJson(response.data as Map<String, Object?>);
  }

  /// One purchase invoice with its lines
  Future<models.PurchaseInvoiceCreateResponse> purchaseInvoicesControllerGet({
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
      "/v1/purchase-invoices/" + Uri.encodeComponent(invoiceId),
      options: _options,
      cancelToken: cancelToken,
    );
    return models.PurchaseInvoiceCreateResponse.fromJson(response.data as Map<String, Object?>);
  }

  /// Edit a DRAFT (versioned)
  Future<models.PurchaseInvoiceCreateResponse> purchaseInvoicesControllerUpdate({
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

    /// Send one on every write. The same key with the same body replays the first answer instead of performing the write twice; the same key with a different body is 409 key_conflict; an identical request still running is 409 request_in_progress. 8–100 characters, unique per user intent. Auth/session routes and the read-only stock-availability POST are exempt.
    String? idempotencyKey,
    required models.PurchaseInvoicesControllerUpdateRequest body,
  }) async {
    if (const {'', '.', '..'}.contains(Uri.encodeComponent(invoiceId))) {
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
      "/v1/purchase-invoices/" + Uri.encodeComponent(invoiceId),
      options: _options,
      data: convert.jsonEncode(body),
      cancelToken: cancelToken,
    );
    return models.PurchaseInvoiceCreateResponse.fromJson(response.data as Map<String, Object?>);
  }

  /// Cancel with a reversing ledger entry
  ///
  /// 409 payments_allocated while an active payment covers it.
  Future<models.PurchaseInvoiceCreateResponse> purchaseInvoicesControllerCancel({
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

    /// Send one on every write. The same key with the same body replays the first answer instead of performing the write twice; the same key with a different body is 409 key_conflict; an identical request still running is 409 request_in_progress. 8–100 characters, unique per user intent. Auth/session routes and the read-only stock-availability POST are exempt.
    String? idempotencyKey,
  }) async {
    if (const {'', '.', '..'}.contains(Uri.encodeComponent(invoiceId))) {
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
      "/v1/purchase-invoices/" + Uri.encodeComponent(invoiceId) + "/cancel",
      options: _options,
      cancelToken: cancelToken,
    );
    return models.PurchaseInvoiceCreateResponse.fromJson(response.data as Map<String, Object?>);
  }

  /// Confirm: CONFIRMED + PENDING + INVOICE ledger entry + event
  ///
  /// One transaction; inventory answers later (M2.8).
  Future<models.PurchaseInvoiceCreateResponse> purchaseInvoicesControllerConfirm({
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

    /// Send one on every write. The same key with the same body replays the first answer instead of performing the write twice; the same key with a different body is 409 key_conflict; an identical request still running is 409 request_in_progress. 8–100 characters, unique per user intent. Auth/session routes and the read-only stock-availability POST are exempt.
    String? idempotencyKey,
  }) async {
    if (const {'', '.', '..'}.contains(Uri.encodeComponent(invoiceId))) {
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
      "/v1/purchase-invoices/" + Uri.encodeComponent(invoiceId) + "/confirm",
      options: _options,
      cancelToken: cancelToken,
    );
    return models.PurchaseInvoiceCreateResponse.fromJson(response.data as Map<String, Object?>);
  }

  /// Republish a FAILED sync (409 when nothing failed)
  Future<models.PurchaseInvoiceCreateResponse> purchaseInvoicesControllerRetry({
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

    /// Send one on every write. The same key with the same body replays the first answer instead of performing the write twice; the same key with a different body is 409 key_conflict; an identical request still running is 409 request_in_progress. 8–100 characters, unique per user intent. Auth/session routes and the read-only stock-availability POST are exempt.
    String? idempotencyKey,
  }) async {
    if (const {'', '.', '..'}.contains(Uri.encodeComponent(invoiceId))) {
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
      "/v1/purchase-invoices/" + Uri.encodeComponent(invoiceId) + "/retry",
      options: _options,
      cancelToken: cancelToken,
    );
    return models.PurchaseInvoiceCreateResponse.fromJson(response.data as Map<String, Object?>);
  }
}
