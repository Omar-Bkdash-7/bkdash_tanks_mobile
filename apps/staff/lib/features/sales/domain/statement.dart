import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_money/bkdash_money.dart';

/// The ledger entry kinds of a customer statement (`GET /customers/:id/statement`).
enum StatementEntryType {
  openingBalance('OPENING_BALANCE'),
  invoice('INVOICE'),
  invoiceCancel('INVOICE_CANCEL'),
  payment('PAYMENT'),
  paymentVoid('PAYMENT_VOID'),
  returnCredit('RETURN_CREDIT'),
  adjustment('ADJUSTMENT'),
  writeOff('WRITE_OFF');

  const StatementEntryType(this.wireName);

  final String wireName;

  static StatementEntryType parse(Object? value) {
    for (final type in StatementEntryType.values) {
      if (type.wireName == value) return type;
    }
    throw FormatException('unknown statement entry type: $value');
  }
}

/// The statement's wire format.
enum StatementFormat {
  json('JSON'),
  csv('CSV');

  const StatementFormat(this.wireName);

  final String wireName;
}

/// One line of the customer ledger, signed: a debit is positive, a credit is
/// negative.
final class StatementEntry {
  const StatementEntry({
    required this.entryId,
    required this.entryType,
    required this.amount,
    required this.fxRate,
    required this.baseAmount,
    required this.sourceType,
    required this.businessDate,
    required this.occurredAt,
    this.sourceId,
    this.reversalOfId,
    this.note,
  });

  factory StatementEntry.fromJson(Map<String, Object?> json) {
    return StatementEntry(
      entryId: _string(json, 'entryId'),
      entryType: StatementEntryType.parse(json['entryType']),
      amount: _string(json, 'amount'),
      fxRate: _string(json, 'fxRate'),
      baseAmount: _string(json, 'baseAmount'),
      sourceType: _string(json, 'sourceType'),
      sourceId: _optionalString(json, 'sourceId'),
      reversalOfId: _optionalString(json, 'reversalOfId'),
      businessDate: BusinessDate.parse(_string(json, 'businessDate')),
      occurredAt: DateTime.parse(_string(json, 'occurredAt')),
      note: _optionalString(json, 'note'),
    );
  }

  final String entryId;
  final StatementEntryType entryType;

  /// The signed amount in the statement's currency.
  final String amount;
  final String fxRate;
  final String baseAmount;
  final String sourceType;
  final String? sourceId;
  final String? reversalOfId;
  final BusinessDate businessDate;
  final DateTime occurredAt;
  final String? note;

  /// The document this entry came from, when it is one a staff screen can open.
  bool get opensInvoice => entryType == StatementEntryType.invoice && sourceId != null;

  bool get opensPayment => entryType == StatementEntryType.payment && sourceId != null;
}

/// One currency's statement: the balance before the window, the entries inside
/// it, and the balance after it.
final class CustomerStatement {
  const CustomerStatement({
    required this.customerId,
    required this.customerName,
    required this.currency,
    required this.openingBalance,
    required this.entries,
    required this.closingBalance,
    this.format = StatementFormat.json,
    this.csv,
  });

  factory CustomerStatement.fromJson(Map<String, Object?> json) {
    final Object? rows = json['entries'];
    if (rows is! List<Object?>) {
      throw const FormatException('statement.entries must be a list');
    }
    return CustomerStatement(
      customerId: _string(json, 'customerId'),
      customerName: _string(json, 'customerName'),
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
      format: switch (json['format']) {
        'CSV' => StatementFormat.csv,
        _ => StatementFormat.json,
      },
      csv: _optionalString(json, 'csv'),
    );
  }

  final String customerId;
  final String customerName;
  final String currency;
  final String openingBalance;
  final List<StatementEntry> entries;
  final String closingBalance;
  final StatementFormat format;
  final String? csv;

  /// The running balance after each entry, starting from the opening balance.
  ///
  /// The arithmetic is the [Money] package's one rule; the vector
  /// `opening + sum(entries) = closing` is what the screen shows and the test
  /// checks.
  List<Money> runningBalances(MoneyScale scale) {
    Money running = Money.parse(openingBalance, currency, scale);
    return <Money>[
      for (final entry in entries)
        running = running.add(Money.parse(entry.amount, currency, scale)),
    ];
  }

  /// The opening balance as money, in the statement's currency.
  Money opening(MoneyScale scale) => Money.parse(openingBalance, currency, scale);

  /// The closing balance as money, in the statement's currency.
  Money closing(MoneyScale scale) => Money.parse(closingBalance, currency, scale);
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
