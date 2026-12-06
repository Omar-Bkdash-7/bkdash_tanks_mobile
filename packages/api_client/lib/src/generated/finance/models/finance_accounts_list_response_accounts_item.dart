import 'finance_accounts_list_response_accounts_item_type.dart';

class FinanceAccountsListResponseAccountsItem {
  const FinanceAccountsListResponseAccountsItem({
    required this.accountId,
    required this.code,
    required this.name,
    required this.type,
    required this.currency,
    required this.openingBalance,
    required this.openingDate,
    required this.isDefault,
    required this.isActive,
    required this.balance,
    required this.createdAt,
    required this.updatedAt,
  });

  factory FinanceAccountsListResponseAccountsItem.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return FinanceAccountsListResponseAccountsItem(
      accountId: json["accountId"] as String,
      code: json["code"] as String,
      name: json["name"] as String,
      type: FinanceAccountsListResponseAccountsItemType.fromJson(json["type"]),
      currency: json["currency"] as String,
      openingBalance: json["openingBalance"] as String,
      openingDate: json["openingDate"] as String,
      isDefault: json["isDefault"] as bool,
      isActive: json["isActive"] as bool,
      balance: json["balance"] as String,
      createdAt: DateTime.parse(json["createdAt"] as String).toUtc(),
      updatedAt: DateTime.parse(json["updatedAt"] as String).toUtc(),
    );
  }

  final String accountId;

  final String code;

  final String name;

  final FinanceAccountsListResponseAccountsItemType type;

  final String currency;

  final String openingBalance;

  final String openingDate;

  final bool isDefault;

  final bool isActive;

  final String balance;

  final DateTime createdAt;

  final DateTime updatedAt;

  static const _knownKeys = <String>{
    "accountId",
    "code",
    "name",
    "type",
    "currency",
    "openingBalance",
    "openingDate",
    "isDefault",
    "isActive",
    "balance",
    "createdAt",
    "updatedAt",
  };

  Map<String, Object?> toJson() => {
    "accountId": this.accountId,
    "code": this.code,
    "name": this.name,
    "type": this.type.toJson(),
    "currency": this.currency,
    "openingBalance": this.openingBalance,
    "openingDate": this.openingDate,
    "isDefault": this.isDefault,
    "isActive": this.isActive,
    "balance": this.balance,
    "createdAt": this.createdAt.toUtc().toIso8601String(),
    "updatedAt": this.updatedAt.toUtc().toIso8601String(),
  };
}
