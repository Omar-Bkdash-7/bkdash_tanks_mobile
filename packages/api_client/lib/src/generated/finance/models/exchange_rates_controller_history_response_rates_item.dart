class ExchangeRatesControllerHistoryResponseRatesItem {
  const ExchangeRatesControllerHistoryResponseRatesItem({
    required this.currency,
    required this.rate,
    required this.effectiveAt,
    required this.id,
  });

  factory ExchangeRatesControllerHistoryResponseRatesItem.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return ExchangeRatesControllerHistoryResponseRatesItem(
      currency: json["currency"] as String,
      rate: json["rate"] as String,
      effectiveAt: DateTime.parse(json["effectiveAt"] as String).toUtc(),
      id: json["id"] as String,
    );
  }

  final String currency;

  final String rate;

  final DateTime effectiveAt;

  final String id;

  static const _knownKeys = <String>{"currency", "rate", "effectiveAt", "id"};

  Map<String, Object?> toJson() => {
    "currency": this.currency,
    "rate": this.rate,
    "effectiveAt": this.effectiveAt.toUtc().toIso8601String(),
    "id": this.id,
  };
}
