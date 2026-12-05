import 'package:bkdash_auth/bkdash_auth.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_data_cache/bkdash_data_cache.dart';
import 'package:bkdash_testing/bkdash_testing.dart';
import 'package:cryptography/cryptography.dart';
import 'package:flutter_test/flutter_test.dart';

/// The seam between `auth`'s keystore-backed cipher and `data_cache`'s store.
///
/// Neither package may depend on the other (design/02), so the kit is the one
/// place that sees both ends: the row the cache wrote is the row the cipher
/// cannot read once the key is gone.
void main() {
  const customer = {
    'id': 'c-1',
    'name': 'شركة النور للتجارة',
    'phone': '0912345678',
    'balance': '-1250.00',
  };

  late BkdCacheDatabase database;
  late InMemorySecureStorage storage;
  late CacheKeyStore keys;

  setUp(() {
    database = openBkdCacheInMemory();
    storage = InMemorySecureStorage();
    keys = CacheKeyStore(storage: storage);
  });

  tearDown(() => database.close());

  ReferenceCache cacheOf(String ownerId) => ReferenceCache(
    database: database,
    clock: FixedClock(DateTime.utc(2026, 12, 3, 9)),
    ownerId: ownerId,
    cipher: SecureCacheCipher(keys: keys, ownerId: ownerId),
  );

  test('a personal row on the disk is not the payload', () async {
    final outcome = await cacheOf('user-1').write(ReferenceKind.customers, 'c-1', customer);

    expect(outcome, CacheWriteOutcome.stored);
    final row = await database.select(database.referenceRecords).getSingle();
    expect(row.encrypted, isTrue);
    expect(row.payload, startsWith('v1:'));
    expect(row.payload, isNot(contains('النور')));
    expect(row.payload, isNot(contains('0912345678')));

    final hit = await cacheOf('user-1').read(ReferenceKind.customers, 'c-1');
    expect(hit!.payload['name'], 'شركة النور للتجارة');
  });

  test('a public row is still not encrypted', () async {
    await cacheOf('user-1').write(ReferenceKind.items, 'i-1', {'name': 'إسمنت'});

    final row = await database.select(database.referenceRecords).getSingle();
    expect(row.encrypted, isFalse);
    expect(row.payload, contains('إسمنت'));
  });

  test('the logout wipe deletes the key, so the row cannot be read again', () async {
    final cache = cacheOf('user-1');
    await cache.write(ReferenceKind.customers, 'c-1', customer);
    final row = await database.select(database.referenceRecords).getSingle();

    final removed = await purgeCachedReferences(database, ownerId: 'user-1');
    await SecureCacheCipher(keys: keys, ownerId: 'user-1').discardKey();

    expect(removed, 1);
    expect(await database.select(database.referenceRecords).get(), isEmpty);
    // Even a row the purge missed — this one, kept in memory — is unreadable
    // after the key is gone, which is what "encrypted or absent" means.
    await expectLater(
      SecureCacheCipher(keys: keys, ownerId: 'user-1').decrypt(row.payload),
      throwsA(isA<SecretBoxAuthenticationError>()),
    );
  });
}
