import 'package:bkdash_customer/features/orders/data/order_seen_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const String user = 'user-1';

  setUp(() => SharedPreferences.setMockInitialValues(<String, Object>{}));

  test('a written record is read back by the next launch', () async {
    final store = SharedPreferencesOrderSeenStore();
    await store.write(user, <String, String>{'order-1': 'CONFIRMED', 'order-2': 'UNKNOWN'});

    expect(await SharedPreferencesOrderSeenStore().read(user), <String, String>{
      'order-1': 'CONFIRMED',
      'order-2': 'UNKNOWN',
    });
  });

  test('a first launch is empty, not an error', () async {
    expect(await SharedPreferencesOrderSeenStore().read(user), isEmpty);
  });

  test('the record is per user, so another account never reads it', () async {
    final store = SharedPreferencesOrderSeenStore();
    await store.write(user, <String, String>{'order-1': 'CONFIRMED'});

    expect(await store.read('user-2'), isEmpty);
    expect(await store.read(user), isNotEmpty);
  });

  test('an unreadable record is dropped and treated as a first launch', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      SharedPreferencesOrderSeenStore.keyFor(user): '{"version":1,"statuses":"not a map"}',
    });

    expect(await SharedPreferencesOrderSeenStore().read(user), isEmpty);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString(SharedPreferencesOrderSeenStore.keyFor(user)), isNull);
  });

  test('writing an empty map removes the record', () async {
    final store = SharedPreferencesOrderSeenStore();
    await store.write(user, <String, String>{'order-1': 'CONFIRMED'});
    await store.write(user, const <String, String>{});

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString(SharedPreferencesOrderSeenStore.keyFor(user)), isNull);
  });

  test('clearing one user leaves another user alone', () async {
    final store = SharedPreferencesOrderSeenStore();
    await store.write(user, <String, String>{'order-1': 'CONFIRMED'});
    await store.write('user-2', <String, String>{'order-9': 'REQUESTED'});

    await store.clear(user);

    expect(await store.read(user), isEmpty);
    expect(await store.read('user-2'), <String, String>{'order-9': 'REQUESTED'});
  });
}
