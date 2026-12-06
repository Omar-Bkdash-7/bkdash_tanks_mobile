import 'package:dio/dio.dart' show Dio, Options, ResponseType, CancelToken;

import 'models/units_list_response.dart' as models show UnitsListResponse;

class UnitsClient {
  UnitsClient(this._transport);

  final Dio _transport;

  /// List the measurement units
  Future<models.UnitsListResponse> unitsControllerList({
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
      "/v1/units",
      options: _options,
      cancelToken: cancelToken,
    );
    return models.UnitsListResponse.fromJson(response.data as Map<String, Object?>);
  }
}
