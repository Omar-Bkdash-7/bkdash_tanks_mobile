class ExchangeRatesControllerCurrentResponseRatesItem {
  const ExchangeRatesControllerCurrentResponseRatesItem({
    required this.currency,
    required this.rate,
    required this.effectiveAt,
  });

  factory ExchangeRatesControllerCurrentResponseRatesItem.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return ExchangeRatesControllerCurrentResponseRatesItem(
      currency: json["currency"] as String,
      rate: json["rate"] as String,
      effectiveAt: DateTime.parse(json["effectiveAt"] as String).toUtc(),
    );
  }

  final String currency;

  final String rate;

  final DateTime effectiveAt;

  static const _knownKeys = <String>{"currency", "rate", "effectiveAt"};

  Map<String, Object?> toJson() => {
    "currency": this.currency,
    "rate": this.rate,
    "effectiveAt": this.effectiveAt.toUtc().toIso8601String(),
  };
}
