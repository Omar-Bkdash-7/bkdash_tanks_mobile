import 'exchange_rates_controller_current_response_rates_item.dart';

class ExchangeRatesControllerCurrentResponse {
  const ExchangeRatesControllerCurrentResponse({required this.baseCurrency, required this.rates});

  factory ExchangeRatesControllerCurrentResponse.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return ExchangeRatesControllerCurrentResponse(
      baseCurrency: json["baseCurrency"] as String,
      rates: (json["rates"] as List<Object?>)
          .map(
            (item) => ExchangeRatesControllerCurrentResponseRatesItem.fromJson(
              item as Map<String, Object?>,
            ),
          )
          .toList(),
    );
  }

  final String baseCurrency;

  final List<ExchangeRatesControllerCurrentResponseRatesItem> rates;

  static const _knownKeys = <String>{"baseCurrency", "rates"};

  Map<String, Object?> toJson() => {
    "baseCurrency": this.baseCurrency,
    "rates": this.rates.map((item) => item.toJson()).toList(),
  };
}
