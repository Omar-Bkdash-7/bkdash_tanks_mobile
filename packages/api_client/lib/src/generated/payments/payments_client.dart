import 'dart:convert' as convert;

import 'package:dio/dio.dart' show Dio, Options, ResponseType, CancelToken;

import '../production/models/fuel_void_request.dart' as models show FuelVoidRequest;
import 'models/cash_sale_create_request.dart' as models show CashSaleCreateRequest;
import 'models/cash_sale_create_response.dart' as models show CashSaleCreateResponse;
import 'models/sales_payment_create_response.dart' as models show SalesPaymentCreateResponse;
import 'models/sales_payments_controller_create_request.dart'
    as models
    show SalesPaymentsControllerCreateRequest;
import 'models/sales_payments_list_response.dart' as models show SalesPaymentsListResponse;

class PaymentsClient {
  PaymentsClient(this._transport);

  final Dio _transport;

  /// List receipts
  Future<models.SalesPaymentsListResponse> salesPaymentsControllerList({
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
      "/v1/payments",
      options: _options,
      cancelToken: cancelToken,
    );
    return models.SalesPaymentsListResponse.fromJson(response.data as Map<String, Object?>);
  }

  /// Record a receipt and allocate it
  ///
  /// Without allocations the oldest due invoices are paid first; a surplus stays a customer credit.
  Future<models.SalesPaymentCreateResponse> salesPaymentsControllerCreate({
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

    /// Same key + same body returns the first answer (409 key_conflict on a different body).
    String? idempotencyKey,
    required models.SalesPaymentsControllerCreateRequest body,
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
      "/v1/payments",
      options: _options,
      data: convert.jsonEncode(body),
      cancelToken: cancelToken,
    );
    return models.SalesPaymentCreateResponse.fromJson(response.data as Map<String, Object?>);
  }

  /// One receipt with its allocations
  Future<models.SalesPaymentCreateResponse> salesPaymentsControllerGet({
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
    required String paymentId,
  }) async {
    if (const {'', '.', '..'}.contains(Uri.encodeComponent(paymentId))) {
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
      "/v1/payments/" + Uri.encodeComponent(paymentId),
      options: _options,
      cancelToken: cancelToken,
    );
    return models.SalesPaymentCreateResponse.fromJson(response.data as Map<String, Object?>);
  }

  /// Void with a reversing entry and free the invoices
  Future<models.SalesPaymentCreateResponse> salesPaymentsControllerVoid({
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
    required String paymentId,

    /// Same key + same body returns the first answer (409 key_conflict on a different body).
    String? idempotencyKey,
    required models.FuelVoidRequest body,
  }) async {
    if (const {'', '.', '..'}.contains(Uri.encodeComponent(paymentId))) {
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
      "/v1/payments/" + Uri.encodeComponent(paymentId) + "/void",
      options: _options,
      data: convert.jsonEncode(body),
      cancelToken: cancelToken,
    );
    return models.SalesPaymentCreateResponse.fromJson(response.data as Map<String, Object?>);
  }

  /// The counter sale: invoice + full settlement, one key
  ///
  /// The invoice is CONFIRMING when the payment settles it; a rejection by inventory releases the allocation back to customer credit.
  Future<models.CashSaleCreateResponse> salesPaymentsControllerCashSale({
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

    /// Same key + same body returns the first answer (409 key_conflict on a different body).
    required String idempotencyKey,
    required models.CashSaleCreateRequest body,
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
        "Idempotency-Key": idempotencyKey,
      },
      validateStatus: (status) => status != null && (status == 201),
    );
    final response = await _transport.request<dynamic>(
      "/v1/payments/cash-sale",
      options: _options,
      data: convert.jsonEncode(body),
      cancelToken: cancelToken,
    );
    return models.CashSaleCreateResponse.fromJson(response.data as Map<String, Object?>);
  }
}
