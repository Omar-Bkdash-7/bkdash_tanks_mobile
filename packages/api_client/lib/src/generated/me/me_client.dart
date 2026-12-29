import 'dart:convert' as convert;

import 'package:dio/dio.dart' show Dio, Options, ResponseType, CancelToken;

import '../customers/models/sales_statement_response.dart' as models show SalesStatementResponse;
import 'models/me_controller_cancel_order_request.dart'
    as models
    show MeControllerCancelOrderRequest;
import 'models/me_controller_catalog_response.dart' as models show MeControllerCatalogResponse;
import 'models/me_controller_create_order_request.dart'
    as models
    show MeControllerCreateOrderRequest;
import 'models/me_controller_delete_me_response.dart' as models show MeControllerDeleteMeResponse;
import 'models/me_controller_me_response.dart' as models show MeControllerMeResponse;
import 'models/me_controller_orders_status.dart' as models show MeControllerOrdersStatus;
import 'models/me_controller_statement_format.dart' as models show MeControllerStatementFormat;
import 'models/order_create_response.dart' as models show OrderCreateResponse;
import 'models/orders_list_response.dart' as models show OrdersListResponse;

class MeClient {
  MeClient(this._transport);

  final Dio _transport;

  /// Who am I: the verified user and the customer linked to them
  ///
  /// The one call to make after login. `user` is the token’s verified claims (no database read); `customer` is the sales record linked to that user, or `null` when none is linked — in which case `/me/catalog`, `/me/orders` and `/me/statement` answer `404 not_found` until the record exists. `provisioning` says whether it exists yet: PENDING right after registration (retry with backoff; the `auth.user.registered.v1` event creates the row) and READY after. READY does not mean usable — read `customer.status`: PENDING_APPROVAL waits for staff, ACTIVE works, BLOCKED refuses ordering. The full per-state table is the `/me/*` state matrix in docs/api/openapi.md. No permission is required beyond being signed in.
  Future<models.MeControllerMeResponse> meControllerMe({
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
      "/v1/me",
      options: _options,
      cancelToken: cancelToken,
    );
    return models.MeControllerMeResponse.fromJson(response.data as Map<String, Object?>);
  }

  /// Delete my account (anonymise it, keep the financial history)
  ///
  /// Refused with `409 balance_not_zero` while the customer owes or is owed in any currency, and with `409 open_orders` while an order is still DRAFT/REQUESTED/CONFIRMED/PARTIALLY_INVOICED. On success the user row is anonymised and SUSPENDED, every session is revoked, the customer master row loses its PII and becomes BLOCKED, and every ledger entry, order, invoice and payment stays as the financial record. `403 account_not_deletable` for STAFF/ADMIN accounts, which are retired through user management. The same token answers 401 on the next request.
  Future<models.MeControllerDeleteMeResponse> meControllerDeleteMe({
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
  }) async {
    final _options = (options ?? Options()).copyWith(
      method: "DELETE",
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
      "/v1/me",
      options: _options,
      cancelToken: cancelToken,
    );
    return models.MeControllerDeleteMeResponse.fromJson(response.data as Map<String, Object?>);
  }

  /// The customer's own catalog: their prices, and what is in stock
  ///
  /// Items of the customer’s price list (or the default one), one row per item with its quantity tiers, joined with inventory’s availability at one unit. Nothing here can name another customer’s list.
  Future<models.MeControllerCatalogResponse> meControllerCatalog({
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

    /// Matches the SKU or the name.
    String? search,

    /// Preferred currency. An item without a price row in it is converted from the other configured currency at the current official rate, so both selections show the same items priced in the selected currency; without a rate it falls back to the base currency (or its first priced currency). Each item carries the currency it is priced in.
    String? currency,
  }) async {
    final _options = (options ?? Options()).copyWith(
      method: "GET",
      responseType: ResponseType.json,
      extra: {...?options?.extra, ...extra},
      headers: {...?options?.headers, 'Accept': "application/json"},
      validateStatus: (status) => status != null && (status == 200),
    );
    final response = await _transport.request<dynamic>(
      "/v1/me/catalog",
      options: _options,
      queryParameters: <String, Object?>{
        if (offset != null) "offset": offset,
        if (limit != null) "limit": limit,
        if (search != null) "search": search,
        if (currency != null) "currency": currency,
      },
      cancelToken: cancelToken,
    );
    return models.MeControllerCatalogResponse.fromJson(response.data as Map<String, Object?>);
  }

  /// This customer's orders, newest first, paginated
  ///
  /// Always scoped to the session’s customer, never to a query parameter. The page is `{ orders, total, limit, offset }`: `total` counts every matching order BEFORE pagination, so `offset + orders.length < total` means another page exists. The customer’s own action per status is `cancel` while DRAFT, REQUESTED or CONFIRMED (the full matrix is `orderStates` in `GET /v1/config`); every other status is terminal.
  Future<models.OrdersListResponse> meControllerOrders({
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

    /// Matches the order number or the customer note.
    String? search,

    /// Only orders in this status.
    models.MeControllerOrdersStatus? status,
  }) async {
    final _options = (options ?? Options()).copyWith(
      method: "GET",
      responseType: ResponseType.json,
      extra: {...?options?.extra, ...extra},
      headers: {...?options?.headers, 'Accept': "application/json"},
      validateStatus: (status) => status != null && (status == 200),
    );
    final response = await _transport.request<dynamic>(
      "/v1/me/orders",
      options: _options,
      queryParameters: <String, Object?>{
        if (offset != null) "offset": offset,
        if (limit != null) "limit": limit,
        if (search != null) "search": search,
        if (status != null) "status": status.toJson(),
      },
      cancelToken: cancelToken,
    );
    return models.OrdersListResponse.fromJson(response.data as Map<String, Object?>);
  }

  /// Place an order: it starts REQUESTED and staff are alerted
  ///
  /// The source is the gateway’s (CUSTOMER_APP) and the customer is the session’s. A manual unitPrice is refused: the catalog prices the line.
  Future<models.OrderCreateResponse> meControllerCreateOrder({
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

    /// Strongly recommended, and the app should always send one: the same key replays the first order instead of placing a second one when a submit is retried (offline retry, double tap). Optional so a client that omits it keeps working; Same key + same body replays the first answer; a different body with the same key is 409 key_conflict.
    String? idempotencyKey,
    required models.MeControllerCreateOrderRequest body,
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
      "/v1/me/orders",
      options: _options,
      data: convert.jsonEncode(body),
      cancelToken: cancelToken,
    );
    return models.OrderCreateResponse.fromJson(response.data as Map<String, Object?>);
  }

  /// One of this customer's orders
  ///
  /// Another customer’s order id is 404: the scope is `not_found`.
  Future<models.OrderCreateResponse> meControllerOrder({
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
      "/v1/me/orders/" + Uri.encodeComponent(orderId),
      options: _options,
      cancelToken: cancelToken,
    );
    return models.OrderCreateResponse.fromJson(response.data as Map<String, Object?>);
  }

  /// Cancel one of this customer’s orders
  ///
  /// Allowed while the order is DRAFT, REQUESTED or CONFIRMED; anything later is `409 not_cancellable` (an invoiced order is unwound by a return, not a cancellation). Another customer’s order id is `404`, never `403`: the scope is `not_found`. Idempotent on the key.
  Future<models.OrderCreateResponse> meControllerCancelOrder({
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

    /// Same key + same body replays the first answer; a different body with the same key is 409 key_conflict.
    required String idempotencyKey,
    required models.MeControllerCancelOrderRequest body,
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
        "Idempotency-Key": idempotencyKey,
      },
      validateStatus: (status) => status != null && (status == 200),
    );
    final response = await _transport.request<dynamic>(
      "/v1/me/orders/" + Uri.encodeComponent(orderId) + "/cancel",
      options: _options,
      data: convert.jsonEncode(body),
      cancelToken: cancelToken,
    );
    return models.OrderCreateResponse.fromJson(response.data as Map<String, Object?>);
  }

  /// This customer's statement in one currency
  ///
  /// openingBalance + the window entries = closingBalance; format=CSV also returns the rendered document.
  Future<models.SalesStatementResponse> meControllerStatement({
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

    /// Opaque keyset cursor from nextCursor.
    String? cursor,

    /// Entries per page (default 200, max 500).
    int? limit,

    /// JSON (default) or CSV.
    models.MeControllerStatementFormat? format,
    String? to,
    String? from,
    required String currency,
  }) async {
    final _options = (options ?? Options()).copyWith(
      method: "GET",
      responseType: ResponseType.json,
      extra: {...?options?.extra, ...extra},
      headers: {...?options?.headers, 'Accept': "application/json"},
      validateStatus: (status) => status != null && (status == 200),
    );
    final response = await _transport.request<dynamic>(
      "/v1/me/statement",
      options: _options,
      queryParameters: <String, Object?>{
        if (cursor != null) "cursor": cursor,
        if (limit != null) "limit": limit,
        if (format != null) "format": format.toJson(),
        if (to != null) "to": to,
        if (from != null) "from": from,
        "currency": currency,
      },
      cancelToken: cancelToken,
    );
    return models.SalesStatementResponse.fromJson(response.data as Map<String, Object?>);
  }
}
