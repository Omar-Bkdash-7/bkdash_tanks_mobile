import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_money/bkdash_money.dart';

/// The ledger entry kinds of a supplier statement
/// (`GET /v1/suppliers/:id/statement`).
///
/// The contract has six, and no `WRITE_OFF`: a supplier balance is closed by a
/// payment, never written off.
enum SupplierEntryType {
  openingBalance('OPENING_BALANCE'),
  invoice('INVOICE'),
  invoiceCancel('INVOICE_CANCEL'),
  payment('PAYMENT'),
  paymentVoid('PAYMENT_VOID'),
  adjustment('ADJUSTMENT');

  const SupplierEntryType(this.wireName);

  final String wireName;

  static SupplierEntryType parse(Object? value) {
    for (final type in SupplierEntryType.values) {
      if (type.wireName == value) return type;
    }
    throw FormatException('unknown supplier entry type: $value');
  }
}

/// The two wire formats of the statement.
enum SupplierStatementFormat {
  json('JSON'),
  csv('CSV');

  const SupplierStatementFormat(this.wireName);

  final String wireName;
}

/// One line of the supplier ledger, signed: positive is what we owe.
final class SupplierStatementEntry {
  const SupplierStatementEntry({
    required this.entryId,
    required this.entryType,
    required this.amount,
    required this.businessDate,
    this.sourceId,
    this.note,
  });

  factory SupplierStatementEntry.fromJson(Map<String, Object?> json) {
    return SupplierStatementEntry(
      entryId: _string(json, 'entryId'),
      entryType: SupplierEntryType.parse(json['entryType']),
      amount: _string(json, 'amount'),
      sourceId: _optionalString(json, 'sourceId'),
      businessDate: BusinessDate.parse(_string(json, 'businessDate')),
      note: _optionalString(json, 'note'),
    );
  }

  final String entryId;
  final SupplierEntryType entryType;

  /// The signed amount in the statement's currency.
  final String amount;

  /// The document behind the entry, when there is one.
  final String? sourceId;
  final BusinessDate businessDate;
  final String? note;

  /// The purchase invoice this entry came from, when it came from one.
  bool get opensInvoice => entryType == SupplierEntryType.invoice && sourceId != null;
}

/// One currency's statement: the balance before the window, the entries, and
/// the balance after them.
///
/// `openingBalance + the entries = closingBalance`, because the server's
/// balance is the sum of the ledger; the screen never adds a total of its own.
final class SupplierStatement {
  const SupplierStatement({
    required this.supplierId,
    required this.supplierName,
    required this.currency,
    required this.openingBalance,
    required this.entries,
    required this.closingBalance,
    this.csv,
  });

  factory SupplierStatement.fromJson(Map<String, Object?> json) {
    final Object? rows = json['entries'];
    if (rows is! List<Object?>) {
      throw const FormatException('statement.entries must be a list');
    }
    return SupplierStatement(
      supplierId: _string(json, 'supplierId'),
      supplierName: _string(json, 'supplierName'),
      currency: _string(json, 'currency'),
      openingBalance: _string(json, 'openingBalance'),
      entries: <SupplierStatementEntry>[
        for (final row in rows)
          if (row is Map<String, Object?>)
            SupplierStatementEntry.fromJson(row)
          else
            throw const FormatException('a statement entry must be an object'),
      ],
      closingBalance: _string(json, 'closingBalance'),
      csv: _optionalString(json, 'csv'),
    );
  }

  final String supplierId;
  final String supplierName;
  final String currency;
  final String openingBalance;
  final List<SupplierStatementEntry> entries;
  final String closingBalance;

  /// The rendered document; `/statement` answers it only for `format=CSV`.
  final String? csv;

  /// The running balance after each entry, starting from the opening balance.
  List<Money> runningBalances(MoneyScale scale) {
    Money running = Money.parse(openingBalance, currency, scale);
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
