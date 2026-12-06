class WorkerRateAddRequest {
  const WorkerRateAddRequest({
    required this.rate,
    required this.currency,
    required this.effectiveFrom,
    this.effectiveTo,
  });

  factory WorkerRateAddRequest.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return WorkerRateAddRequest(
      rate: json["rate"] as String,
      currency: json["currency"] as String,
      effectiveFrom: json["effectiveFrom"] as String,
      effectiveTo: json.containsKey("effectiveTo") ? json["effectiveTo"] as String : null,
    );
  }

  final String rate;

  final String currency;

  final String effectiveFrom;

  final String? effectiveTo;

  static const _knownKeys = <String>{"rate", "currency", "effectiveFrom", "effectiveTo"};

  Map<String, Object?> toJson() => {
    "rate": this.rate,
    "currency": this.currency,
    "effectiveFrom": this.effectiveFrom,
    if (this.effectiveTo != null) "effectiveTo": this.effectiveTo,
  };
}
