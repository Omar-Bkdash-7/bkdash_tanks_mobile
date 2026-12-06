class PayrollPeriodCalculateRequest {
  const PayrollPeriodCalculateRequest({this.fxRates = const {}});

  factory PayrollPeriodCalculateRequest.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return PayrollPeriodCalculateRequest(
      fxRates: json.containsKey("fxRates")
          ? (json["fxRates"] as Map<String, Object?>).map(
              (key, item) => MapEntry(key, item as String),
            )
          : const {},
    );
  }

  final Map<String, String> fxRates;

  static const _knownKeys = <String>{"fxRates"};

  Map<String, Object?> toJson() => {
    "fxRates": this.fxRates.map((key, item) => MapEntry(key, item)),
  };
}
