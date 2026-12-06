import 'exchange_rates_controller_history_response_rates_item.dart';

class ExchangeRatesControllerHistoryResponse {
  const ExchangeRatesControllerHistoryResponse({
    required this.baseCurrency,
    required this.rates,
    required this.nextCursor,
  });

  factory ExchangeRatesControllerHistoryResponse.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    if (!json.containsKey("nextCursor")) {
      throw ArgumentError("Missing required property: nextCursor");
    }
    return ExchangeRatesControllerHistoryResponse(
      baseCurrency: json["baseCurrency"] as String,
      rates: (json["rates"] as List<Object?>)
          .map(
            (item) => ExchangeRatesControllerHistoryResponseRatesItem.fromJson(
              item as Map<String, Object?>,
            ),
          )
          .toList(),
      nextCursor: json["nextCursor"] as String?,
    );
  }

  final String baseCurrency;

  final List<ExchangeRatesControllerHistoryResponseRatesItem> rates;

  final String? nextCursor;

  static const _knownKeys = <String>{"baseCurrency", "rates", "nextCursor"};

  Map<String, Object?> toJson() => {
    "baseCurrency": this.baseCurrency,
    "rates": this.rates.map((item) => item.toJson()).toList(),
    "nextCursor": this.nextCursor,
  };
}
