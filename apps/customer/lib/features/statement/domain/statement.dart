import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_money/bkdash_money.dart';

/// The ledger entry kinds of the customer's own statement
/// (`GET /me/statement`).
enum StatementEntryType {
  openingBalance,
  invoice,
  invoiceCancel,
  payment,
  paymentVoid,
  returnCredit,
  adjustment,
  writeOff,

  /// A kind a newer gateway added; shown as a neutral entry rather than
  /// failing the whole statement.
  unknown;

  /// Reads the contract's `entryType` string.
  static StatementEntryType fromWire(String? value) => switch (value) {
    'OPENING_BALANCE' => StatementEntryType.openingBalance,
    'INVOICE' => StatementEntryType.invoice,
    'INVOICE_CANCEL' => StatementEntryType.invoiceCancel,
    'PAYMENT' => StatementEntryType.payment,
    'PAYMENT_VOID' => StatementEntryType.paymentVoid,
    'RETURN_CREDIT' => StatementEntryType.returnCredit,
    'ADJUSTMENT' => StatementEntryType.adjustment,
    'WRITE_OFF' => StatementEntryType.writeOff,
    _ => StatementEntryType.unknown,
  };
}

/// The window presets design/02 offers. The custom window is carried by the
/// query itself, because it has no rule beyond the two dates the user picked.
enum StatementRangePreset { thisMonth, lastThirtyDays, lastNinetyDays }

/// The statement's wire format.
enum StatementFormat {
  json,
  csv;

  /// The contract's value.
  String get wire => this == StatementFormat.csv ? 'CSV' : 'JSON';
}

/// The window a preset covers, counted from the factory's today.
///
/// The upper bound is deliberately open: an entry posted today must never fall
/// outside its own period because a device clock or a midnight boundary
/// disagreed with the server. The lower bound is the first day the preset
/// includes.
({String? from, String? to}) statementWindow(StatementRangePreset preset, BusinessDate today) {
  final DateTime day = DateTime.utc(today.year, today.month, today.day);

  String date(DateTime value) => BusinessDate.fromDateTime(value).iso8601;

  return switch (preset) {
    StatementRangePreset.thisMonth => (from: date(DateTime.utc(day.year, day.month)), to: null),
    StatementRangePreset.lastThirtyDays => (
      from: date(day.subtract(const Duration(days: 29))),
      to: null,
    ),
    StatementRangePreset.lastNinetyDays => (
      from: date(day.subtract(const Duration(days: 89))),
      to: null,
    ),
  };
}

/// One currency and one window of the customer's ledger.
///
/// The dates are the contract's `YYYY-MM-DD` strings, or null for "no bound".
final class StatementQuery {
  const StatementQuery({required this.currency, this.from, this.to});

  final String currency;
  final String? from;
  final String? to;

  @override
  bool operator ==(Object other) =>
      other is StatementQuery && other.currency == currency && other.from == from && other.to == to;

  @override
  int get hashCode => Object.hash(currency, from, to);

  @override
  String toString() => 'StatementQuery($currency, ${from ?? '…'}..${to ?? '…'})';
}

/// One line of the customer ledger, signed: a debit is positive, a credit is
/// negative.
///
/// Amounts stay as the contract's decimal strings until a formatter parses
/// them with the deployment's scale, so no `double` is ever built on the way to
/// the screen (design/05).
final class StatementEntry {
  const StatementEntry({
    required this.entryId,
    required this.entryType,
    required this.amount,
    required this.businessDate,
    required this.occurredAt,
    this.note,
  });

  factory StatementEntry.fromJson(Map<String, Object?> json) {
    return StatementEntry(
      entryId: _string(json, 'entryId'),
      entryType: StatementEntryType.fromWire(_string(json, 'entryType')),
      amount: _string(json, 'amount'),
      businessDate: BusinessDate.parse(_string(json, 'businessDate')),
      occurredAt: DateTime.parse(_string(json, 'occurredAt')),
      note: _optionalString(json, 'note'),
    );
  }

  final String entryId;
  final StatementEntryType entryType;

  /// The signed amount in the statement's currency.
  final String amount;

  final BusinessDate businessDate;
  final DateTime occurredAt;
  final String? note;
}

/// One currency's statement: the balance before the window, the entries inside
/// it, and the balance after it.
final class CustomerStatement {
  const CustomerStatement({
    required this.currency,
    required this.openingBalance,
    required this.entries,
    required this.closingBalance,
    this.csv,
  });

  factory CustomerStatement.fromJson(Map<String, Object?> json) {
    final Object? rows = json['entries'];
    if (rows is! List<Object?>) {
      throw const FormatException('statement.entries must be a list');
    }
    return CustomerStatement(
      currency: _string(json, 'currency'),
      openingBalance: _string(json, 'openingBalance'),
      entries: <StatementEntry>[
        for (final row in rows)
          if (row is Map<String, Object?>)
            StatementEntry.fromJson(row)
          else
            throw const FormatException('a statement entry must be an object'),
      ],
      closingBalance: _string(json, 'closingBalance'),
      csv: _optionalString(json, 'csv'),
    );
  }

  final String currency;
  final String openingBalance;
  final List<StatementEntry> entries;
  final String closingBalance;

  /// The rendered CSV document, present only when the contract answered
  /// `format=CSV`.
  final String? csv;

  bool get isEmpty => entries.isEmpty;

  /// The opening balance as money, in the statement's currency.
  Money opening(MoneyScale scale) => Money.parse(openingBalance, currency, scale);

  /// The closing balance as money, in the statement's currency.
  Money closing(MoneyScale scale) => Money.parse(closingBalance, currency, scale);

  /// The running balance after each entry, starting from the opening balance.
  ///
  /// The arithmetic is [Money]'s one rule; the vector
  /// `opening + sum(entries) = closing` is what the screen shows and the test
  /// checks. The server's closing balance stays the authority — this list is
  /// the per-row view, never a replacement for it.
  List<Money> runningBalances(MoneyScale scale) {
    Money running = opening(scale);
    return <Money>[
      for (final entry in entries)
        running = running.add(Money.parse(entry.amount, currency, scale)),
    ];
  }
}

String _string(Map<String, Object?> map, String key) {
  final Object? value = map[key];
  if (value is String && value.isNotEmpty) return value;
  throw FormatException('statement.$key must be a non-empty string, got $value');
}

String? _optionalString(Map<String, Object?> map, String key) {
  final Object? value = map[key];
  if (value == null) return null;
  if (value is String) return value;
  throw FormatException('statement.$key must be a string or null, got $value');
}
