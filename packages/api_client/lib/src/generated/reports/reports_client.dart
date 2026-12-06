import 'package:dio/dio.dart' show Dio, Options, ResponseType, CancelToken;

import 'models/sales_reports_controller_receivables_aging_response.dart'
    as models
    show SalesReportsControllerReceivablesAgingResponse;

class ReportsClient {
  ReportsClient(this._transport);

  final Dio _transport;

  /// Open receivables by aging bucket, as of a business date
  ///
  /// Every invoice that still owes something, with its days overdue and the bucket it falls in, plus the totals per currency and per bucket. `asOf` defaults to today and is echoed in the answer: the same call tomorrow can bucket the same invoice differently, so the report always says which day it is about. `currency` narrows the report to one currency; `customerId` to one customer. Rows are never paginated away: aging is a total, and a page would make the totals lie.
  Future<models.SalesReportsControllerReceivablesAgingResponse>
  salesReportsControllerReceivablesAging({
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

    /// Only this customer.
    String? customerId,

    /// Only this currency.
    String? currency,

    /// Business date (YYYY-MM-DD); defaults to today.
    String? asOf,
  }) async {
    final _options = (options ?? Options()).copyWith(
      method: "GET",
      responseType: ResponseType.json,
      extra: {...?options?.extra, ...extra},
      headers: {...?options?.headers, 'Accept': "application/json"},
      validateStatus: (status) => status != null && (status == 200),
    );
    final response = await _transport.request<dynamic>(
      "/v1/reports/receivables-aging",
      options: _options,
      queryParameters: <String, Object?>{
        if (customerId != null) "customerId": customerId,
        if (currency != null) "currency": currency,
        if (asOf != null) "asOf": asOf,
      },
      cancelToken: cancelToken,
    );
    return models.SalesReportsControllerReceivablesAgingResponse.fromJson(
      response.data as Map<String, Object?>,
    );
  }
}
