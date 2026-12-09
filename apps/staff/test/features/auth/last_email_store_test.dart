import 'package:bkdash_staff/features/auth/data/last_email_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The login form starts from the last address, but a record the email rule
/// refuses must never pre-fill a form that would immediately reject it.
void main() {
  setUp(() => SharedPreferences.setMockInitialValues(<String, Object>{}));

  test('a written address is trimmed and read back', () async {
    final store = SharedPreferencesLastEmailStore();

    await store.write('  staff@bkdash.example ');

    expect(await store.read(), 'staff@bkdash.example');
  });

  test('an invalid stored address is dropped instead of returned', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      SharedPreferencesLastEmailStore.key: 'not-an-email',
    });
    final store = SharedPreferencesLastEmailStore();

    expect(await store.read(), isNull);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.containsKey(SharedPreferencesLastEmailStore.key), isFalse);
  });

  test('a missing record is null and clear removes only that key', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{'unrelated': true});
    final store = SharedPreferencesLastEmailStore();

    expect(await store.read(), isNull);

    await store.write('staff@bkdash.example');
    await store.clear();

    expect(await store.read(), isNull);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool('unrelated'), isTrue);
  });
}
