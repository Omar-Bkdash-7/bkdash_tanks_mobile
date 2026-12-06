class SalesReportsControllerReceivablesAgingResponseTotalsItem {
  const SalesReportsControllerReceivablesAgingResponseTotalsItem({
    required this.currency,
    required this.outstanding,
  });

  factory SalesReportsControllerReceivablesAgingResponseTotalsItem.fromJson(
    Map<String, Object?> json,
  ) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return SalesReportsControllerReceivablesAgingResponseTotalsItem(
      currency: json["currency"] as String,
      outstanding: json["outstanding"] as String,
    );
  }

  final String currency;

  final String outstanding;

  static const _knownKeys = <String>{"currency", "outstanding"};

  Map<String, Object?> toJson() => {"currency": this.currency, "outstanding": this.outstanding};
}
