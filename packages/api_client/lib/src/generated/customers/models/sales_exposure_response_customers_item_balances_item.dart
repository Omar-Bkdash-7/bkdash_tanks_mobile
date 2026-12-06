class SalesExposureResponseCustomersItemBalancesItem {
  const SalesExposureResponseCustomersItemBalancesItem({
    required this.currency,
    required this.amount,
  });

  factory SalesExposureResponseCustomersItemBalancesItem.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return SalesExposureResponseCustomersItemBalancesItem(
      currency: json["currency"] as String,
      amount: json["amount"] as String,
    );
  }

  final String currency;

  final String amount;

  static const _knownKeys = <String>{"currency", "amount"};

  Map<String, Object?> toJson() => {"currency": this.currency, "amount": this.amount};
}
