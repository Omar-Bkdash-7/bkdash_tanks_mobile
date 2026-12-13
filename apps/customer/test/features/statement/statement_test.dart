import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_customer/features/statement/domain/statement.dart';
import 'package:bkdash_money/bkdash_money.dart';
import 'package:flutter_test/flutter_test.dart';

/// The deployment's scale in the customer tests: both currencies have cents.
final MoneyScale _scale = MoneyScale(
  baseCurrency: 'SYP',
  baseDecimals: 2,
  secondaryCurrency: 'USD',
  secondaryDecimals: 2,
);

Map<String, Object?> _entry({
  required String id,
  required String type,
  required String amount,
  String businessDate = '2026-01-10',
  String? note,
}) {
  return <String, Object?>{
    'entryId': id,
    'entryType': type,
    'amount': amount,
    'businessDate': businessDate,
    'occurredAt': '${businessDate}T09:30:00.000Z',
    'note': note,
  };
}

CustomerStatement _statement({
  String opening = '0.00',
  String closing = '0.00',
  List<Object?> entries = const <Object?>[],
}) {
  return CustomerStatement.fromJson(<String, Object?>{
    'currency': 'SYP',
    'openingBalance': opening,
    'entries': entries,
    'closingBalance': closing,
  });
}

void main() {
  group('statementWindow follows the factory calendar', () {
    final BusinessDate today = BusinessDate(2026, 3, 15);

    test('this month starts on the first day and stays open-ended', () {
      expect(statementWindow(StatementRangePreset.thisMonth, today), (
        from: '2026-03-01',
        to: null,
      ));
    });

    test('30 days includes today and the 29 before it', () {
      expect(statementWindow(StatementRangePreset.lastThirtyDays, today), (
        from: '2026-02-14',
        to: null,
      ));
    });

    test('90 days includes today and the 89 before it across a year boundary', () {
      expect(statementWindow(StatementRangePreset.lastNinetyDays, today), (
        from: '2025-12-16',
        to: null,
      ));
    });
  });

  group('running balance', () {
    test('adds the signed entries from the opening balance', () {
      final CustomerStatement statement = _statement(
        opening: '1000.00',
        closing: '750.25',
        entries: <Object?>[
          _entry(id: 'e1', type: 'INVOICE', amount: '250.50'),
          _entry(id: 'e2', type: 'PAYMENT', amount: '-400.00'),
          _entry(id: 'e3', type: 'RETURN_CREDIT', amount: '-100.25'),
        ],
      );

      final List<Money> running = statement.runningBalances(_scale);

      expect(running.map((Money money) => money.toApiString()), <String>[
        '1250.50',
        '850.50',
        '750.25',
      ]);
    });

    test('the last running balance equals the server closing balance', () {
      final CustomerStatement statement = _statement(
        opening: '-500.00',
        closing: '-150.00',
        entries: <Object?>[
          _entry(id: 'e1', type: 'INVOICE', amount: '400.00'),
          _entry(id: 'e2', type: 'PAYMENT', amount: '-50.00'),
        ],
      );

      final List<Money> running = statement.runningBalances(_scale);

      expect(running.last, statement.closing(_scale));
    });

    test('uses the currency exponent, not a hard-coded two decimals', () {
      final MoneyScale zeroDecimals = MoneyScale(
        baseCurrency: 'SYP',
        baseDecimals: 0,
        secondaryCurrency: 'USD',
        secondaryDecimals: 2,
      );
      final CustomerStatement statement = _statement(
        opening: '1000',
        closing: '850',
        entries: <Object?>[
          _entry(id: 'e1', type: 'INVOICE', amount: '250'),
          _entry(id: 'e2', type: 'PAYMENT', amount: '-400'),
        ],
      );

      expect(statement.runningBalances(zeroDecimals).map((Money m) => m.toApiString()), <String>[
        '1250',
        '850',
      ]);
    });

    test('an empty window keeps the opening balance and has no rows', () {
      final CustomerStatement statement = _statement(
        opening: '125.00',
        closing: '125.00',
        entries: const <Object?>[],
      );

      expect(statement.isEmpty, isTrue);
      expect(statement.runningBalances(_scale), isEmpty);
      expect(statement.opening(_scale), statement.closing(_scale));
    });
  });

  group('the wire document', () {
    test('reads every ledger kind and maps an unknown one to neutral', () {
      const Map<String, StatementEntryType> expected = <String, StatementEntryType>{
        'OPENING_BALANCE': StatementEntryType.openingBalance,
        'INVOICE': StatementEntryType.invoice,
        'INVOICE_CANCEL': StatementEntryType.invoiceCancel,
        'PAYMENT': StatementEntryType.payment,
        'PAYMENT_VOID': StatementEntryType.paymentVoid,
        'RETURN_CREDIT': StatementEntryType.returnCredit,
        'ADJUSTMENT': StatementEntryType.adjustment,
        'WRITE_OFF': StatementEntryType.writeOff,
        'SOMETHING_NEW': StatementEntryType.unknown,
      };

      for (final MapEntry<String, StatementEntryType> row in expected.entries) {
        final StatementEntry entry = StatementEntry.fromJson(
          _entry(id: 'e-${row.key}', type: row.key, amount: '1.00'),
        );
        expect(entry.entryType, row.value, reason: row.key);
      }
    });

    test('keeps the note and the business date the server sent', () {
      final StatementEntry entry = StatementEntry.fromJson(
        _entry(
          id: 'e1',
          type: 'INVOICE',
          amount: '15.00',
          businessDate: '2026-02-28',
          note: 'INV-0007',
        ),
      );

      expect(entry.note, 'INV-0007');
      expect(entry.businessDate, BusinessDate(2026, 2, 28));
      expect(entry.occurredAt, DateTime.utc(2026, 2, 28, 9, 30));
    });

    test('the CSV is optional and only present when the server rendered it', () {
      final CustomerStatement plain = _statement();
      expect(plain.csv, isNull);

      final CustomerStatement withCsv = CustomerStatement.fromJson(<String, Object?>{
        'currency': 'SYP',
        'openingBalance': '0.00',
        'entries': <Object?>[],
        'closingBalance': '0.00',
        'csv': 'date,type,amount\n',
      });
      expect(withCsv.csv, 'date,type,amount\n');
    });

    test('refuses a document whose entries are not a list', () {
      expect(
        () => CustomerStatement.fromJson(<String, Object?>{
          'currency': 'SYP',
          'openingBalance': '0.00',
          'entries': 'nope',
          'closingBalance': '0.00',
        }),
        throwsFormatException,
      );
    });
  });

  test('the query is the provider family key, so equal windows reuse a read', () {
    const StatementQuery first = StatementQuery(currency: 'SYP', from: '2026-01-01');
    const StatementQuery same = StatementQuery(currency: 'SYP', from: '2026-01-01');
    const StatementQuery other = StatementQuery(currency: 'USD', from: '2026-01-01');

    expect(first, same);
    expect(first.hashCode, same.hashCode);
    expect(first, isNot(other));
  });

  test('the format carries the contract spelling', () {
    expect(StatementFormat.json.wire, 'JSON');
    expect(StatementFormat.csv.wire, 'CSV');
  });
}
