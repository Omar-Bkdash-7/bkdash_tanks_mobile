import 'package:dio/dio.dart';

import '../domain/official_rates.dart';

/// `GET /v1/exchange-rates/current`, which needs `finance:read`.
///
/// A sales account may not hold it. The invoice form treats that as "no
/// prefill" and asks for the rate, never as an error: the rate is a convenience,
/// not a gate.
abstract interface class ExchangeRatesSource {
  Future<OfficialRates> current();
}

final class ExchangeRatesRepository implements ExchangeRatesSource {
  ExchangeRatesRepository(this._dio);

  final Dio _dio;

  @override
  Future<OfficialRates> current() async {
    final Response<dynamic> response = await _dio.get<dynamic>('/v1/exchange-rates/current');
    final Object? data = response.data;
    if (data is! Map<String, Object?>) {
      throw const FormatException('GET /v1/exchange-rates/current must answer an object');
    }
    return OfficialRates.fromJson(data);
  }
}
