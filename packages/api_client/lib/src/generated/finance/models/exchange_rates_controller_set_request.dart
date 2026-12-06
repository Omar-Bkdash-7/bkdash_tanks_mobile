class ExchangeRatesControllerSetRequest {
  const ExchangeRatesControllerSetRequest({
    required this.currency,
    required this.rate,
    this.effectiveAt,
  });

  factory ExchangeRatesControllerSetRequest.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return ExchangeRatesControllerSetRequest(
      currency: json["currency"] as String,
      rate: json["rate"] as String,
      effectiveAt: json.containsKey("effectiveAt")
          ? DateTime.parse(json["effectiveAt"] as String).toUtc()
          : null,
    );
  }

  final String currency;

  final String rate;

  final DateTime? effectiveAt;

  static const _knownKeys = <String>{"currency", "rate", "effectiveAt"};

  Map<String, Object?> toJson() => {
    "currency": this.currency,
    "rate": this.rate,
    if (this.effectiveAt != null) "effectiveAt": this.effectiveAt?.toUtc().toIso8601String(),
  };
}
