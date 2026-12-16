import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_money/bkdash_money.dart';

/// Whether an account is a cashbox or a bank account (`financial_accounts.type`).
enum FinanceAccountType {
  cash('CASH'),
  bank('BANK');

  const FinanceAccountType(this.wireName);

  final String wireName;

  static FinanceAccountType parse(Object? value) {
    for (final type in FinanceAccountType.values) {
      if (type.wireName == value) return type;
    }
    throw FormatException('unknown account type: $value');
  }
}

/// One financial account as `GET /v1/accounts` sends it (S8.1).
///
/// `balance` is computed by finance: the opening balance plus all ledger
/// entries in the account's currency. It stays a decimal string on the wire.
final class FinanceAccount {
  const FinanceAccount({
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

  factory FinanceAccount.fromJson(Map<String, Object?> json) {
    return FinanceAccount(
      accountId: _string(json, 'accountId'),
      code: _string(json, 'code'),
      name: _string(json, 'name'),
      type: FinanceAccountType.parse(json['type']),
      currency: _string(json, 'currency'),
      openingBalance: _string(json, 'openingBalance'),
      openingDate: BusinessDate.parse(_string(json, 'openingDate')),
      isDefault: _bool(json, 'isDefault'),
      isActive: _bool(json, 'isActive'),
      balance: _string(json, 'balance'),
      createdAt: _string(json, 'createdAt'),
      updatedAt: _string(json, 'updatedAt'),
    );
  }

  final String accountId;
  final String code;
  final String name;
  final FinanceAccountType type;
  final String currency;
  final String openingBalance;
  final BusinessDate openingDate;
  final bool isDefault;
  final bool isActive;
  final String balance;
  final String createdAt;
  final String updatedAt;

  /// `Code · Name`, the one line a picker shows.
  String get label => '$code · $name';
}

/// One page of accounts.
final class FinanceAccountPage {
  const FinanceAccountPage({
    required this.accounts,
    required this.total,
    required this.limit,
    required this.offset,
  });

  factory FinanceAccountPage.fromJson(Map<String, Object?> json) {
    final Object? rows = json['accounts'];
    if (rows is! List<Object?>) {
      throw const FormatException('accounts must be a list');
    }
    return FinanceAccountPage(
      accounts: <FinanceAccount>[
        for (final row in rows)
          if (row is Map<String, Object?>)
            FinanceAccount.fromJson(row)
          else
            throw const FormatException('an account row must be an object'),
      ],
      total: _int(json, 'total'),
      limit: _int(json, 'limit'),
      offset: _int(json, 'offset'),
    );
  }

  final List<FinanceAccount> accounts;
  final int total;
  final int limit;
  final int offset;
}

/// The `POST /v1/accounts` body (S8.1).
final class FinanceAccountCreateWrite {
  const FinanceAccountCreateWrite({
    required this.code,
    required this.name,
    required this.type,
    required this.currency,
    required this.openingDate,
    this.openingBalance = '0',
    this.isDefault = false,
  });

  /// The contract's code shape: 1..20 of letters, digits, dot, dash,
  /// underscore.
  static final RegExp codePattern = RegExp(r'^[A-Za-z0-9._-]{1,20}$');

  /// The contract's amount shape: dec(18,2) with at most two decimals.
  static final RegExp amountPattern = RegExp(r'^\d{1,16}(\.\d{1,2})?$');

  final String code;
  final String name;
  final FinanceAccountType type;
  final String currency;
  final String openingBalance;
  final BusinessDate openingDate;
  final bool isDefault;

  Map<String, Object?> toJson() => <String, Object?>{
    'code': code.trim(),
    'name': name.trim(),
    'type': type.wireName,
    'currency': currency,
    'openingBalance': openingBalance.trim().isEmpty ? '0' : openingBalance.trim(),
    'openingDate': openingDate.iso8601,
    'isDefault': isDefault,
  };
}

/// The sum of the balances of [accounts] per currency, keyed by ISO code.
///
/// Amounts are summed as decimals, never doubles, so the total matches the
/// server's strings.
Map<String, String> financeTotalsByCurrency(Iterable<FinanceAccount> accounts) {
  final Map<String, Decimal> sums = <String, Decimal>{};
  for (final account in accounts) {
    final Decimal amount = Decimal.parse(account.balance);
    sums[account.currency] = (sums[account.currency] ?? Decimal.zero) + amount;
  }
  final List<String> currencies = sums.keys.toList(growable: false)..sort();
  return <String, String>{for (final currency in currencies) currency: sums[currency]!.toString()};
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

int _int(Map<String, Object?> map, String key) {
  final Object? value = map[key];
  if (value is int) return value;
  throw FormatException('account.$key must be an integer, got $value');
}
