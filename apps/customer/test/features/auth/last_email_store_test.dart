import 'package:bkdash_customer/features/auth/data/last_email_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues(<String, Object>{}));

  test('a written address is read back trimmed', () async {
    await SharedPreferencesLastEmailStore().write('  user@example.com ');

    expect(await SharedPreferencesLastEmailStore().read(), 'user@example.com');
  });

  test('no record is null, not an error', () async {
    expect(await SharedPreferencesLastEmailStore().read(), isNull);
  });

  test('an address the form would refuse is dropped', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      SharedPreferencesLastEmailStore.key: 'not-an-email',
    });

    expect(await SharedPreferencesLastEmailStore().read(), isNull);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString(SharedPreferencesLastEmailStore.key), isNull);
  });

  test('clear removes the record', () async {
    final store = SharedPreferencesLastEmailStore();
    await store.write('user@example.com');

    await store.clear();

    expect(await store.read(), isNull);
  });
}
