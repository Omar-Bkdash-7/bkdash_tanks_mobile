import 'dart:convert';

import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_staff/features/pending/data/pending_submission_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  BkdPendingSubmission submission({String id = 'one', bool verified = false}) {
    return BkdPendingSubmission(
      id: id,
      idempotencyKey: 'key-$id',
      title: 'Order INV-2026-000123',
      subtitle: 'Al Noor Trading',
      amountLabel: '1,250.00 SYP',
      createdAt: DateTime.utc(2026, 12, 9, 9, 30),
      verified: verified,
    );
  }

  setUp(() => SharedPreferences.setMockInitialValues(<String, Object>{}));

  test('the tray survives a restart, orders and keys included', () async {
    await SharedPreferencesPendingSubmissionStore().write(<BkdPendingSubmission>[
      submission(id: 'one'),
      submission(id: 'two', verified: true),
    ]);

    final stored = await SharedPreferencesPendingSubmissionStore().read();

    expect(stored.map((item) => item.id), <String>['one', 'two']);
    expect(stored.first.idempotencyKey, 'key-one');
    expect(stored.first.amountLabel, '1,250.00 SYP');
    expect(stored.last.verified, isTrue);
    expect(stored.first.createdAt, DateTime.utc(2026, 12, 9, 9, 30));
  });

  test('no record is an empty tray, not an error', () async {
    expect(await SharedPreferencesPendingSubmissionStore().read(), isEmpty);
  });

  test('an unreadable record is dropped and treated as empty', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      SharedPreferencesPendingSubmissionStore.key: 'not a tray',
    });

    expect(await SharedPreferencesPendingSubmissionStore().read(), isEmpty);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString(SharedPreferencesPendingSubmissionStore.key), isNull);
  });

  test('one malformed entry drops the whole unreadable array', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      SharedPreferencesPendingSubmissionStore.key: jsonEncode(<Object?>[
        submission().toJson(),
        <String, Object?>{'id': 'missing-the-key'},
      ]),
    });

    expect(await SharedPreferencesPendingSubmissionStore().read(), isEmpty);
  });

  test('the record is one JSON array under the documented key', () async {
    await SharedPreferencesPendingSubmissionStore().write(<BkdPendingSubmission>[submission()]);

    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(SharedPreferencesPendingSubmissionStore.key);
    expect(raw, isNotNull);
    expect(jsonDecode(raw!), isA<List<Object?>>());
  });
}
