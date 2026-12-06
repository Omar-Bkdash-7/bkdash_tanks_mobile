import 'exchange_rates_controller_set_response_rate.dart';

class ExchangeRatesControllerSetResponse {
  const ExchangeRatesControllerSetResponse({required this.rate});

  factory ExchangeRatesControllerSetResponse.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return ExchangeRatesControllerSetResponse(
      rate: ExchangeRatesControllerSetResponseRate.fromJson(json["rate"] as Map<String, Object?>),
    );
  }

  final ExchangeRatesControllerSetResponseRate rate;

  static const _knownKeys = <String>{"rate"};

  Map<String, Object?> toJson() => {"rate": this.rate.toJson()};
}
