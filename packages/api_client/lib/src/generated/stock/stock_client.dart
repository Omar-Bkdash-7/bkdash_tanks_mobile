import 'dart:convert' as convert;

import 'package:dio/dio.dart' show Dio, Options, ResponseType, CancelToken;

import 'models/availability_check_response.dart' as models show AvailabilityCheckResponse;
import 'models/ledger_list_response.dart' as models show LedgerListResponse;
import 'models/stock_controller_availability_request.dart'
    as models
    show StockControllerAvailabilityRequest;
import 'models/stock_controller_balances_response.dart'
    as models
    show StockControllerBalancesResponse;

class StockClient {
  StockClient(this._transport);

  final Dio _transport;

  /// Advisory availability check
  ///
  /// Never a reservation: the final decision belongs to inventory at confirmation time (12-events.md).
  Future<models.AvailabilityCheckResponse> stockControllerAvailability({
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
    required models.StockControllerAvailabilityRequest body,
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
      },
      validateStatus: (status) => status != null && (status == 201),
    );
    final response = await _transport.request<dynamic>(
      "/v1/stock/availability",
      options: _options,
      data: convert.jsonEncode(body),
      cancelToken: cancelToken,
    );
    return models.AvailabilityCheckResponse.fromJson(response.data as Map<String, Object?>);
  }

  /// Balances with available = onHand - reserved
  ///
  /// Cost fields appear only for a caller holding costs:read.
  Future<models.StockControllerBalancesResponse> stockControllerBalances({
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
      "/v1/stock/balances",
      options: _options,
      cancelToken: cancelToken,
    );
    return models.StockControllerBalancesResponse.fromJson(response.data as Map<String, Object?>);
  }

  /// The append-only stock history
  Future<models.LedgerListResponse> stockControllerLedger({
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
      "/v1/stock/ledger",
      options: _options,
      cancelToken: cancelToken,
    );
    return models.LedgerListResponse.fromJson(response.data as Map<String, Object?>);
  }
}
