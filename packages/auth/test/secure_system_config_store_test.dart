import 'package:bkdash_auth/bkdash_auth.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

void main() {
  const body = '{"contractVersion":"9.9.9","minAppVersion":"0.1.0"}';

  late MemorySecureStorage storage;

  setUp(() => storage = MemorySecureStorage());

  test('the stored configuration is encrypted and comes back whole', () async {
    final store = SecureSystemConfigStore(storage: storage, environment: AppEnvironment.dev);

    await store.write(body);

    final raw = storage.values[SecureSystemConfigStore.keyFor(AppEnvironment.dev)];
    expect(raw, isNotNull);
    expect(raw, startsWith('v1:'));
    expect(raw, isNot(contains('contractVersion')));
    expect(raw, isNot(contains('minAppVersion')));
    expect(await store.read(), body);
  });

  test('a new store of the same environment reads the persisted record', () async {
    await SecureSystemConfigStore(storage: storage, environment: AppEnvironment.dev).write(body);

    final next = SecureSystemConfigStore(storage: storage, environment: AppEnvironment.dev);

    expect(await next.read(), body);
  });

  test('another environment cannot read or overwrite the record', () async {
    final prod = SecureSystemConfigStore(storage: storage, environment: AppEnvironment.prod);
    await prod.write(body);
    final dev = SecureSystemConfigStore(storage: storage, environment: AppEnvironment.dev);

    expect(await dev.read(), isNull);

    await dev.write('{"dev":true}');
    expect(await prod.read(), body);
  });

  test('a tampered record fails instead of decrypting to a payload', () async {
    final store = SecureSystemConfigStore(storage: storage, environment: AppEnvironment.dev);
    await store.write(body);
    final key = SecureSystemConfigStore.keyFor(AppEnvironment.dev);
    final raw = storage.values[key]!;
    storage.values[key] = '${raw.substring(0, raw.length - 4)}AAAA';

    await expectLater(store.read(), throwsA(isA<Object>()));
  });

  test('delete removes the record and read returns null', () async {
    final store = SecureSystemConfigStore(storage: storage, environment: AppEnvironment.dev);
    await store.write(body);

    await store.delete();

    expect(await store.read(), isNull);
    expect(storage.values.containsKey(SecureSystemConfigStore.keyFor(AppEnvironment.dev)), isFalse);
  });
}
