class DashboardControllerGetResponseAccountsObjectDataAccountsItem {
  const DashboardControllerGetResponseAccountsObjectDataAccountsItem({
    required this.accountId,
    required this.code,
    required this.name,
    required this.currency,
    required this.balance,
  });

  factory DashboardControllerGetResponseAccountsObjectDataAccountsItem.fromJson(
    Map<String, Object?> json,
  ) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return DashboardControllerGetResponseAccountsObjectDataAccountsItem(
      accountId: json["accountId"] as String,
      code: json["code"] as String,
      name: json["name"] as String,
      currency: json["currency"] as String,
      balance: json["balance"] as String,
    );
  }

  final String accountId;

  final String code;

  final String name;

  final String currency;

  final String balance;

  static const _knownKeys = <String>{"accountId", "code", "name", "currency", "balance"};

  Map<String, Object?> toJson() => {
    "accountId": this.accountId,
    "code": this.code,
    "name": this.name,
    "currency": this.currency,
    "balance": this.balance,
  };
}
