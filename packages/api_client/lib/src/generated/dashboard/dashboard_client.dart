import 'package:dio/dio.dart' show Dio, Options, ResponseType, CancelToken;

import 'models/dashboard_controller_get_response.dart'
    as models
    show DashboardControllerGetResponse;

class DashboardClient {
  DashboardClient(this._transport);

  final Dio _transport;

  /// Receivables, payables, stock value, cash and today sales
  ///
  /// Composed in parallel with a per-service timeout; a missing part is marked in place.
  Future<models.DashboardControllerGetResponse> dashboardControllerGet({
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
      "/v1/dashboard",
      options: _options,
      cancelToken: cancelToken,
    );
    return models.DashboardControllerGetResponse.fromJson(response.data as Map<String, Object?>);
  }
}
