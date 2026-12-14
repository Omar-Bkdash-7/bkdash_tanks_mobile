/// One cashbox or bank account of `GET /v1/accounts`.
///
/// The supplier payment form only needs what it takes to pick an account: the
/// identity, the owning currency and whether the account may still take money.
final class FinanceAccount {
  const FinanceAccount({
    required this.accountId,
    required this.code,
    required this.name,
    required this.currency,
    required this.isActive,
  });

  factory FinanceAccount.fromJson(Map<String, Object?> json) {
    return FinanceAccount(
      accountId: _string(json, 'accountId'),
      code: _string(json, 'code'),
      name: _string(json, 'name'),
      currency: _string(json, 'currency'),
      isActive: _bool(json, 'isActive'),
    );
  }

  final String accountId;
  final String code;
  final String name;
  final String currency;
  final bool isActive;

  /// `Code · Name`, the one line a picker shows.
  String get label => '$code · $name';
}

String _string(Map<String, Object?> map, String key) {
  final Object? value = map[key];
  if (value is String && value.isNotEmpty) return value;
  throw FormatException('account.$key must be a non-empty string, got $value');
}

bool _bool(Map<String, Object?> map, String key) {
  final Object? value = map[key];
  if (value is bool) return value;
  throw FormatException('account.$key must be a boolean, got $value');
}
