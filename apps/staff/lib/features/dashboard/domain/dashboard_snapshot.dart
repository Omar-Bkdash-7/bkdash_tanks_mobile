/// The staff dashboard's answer (`GET /v1/dashboard`, design 07).
///
/// The gateway composes the screen from five services, so every part is either
/// present or explicitly missing: a stopped service marks its section
/// `{ ok: false, reason }` and the other cards still render. `partial` says
/// whether that happened at all.
library;

/// One part of the dashboard: its data, or why it is missing.
sealed class DashboardPart<T> {
  const DashboardPart();
}

/// The part answered; [value] is its data.
final class DashboardAvailable<T> extends DashboardPart<T> {
  const DashboardAvailable(this.value);

  final T value;
}

/// The part is missing; [reason] is the gateway's word (`unavailable`,
/// `timeout` or `failed`) and is only for diagnostics, never for the user.
final class DashboardUnavailable<T> extends DashboardPart<T> {
  const DashboardUnavailable(this.reason);

  final String reason;
}

/// One amount in one currency, as the contract sends it (a decimal string).
final class CurrencyAmount {
  const CurrencyAmount({required this.currency, required this.outstanding});

  final String currency;
  final String outstanding;
}

/// Receivables: what every customer owes, in the base currency.
final class Receivables {
  const Receivables({
    required this.totalExposureBase,
    required this.customers,
    required this.overLimit,
    this.fxRate,
  });

  final String totalExposureBase;
  final int customers;
  final int overLimit;

  /// The official rate (base units per one secondary unit) the server used;
  /// null when the deployment published none.
  final String? fxRate;
}

/// Payables: what is still open on the suppliers' invoices.
final class Payables {
  const Payables({required this.payables, required this.buckets});

  final List<CurrencyAmount> payables;

  /// Aging buckets (`current`, `1-30`, …), each with its outstanding amount.
  final List<MapEntry<String, String>> buckets;
}

/// Stock: the costed value of what is on hand, and what is running low.
final class StockValue {
  const StockValue({
    required this.items,
    required this.lowStock,
    required this.valueBase,
    required this.truncated,
  });

  final int items;
  final int lowStock;
  final String valueBase;

  /// True when the page cap stopped the sum before the last item.
  final bool truncated;
}

/// One cash account's balance.
final class CashAccount {
  const CashAccount({
    required this.accountId,
    required this.code,
    required this.name,
    required this.currency,
    required this.balance,
  });

  final String accountId;
  final String code;
  final String name;
  final String currency;
  final String balance;
}

/// Cash: each account's balance and the total per currency.
final class Cash {
  const Cash({required this.accounts, required this.totals, required this.truncated});

  final List<CashAccount> accounts;
  final List<CurrencyAmount> totals;
  final bool truncated;
}

/// Today's invoiced revenue, in the base currency.
final class TodaySales {
  const TodaySales(this.revenueBase);

  final String revenueBase;
}

/// The whole dashboard at one moment.
final class DashboardSnapshot {
  const DashboardSnapshot({
    required this.generatedAt,
    required this.businessDate,
    required this.baseCurrency,
    required this.partial,
    required this.receivables,
    required this.payables,
    required this.stock,
    required this.cash,
    required this.todaySales,
  });

  /// Reads the gateway's body. A malformed part fails loudly: a card with a
  /// wrong number is worse than a card that says it is unavailable.
  factory DashboardSnapshot.fromJson(Map<String, Object?> json) {
    return DashboardSnapshot(
      generatedAt: _dateTime(json, 'generatedAt'),
      businessDate: _string(json, 'businessDate'),
      baseCurrency: _string(json, 'baseCurrency'),
      partial: _bool(json, 'partial'),
      receivables: _part<Receivables>(
        json['customers'],
        'customers',
        (data) => Receivables(
          totalExposureBase: _string(data, 'totalExposureBase'),
          customers: _int(data, 'customers'),
          overLimit: _int(data, 'overLimit'),
          fxRate: _optionalString(data, 'fxRate'),
        ),
      ),
      payables: _part<Payables>(
        json['suppliers'],
        'suppliers',
        (data) => Payables(
          payables: <CurrencyAmount>[
            for (final entry in _list(data, 'payables'))
              CurrencyAmount(
                currency: _string(entry, 'currency'),
                outstanding: _string(entry, 'outstanding'),
              ),
          ],
          buckets: <MapEntry<String, String>>[
            for (final entry in _list(data, 'buckets'))
              MapEntry<String, String>(_string(entry, 'bucket'), _string(entry, 'outstanding')),
          ],
        ),
      ),
      stock: _part<StockValue>(
        json['stock'],
        'stock',
        (data) => StockValue(
          items: _int(data, 'items'),
          lowStock: _int(data, 'lowStock'),
          valueBase: _string(data, 'valueBase'),
          truncated: _bool(data, 'truncated'),
        ),
      ),
      cash: _part<Cash>(
        json['accounts'],
        'accounts',
        (data) => Cash(
          accounts: <CashAccount>[
            for (final entry in _list(data, 'accounts'))
              CashAccount(
                accountId: _string(entry, 'accountId'),
                code: _string(entry, 'code'),
                name: _string(entry, 'name'),
                currency: _string(entry, 'currency'),
                balance: _string(entry, 'balance'),
              ),
          ],
          totals: <CurrencyAmount>[
            for (final entry in _list(data, 'totals'))
              CurrencyAmount(
                currency: _string(entry, 'currency'),
                outstanding: _string(entry, 'balance'),
              ),
          ],
          truncated: _bool(data, 'truncated'),
        ),
      ),
      todaySales: _part<TodaySales>(
        json['todaySales'],
        'todaySales',
        (data) => TodaySales(_string(data, 'revenueBase')),
      ),
    );
  }

  final DateTime generatedAt;

  /// The factory's calendar day the parts describe.
  final String businessDate;

  final String baseCurrency;

  /// True when at least one part is missing.
  final bool partial;

  final DashboardPart<Receivables> receivables;
  final DashboardPart<Payables> payables;
  final DashboardPart<StockValue> stock;
  final DashboardPart<Cash> cash;
  final DashboardPart<TodaySales> todaySales;
}

DashboardPart<T> _part<T>(Object? raw, String name, T Function(Map<String, Object?> data) parse) {
  if (raw is! Map<String, Object?>) {
    throw FormatException('dashboard.$name must be an object');
  }
  if (raw['ok'] == true) {
    final Object? data = raw['data'];
    if (data is! Map<String, Object?>) {
      throw FormatException('dashboard.$name.data must be an object');
    }
    return DashboardAvailable<T>(parse(data));
  }
  if (raw['ok'] == false) {
    final Object? reason = raw['reason'];
    return DashboardUnavailable<T>(reason is String ? reason : 'failed');
  }
  throw FormatException('dashboard.$name must carry ok and data or reason');
}

String _string(Map<String, Object?> map, String key) {
  final Object? value = map[key];
  if (value is String) return value;
  throw FormatException('dashboard.$key must be a string, got $value');
}

String? _optionalString(Map<String, Object?> map, String key) {
  final Object? value = map[key];
  if (value == null) return null;
  if (value is String) return value;
  throw FormatException('dashboard.$key must be a string or null, got $value');
}

int _int(Map<String, Object?> map, String key) {
  final Object? value = map[key];
  if (value is int) return value;
  throw FormatException('dashboard.$key must be an integer, got $value');
}

bool _bool(Map<String, Object?> map, String key) {
  final Object? value = map[key];
  if (value is bool) return value;
  throw FormatException('dashboard.$key must be a boolean, got $value');
}

DateTime _dateTime(Map<String, Object?> map, String key) {
  return DateTime.parse(_string(map, key)).toUtc();
}

List<Map<String, Object?>> _list(Map<String, Object?> map, String key) {
  final Object? value = map[key];
  if (value is! List<Object?>) {
    throw FormatException('dashboard.$key must be a list');
  }
  return <Map<String, Object?>>[
    for (final entry in value)
      if (entry is Map<String, Object?>)
        entry
      else
        throw FormatException('dashboard.$key must hold objects'),
  ];
}
