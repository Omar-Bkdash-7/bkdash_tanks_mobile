class DashboardControllerGetResponseAccountsObjectDataTotalsItem {
  const DashboardControllerGetResponseAccountsObjectDataTotalsItem({
    required this.currency,
    required this.balance,
  });

  factory DashboardControllerGetResponseAccountsObjectDataTotalsItem.fromJson(
    Map<String, Object?> json,
  ) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return DashboardControllerGetResponseAccountsObjectDataTotalsItem(
      currency: json["currency"] as String,
      balance: json["balance"] as String,
    );
  }

  final String currency;

  final String balance;

  static const _knownKeys = <String>{"currency", "balance"};

  Map<String, Object?> toJson() => {"currency": this.currency, "balance": this.balance};
}
