import 'dart:convert' as convert;

import 'package:dio/dio.dart' show Dio, Options, ResponseType, CancelToken;

import 'models/returns_controller_create_request.dart'
    as models
    show ReturnsControllerCreateRequest;
import 'models/returns_controller_list_inventory_status.dart'
    as models
    show ReturnsControllerListInventoryStatus;
import 'models/returns_controller_list_status.dart' as models show ReturnsControllerListStatus;
import 'models/sales_return_create_response.dart' as models show SalesReturnCreateResponse;
import 'models/sales_returns_list_response.dart' as models show SalesReturnsListResponse;

class ReturnsClient {
  ReturnsClient(this._transport);

  final Dio _transport;

  /// List returns, newest first
  ///
  /// The retry screen asks for `inventoryStatus=FAILED`: those are the returns whose restock inventory refused, and `POST /:id/retry` is theirs. A PENDING row is one nobody answered yet — the monitor's job, not a person's.
  Future<models.SalesReturnsListResponse> returnsControllerList({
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
    int? offset,
    int? limit,

    /// returnDate on or before this business date (inclusive).
    String? to,

    /// returnDate on or after this business date (inclusive).
    String? from,

    /// NOT_REQUIRED: every line was SCRAP, so nothing was asked of inventory. FAILED: the restock was refused and can be retried.
    models.ReturnsControllerListInventoryStatus? inventoryStatus,

    /// A return is written CONFIRMED; the other two are in the contract.
    models.ReturnsControllerListStatus? status,
    String? invoiceId,
    String? customerId,
  }) async {
    final _options = (options ?? Options()).copyWith(
      method: "GET",
      responseType: ResponseType.json,
      extra: {...?options?.extra, ...extra},
      headers: {...?options?.headers, 'Accept': "application/json"},
      validateStatus: (status) => status != null && (status == 200),
    );
    final response = await _transport.request<dynamic>(
      "/v1/returns",
      options: _options,
      queryParameters: <String, Object?>{
        if (offset != null) "offset": offset,
        if (limit != null) "limit": limit,
        if (to != null) "to": to,
        if (from != null) "from": from,
        if (inventoryStatus != null) "inventoryStatus": inventoryStatus.toJson(),
        if (status != null) "status": status.toJson(),
        if (invoiceId != null) "invoiceId": invoiceId,
        if (customerId != null) "customerId": customerId,
      },
      cancelToken: cancelToken,
    );
    return models.SalesReturnsListResponse.fromJson(response.data as Map<String, Object?>);
  }

  /// Confirm a return: credit the customer, restock the RESTOCK lines
  ///
  /// Each line names an invoice line, a quantity no larger than what is left, and RESTOCK or SCRAP. A SCRAP line moves no stock.
  Future<models.SalesReturnCreateResponse> returnsControllerCreate({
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
    required models.ReturnsControllerCreateRequest body,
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
      "/v1/returns",
      options: _options,
      data: convert.jsonEncode(body),
      cancelToken: cancelToken,
    );
    return models.SalesReturnCreateResponse.fromJson(response.data as Map<String, Object?>);
  }

  /// One return with its lines and its inventory state
  ///
  /// What the retry screen renders: `status` (the document), `inventoryStatus` (whether the goods went back), the lines that were returned and `version` for the next write.
  Future<models.SalesReturnCreateResponse> returnsControllerGet({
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
    required String returnId,
  }) async {
    if (const {'', '.', '..'}.contains(Uri.encodeComponent(returnId))) {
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
      "/v1/returns/" + Uri.encodeComponent(returnId),
      options: _options,
      cancelToken: cancelToken,
    );
    return models.SalesReturnCreateResponse.fromJson(response.data as Map<String, Object?>);
  }

  /// Republish the restock of a return inventory refused
  ///
  /// Only a CONFIRMED return whose inventoryStatus is FAILED is retried. The credit is never touched: the movement key keeps the replay from restocking twice.
  Future<models.SalesReturnCreateResponse> returnsControllerRetry({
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
    required String returnId,

    /// Send one on every write. The same key with the same body replays the first answer instead of performing the write twice; the same key with a different body is 409 key_conflict; an identical request still running is 409 request_in_progress. 8–100 characters, unique per user intent. Auth/session routes and the read-only stock-availability POST are exempt.
    String? idempotencyKey,
  }) async {
    if (const {'', '.', '..'}.contains(Uri.encodeComponent(returnId))) {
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
      "/v1/returns/" + Uri.encodeComponent(returnId) + "/retry",
      options: _options,
      cancelToken: cancelToken,
    );
    return models.SalesReturnCreateResponse.fromJson(response.data as Map<String, Object?>);
  }
}
