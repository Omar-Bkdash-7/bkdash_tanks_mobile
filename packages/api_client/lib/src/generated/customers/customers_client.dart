import 'dart:convert' as convert;

import 'package:dio/dio.dart' show Dio, Options, ResponseType, CancelToken;

import 'models/customer_approve_request.dart' as models show CustomerApproveRequest;
import 'models/customer_create_response.dart' as models show CustomerCreateResponse;
import 'models/customer_merge_request.dart' as models show CustomerMergeRequest;
import 'models/customer_merge_response.dart' as models show CustomerMergeResponse;
import 'models/customer_update_request.dart' as models show CustomerUpdateRequest;
import 'models/customers_controller_create_request.dart'
    as models
    show CustomersControllerCreateRequest;
import 'models/customers_list_response.dart' as models show CustomersListResponse;
import 'models/sales_exposure_response.dart' as models show SalesExposureResponse;
import 'models/sales_opening_balance_request.dart' as models show SalesOpeningBalanceRequest;
import 'models/sales_opening_balance_response.dart' as models show SalesOpeningBalanceResponse;
import 'models/sales_statement_response.dart' as models show SalesStatementResponse;

class CustomersClient {
  CustomersClient(this._transport);

  final Dio _transport;

  /// List customers
  ///
  /// Merged records are hidden unless includeMerged=true.
  Future<models.CustomersListResponse> customersControllerList({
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
      "/v1/customers",
      options: _options,
      cancelToken: cancelToken,
    );
    return models.CustomersListResponse.fromJson(response.data as Map<String, Object?>);
  }

  /// Create a customer
  ///
  /// Staff master data is usable at once (ACTIVE); self-registration is sales.customers.approve, not this route.
  Future<models.CustomerCreateResponse> customersControllerCreate({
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
    required models.CustomersControllerCreateRequest body,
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
      "/v1/customers",
      options: _options,
      data: convert.jsonEncode(body),
      cancelToken: cancelToken,
    );
    return models.CustomerCreateResponse.fromJson(response.data as Map<String, Object?>);
  }

  /// One customer
  Future<models.CustomerCreateResponse> customersControllerGet({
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
    required String customerId,
  }) async {
    if (const {'', '.', '..'}.contains(Uri.encodeComponent(customerId))) {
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
      "/v1/customers/" + Uri.encodeComponent(customerId),
      options: _options,
      cancelToken: cancelToken,
    );
    return models.CustomerCreateResponse.fromJson(response.data as Map<String, Object?>);
  }

  /// Edit a customer
  ///
  /// Absent = unchanged; null clears (the item-update convention).
  Future<models.CustomerCreateResponse> customersControllerUpdate({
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
    required String customerId,

    /// Send one on every write. The same key with the same body replays the first answer instead of performing the write twice; the same key with a different body is 409 key_conflict; an identical request still running is 409 request_in_progress. 8–100 characters, unique per user intent. Auth/session routes and the read-only stock-availability POST are exempt.
    String? idempotencyKey,
    required models.CustomerUpdateRequest body,
  }) async {
    if (const {'', '.', '..'}.contains(Uri.encodeComponent(customerId))) {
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
      "/v1/customers/" + Uri.encodeComponent(customerId),
      options: _options,
      data: convert.jsonEncode(body),
      cancelToken: cancelToken,
    );
    return models.CustomerCreateResponse.fromJson(response.data as Map<String, Object?>);
  }

  /// Approve a self-registered customer
  ///
  /// The type and the price list are the staff decision (rule 6).
  Future<models.CustomerCreateResponse> customersControllerApprove({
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
    required String customerId,

    /// Send one on every write. The same key with the same body replays the first answer instead of performing the write twice; the same key with a different body is 409 key_conflict; an identical request still running is 409 request_in_progress. 8–100 characters, unique per user intent. Auth/session routes and the read-only stock-availability POST are exempt.
    String? idempotencyKey,
    required models.CustomerApproveRequest body,
  }) async {
    if (const {'', '.', '..'}.contains(Uri.encodeComponent(customerId))) {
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
      "/v1/customers/" + Uri.encodeComponent(customerId) + "/approve",
      options: _options,
      data: convert.jsonEncode(body),
      cancelToken: cancelToken,
    );
    return models.CustomerCreateResponse.fromJson(response.data as Map<String, Object?>);
  }

  /// A customer’s credit exposure, in base currency
  ///
  /// The customer’s balances per currency, converted to base with the deployment’s official rate for the secondary currency; `fxRate` in the answer is the rate that was used and is `null` when no secondary balance exists. `exposureBase` is the balances in base, `creditLimitBase - exposureBase` is the headroom (`null` = no limit, `0` = cash only), and `overLimit` is the same verdict the order guard applies. **As of now**: the ledger is read at the moment of the call, so the figure moves with every invoice and payment.
  Future<models.SalesExposureResponse> customersControllerExposure({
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
    required String customerId,
  }) async {
    if (const {'', '.', '..'}.contains(Uri.encodeComponent(customerId))) {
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
      "/v1/customers/" + Uri.encodeComponent(customerId) + "/exposure",
      options: _options,
      cancelToken: cancelToken,
    );
    return models.SalesExposureResponse.fromJson(response.data as Map<String, Object?>);
  }

  /// Merge this customer into another
  ///
  /// The account moves to the target and this record stays a MERGED tombstone.
  Future<models.CustomerMergeResponse> customersControllerMerge({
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
    required String customerId,

    /// Send one on every write. The same key with the same body replays the first answer instead of performing the write twice; the same key with a different body is 409 key_conflict; an identical request still running is 409 request_in_progress. 8–100 characters, unique per user intent. Auth/session routes and the read-only stock-availability POST are exempt.
    String? idempotencyKey,
    required models.CustomerMergeRequest body,
  }) async {
    if (const {'', '.', '..'}.contains(Uri.encodeComponent(customerId))) {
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
      "/v1/customers/" + Uri.encodeComponent(customerId) + "/merge",
      options: _options,
      data: convert.jsonEncode(body),
      cancelToken: cancelToken,
    );
    return models.CustomerMergeResponse.fromJson(response.data as Map<String, Object?>);
  }

  /// Enter the go-live opening balance of one currency
  ///
  /// One OPENING_BALANCE entry per (customer, currency) on the go-live business date — never a fake invoice (02-conventions.md). The amount is signed: positive is what the customer owes us. 409 already_opened when it was entered before, 409 entries_exist when the ledger already moved and the caller did not say allowNonEmpty.
  Future<models.SalesOpeningBalanceResponse> customersControllerOpeningBalance({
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
    required String customerId,

    /// Send one on every write. The same key with the same body replays the first answer instead of performing the write twice; the same key with a different body is 409 key_conflict; an identical request still running is 409 request_in_progress. 8–100 characters, unique per user intent. Auth/session routes and the read-only stock-availability POST are exempt.
    String? idempotencyKey,
    required models.SalesOpeningBalanceRequest body,
  }) async {
    if (const {'', '.', '..'}.contains(Uri.encodeComponent(customerId))) {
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
      "/v1/customers/" + Uri.encodeComponent(customerId) + "/opening-balance",
      options: _options,
      data: convert.jsonEncode(body),
      cancelToken: cancelToken,
    );
    return models.SalesOpeningBalanceResponse.fromJson(response.data as Map<String, Object?>);
  }

  /// The customer statement of one currency
  ///
  /// openingBalance + the window entries = closingBalance, because the balance is the sum of the ledger. format=CSV also returns the rendered document in `csv`.
  Future<models.SalesStatementResponse> customersControllerStatement({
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
    required String customerId,
  }) async {
    if (const {'', '.', '..'}.contains(Uri.encodeComponent(customerId))) {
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
      "/v1/customers/" + Uri.encodeComponent(customerId) + "/statement",
      options: _options,
      cancelToken: cancelToken,
    );
    return models.SalesStatementResponse.fromJson(response.data as Map<String, Object?>);
  }
}
