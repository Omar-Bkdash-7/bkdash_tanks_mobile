import 'package:bkdash_auth/bkdash_auth.dart';
import 'package:cryptography/cryptography.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

void main() {
  const customer = '{"name":"شركة النور للتجارة","phone":"0912345678","balance":"-1250.00"}';

  late MemorySecureStorage storage;
  late CacheKeyStore keys;
  late SecureCacheCipher cipher;

  setUp(() {
    storage = MemorySecureStorage();
    keys = CacheKeyStore(storage: storage);
    cipher = SecureCacheCipher(keys: keys, ownerId: 'user-1');
  });

  test('the stored text is not the payload, and comes back whole', () async {
    final stored = await cipher.encrypt(customer);

    expect(stored, startsWith('v1:'));
    expect(stored, isNot(contains('النور')));
    expect(stored, isNot(contains('0912345678')));
    expect(stored, isNot(contains('1250')));
    expect(await cipher.decrypt(stored), customer);
  });

  test('the next cipher of the same user reads the row: the key is one value', () async {
    final stored = await cipher.encrypt(customer);

    final next = SecureCacheCipher(
      keys: CacheKeyStore(storage: storage),
      ownerId: 'user-1',
    );

    expect(await next.decrypt(stored), customer);
  });

  test('another user\'s key cannot open the row', () async {
    final stored = await cipher.encrypt(customer);

    final other = SecureCacheCipher(keys: keys, ownerId: 'user-2');

    await expectLater(other.decrypt(stored), throwsA(isA<SecretBoxAuthenticationError>()));
  });

  test('the key is created once, not on every write', () async {
    await cipher.encrypt(customer);
    await cipher.encrypt('{"name":"another"}');

    expect(storage.values.keys.where((key) => key.startsWith('bkdash.cache.key.')), hasLength(1));
  });

  test('a row with no format marker is refused, not guessed at', () async {
    await expectLater(
      cipher.decrypt('{"name":"شركة النور للتجارة"}'),
      throwsA(isA<FormatException>()),
    );
  });

  test('a truncated row fails as a MAC, never as half a payload', () async {
    final stored = await cipher.encrypt(customer);

    await expectLater(
      cipher.decrypt(stored.substring(0, stored.length - 4)),
      throwsA(isA<SecretBoxAuthenticationError>()),
    );
  });

  test('logout deletes the key, and the row stays unreadable', () async {
    final stored = await cipher.encrypt(customer);

    await cipher.discardKey();

    expect(storage.values.keys.where((key) => key.contains('user-1')), isEmpty);

    // A cipher built after the logout creates a new key, so the row the purge
    // may have missed cannot be opened by the next account of this device.
    final next = SecureCacheCipher(keys: keys, ownerId: 'user-1');
    await expectLater(next.decrypt(stored), throwsA(isA<SecretBoxAuthenticationError>()));
  });
}
