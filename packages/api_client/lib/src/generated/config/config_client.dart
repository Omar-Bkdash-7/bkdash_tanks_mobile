import 'package:dio/dio.dart' show Dio, Options, ResponseType, CancelToken;

import 'models/config_controller_get_response.dart' as models show ConfigControllerGetResponse;

class ConfigClient {
  ConfigClient(this._transport);

  final Dio _transport;

  /// The deployment bootstrap configuration
  ///
  /// Public: the currency pair, the factory time zone and the money, pagination and order-state limits of this `/v1` deployment. Read it once at startup and send `If-None-Match` with the `ETag` you kept; a matching tag answers 304 with no body. It changes only with a deployment.
  Future<models.ConfigControllerGetResponse> configControllerGet({
    Map<String, Object?> extra = const {
      "openapi.servers": [
        {
          "url": "http://localhost:3000",
          "description": "The local development origin: this document was generated without GATEWAY_PUBLIC_URL(S). Paths already include /v1.",
        },
      ],
    },
    CancelToken? cancelToken,
    Options? options,

    /// The `ETag` of the answer already cached; a match answers 304.
    String? ifNoneMatch,
  }) async {
    final _options = (options ?? Options()).copyWith(
      method: "GET",
      responseType: ResponseType.json,
      extra: {...?options?.extra, ...extra},
      headers: {
        ...?options?.headers,
        'Accept': "application/json",
        if (ifNoneMatch != null) "If-None-Match": ifNoneMatch,
      },
      validateStatus: (status) => status != null && (status == 200),
    );
    final response = await _transport.request<dynamic>(
      "/v1/config",
      options: _options,
      cancelToken: cancelToken,
    );
    return models.ConfigControllerGetResponse.fromJson(response.data as Map<String, Object?>);
  }
}
