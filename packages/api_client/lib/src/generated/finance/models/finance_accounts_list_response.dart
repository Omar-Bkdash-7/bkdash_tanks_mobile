import 'finance_accounts_list_response_accounts_item.dart';

class FinanceAccountsListResponse {
  const FinanceAccountsListResponse({
    required this.accounts,
    required this.total,
    required this.limit,
    required this.offset,
  });

  factory FinanceAccountsListResponse.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return FinanceAccountsListResponse(
      accounts: (json["accounts"] as List<Object?>)
          .map(
            (item) =>
                FinanceAccountsListResponseAccountsItem.fromJson(item as Map<String, Object?>),
          )
          .toList(),
      total: _readJsonInteger(json["total"]),
      limit: _readJsonInteger(json["limit"]),
      offset: _readJsonInteger(json["offset"]),
    );
  }

  final List<FinanceAccountsListResponseAccountsItem> accounts;

  final int total;

  final int limit;

  final int offset;

  static const _knownKeys = <String>{"accounts", "total", "limit", "offset"};

  Map<String, Object?> toJson() => {
    "accounts": this.accounts.map((item) => item.toJson()).toList(),
    "total": this.total,
    "limit": this.limit,
    "offset": this.offset,
  };
}

int _readJsonInteger(Object? value) {
  if (value is int) {
    return value;
  }
  if (value is double && value.isFinite && value == value.toInt()) {
    return value.toInt();
  }
  throw FormatException('Expected a JSON integer.', value);
}
