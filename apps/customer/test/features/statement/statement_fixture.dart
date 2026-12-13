import '../../support/fake_me_backend.dart';

/// One `GET /me/statement` entry in the generated DTO's required shape.
Map<String, Object?> statementEntryJson({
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
    'fxRate': '1',
    'baseAmount': amount,
    'sourceType': type,
    'sourceId': null,
    'reversalOfId': null,
    'businessDate': businessDate,
    'occurredAt': '${businessDate}T09:30:00.000Z',
    'note': note,
  };
}

/// One `GET /me/statement` body: the contract's envelope around [entries].
Map<String, Object?> statementJson({
  String currency = 'SYP',
  String opening = '0.00',
  required List<Map<String, Object?>> entries,
  required String closing,
  String format = 'JSON',
  String? csv,
}) {
  return <String, Object?>{
    'customerId': meTestCustomerId,
    'customerName': 'Contract Customer',
    'currency': currency,
    'openingBalance': opening,
    'entries': entries,
    'closingBalance': closing,
    'format': format,
    'csv': csv,
  };
}

/// [count] invoice rows of 1.00, for the laziness and isolate tests.
List<Map<String, Object?>> invoiceEntries(int count) {
  return <Map<String, Object?>>[
    for (int index = 1; index <= count; index++)
      statementEntryJson(
        id: 'e-$index',
        type: 'INVOICE',
        amount: '1.00',
        businessDate: '2026-01-10',
      ),
  ];
}
