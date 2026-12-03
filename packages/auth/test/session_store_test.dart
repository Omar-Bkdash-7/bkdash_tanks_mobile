import 'package:bkdash_auth/bkdash_auth.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

void main() {
  final expiresAt = DateTime.utc(2026, 12, 3, 9, 15);

  test('the record round-trips, claims and pair together', () async {
    final storage = MemorySecureStorage();
    final store = SecureSessionStore(storage: storage, environment: AppEnvironment.dev);
    final session = sessionAt(expiresAt);

    await store.write(session);
    final read = await store.read();

    expect(read, isNotNull);
    expect(read!.userId, 'user-1');
    expect(read.role, Role.staff);
    expect(read.sid, 'sid-1');
    expect(read.accessExpiresAt, expiresAt);
    expect(read.tokens.refreshToken, 'refresh-1');
  });

  test('one record, not one key per field', () async {
    final storage = MemorySecureStorage();
    final store = SecureSessionStore(storage: storage, environment: AppEnvironment.dev);

    await store.write(sessionAt(expiresAt));

    expect(storage.writes, ['bkdash.session.dev']);
  });

  test('the environment is part of the key: staging never reads prod', () async {
    final storage = MemorySecureStorage();
    final dev = SecureSessionStore(storage: storage, environment: AppEnvironment.dev);
    final staging = SecureSessionStore(storage: storage, environment: AppEnvironment.staging);

    await dev.write(sessionAt(expiresAt));

    expect(await staging.read(), isNull);
  });

  test('a record this build cannot read is dropped, not blocking login', () async {
    final storage = MemorySecureStorage()
      ..values['bkdash.session.dev'] = '{"version":99,"claims":{},"tokens":{}}';
    final store = SecureSessionStore(storage: storage, environment: AppEnvironment.dev);

    expect(await store.read(), isNull);
    expect(storage.values, isEmpty);
  });

  test('clear removes the record, and reading it is a signed-out app', () async {
    final storage = MemorySecureStorage();
    final store = SecureSessionStore(storage: storage, environment: AppEnvironment.dev);
    await store.write(sessionAt(expiresAt));

    await store.clear();

    expect(await store.read(), isNull);
    expect(storage.values, isEmpty);
  });
}
