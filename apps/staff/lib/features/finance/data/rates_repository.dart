import 'package:bkdash_api_client/bkdash_api_client.dart';
import 'package:dio/dio.dart';

import '../domain/exchange_rate.dart';

/// What the exchange-rate screens need from the network (S8.4).
abstract interface class RatesSource {
  /// `GET /v1/exchange-rates/current` — the rate in effect per currency.
  Future<CurrentRates> current();

  /// `GET /v1/exchange-rates/history` — newest first, keyset-paged.
  Future<RateHistoryPage> history({
    String? currency,
    DateTime? from,
    DateTime? to,
    int limit,
    String? cursor,
  });

  /// `POST /v1/exchange-rates` — needs `rates:write`; one key per intent.
  Future<ExchangeRateSnapshot> set(RateWrite write, {required String idempotencyKey});
}

/// The exchange-rate routes in the app's types.
///
/// The history query is the gateway's strict schema: absent filters are
/// omitted, `limit` defaults to 50 and the cursor is opaque. The create sends
/// one `Idempotency-Key` in the header and in `Options.extra`, and posts only
/// the fields the contract names.
final class RatesRepository implements RatesSource {
  RatesRepository(this._dio);

  final Dio _dio;

  static Options _keyed(String idempotencyKey) => Options(
    headers: <String, Object?>{Idempotency.header: idempotencyKey},
    extra: <String, Object?>{Idempotency.extraKey: idempotencyKey},
  );

  @override
  Future<CurrentRates> current() async {
    final Response<dynamic> response = await _dio.get<dynamic>('/v1/exchange-rates/current');
    final Object? data = response.data;
    if (data is! Map<String, Object?>) {
      throw const FormatException('GET /v1/exchange-rates/current must answer an object');
    }
    return CurrentRates.fromJson(data);
  }

  @override
  Future<RateHistoryPage> history({
    String? currency,
    DateTime? from,
    DateTime? to,
    int limit = 50,
    String? cursor,
  }) async {
    final Response<dynamic> response = await _dio.get<dynamic>(
      '/v1/exchange-rates/history',
      queryParameters: <String, Object?>{
        'currency': ?currency,
        'from': ?from?.toUtc().toIso8601String(),
        'to': ?to?.toUtc().toIso8601String(),
        'limit': limit,
        'cursor': ?cursor,
      },
    );
    final Object? data = response.data;
    if (data is! Map<String, Object?>) {
      throw const FormatException('GET /v1/exchange-rates/history must answer an object');
    }
    return RateHistoryPage.fromJson(data);
  }

  @override
  Future<ExchangeRateSnapshot> set(RateWrite write, {required String idempotencyKey}) async {
    final Response<dynamic> response = await _dio.post<dynamic>(
      '/v1/exchange-rates',
      data: write.toJson(),
      options: _keyed(idempotencyKey),
    );
    final Object? data = response.data;
    if (data is! Map<String, Object?>) {
      throw const FormatException('POST /v1/exchange-rates must answer an object');
    }
    final Object? rate = data['rate'];
    if (rate is! Map<String, Object?>) {
      throw const FormatException('POST /v1/exchange-rates must carry a rate');
    }
    return ExchangeRateSnapshot.fromJson(rate);
  }
}
