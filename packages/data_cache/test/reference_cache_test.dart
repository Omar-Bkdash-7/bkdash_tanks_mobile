import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_data_cache/bkdash_data_cache.dart';
import 'package:flutter_test/flutter_test.dart';

/// A cipher a test can read back: reversed text behind a marker.
///
/// The point is not cryptography — it is that the bytes on disk are not the
/// bytes of the record, and that a second cache reads the same row correctly.
final class ReversingCipher implements CacheCipher {
  const ReversingCipher();

  @override
  Future<String> encrypt(String plainText) async => 'enc:${plainText.split('').reversed.join()}';

  @override
  Future<String> decrypt(String cipherText) async {
    if (!cipherText.startsWith('enc:')) {
      throw const FormatException('not a row this cipher wrote');
    }
    return cipherText.substring(4).split('').reversed.join();
  }

  @override
  Future<void> discardKey() async {}
}

/// A customer record with Arabic text and a decimal-string amount.
const customer = {
  'id': 'c-1',
  'name': 'شركة النور للتجارة',
  'phone': '0912345678',
  'balance': '-1250.00',
};

void main() {
  late BkdCacheDatabase database;
  late FixedClock clock;

  ReferenceCache cacheFor(
    String ownerId, {
    CachePolicy policy = const CachePolicy(),
    CacheCipher? cipher,
  }) => ReferenceCache(
    database: database,
    clock: clock,
    ownerId: ownerId,
    policy: policy,
    cipher: cipher,
  );

  setUp(() {
    database = openBkdCacheInMemory();
    clock = FixedClock(DateTime.utc(2026, 12, 2, 9));
  });

  tearDown(() => database.close());

  group('read and write', () {
    test('a stored record comes back with the money still a string', () async {
      final cache = cacheFor('user-1');

      final outcome = await cache.write(ReferenceKind.items, 'i-1', {
        'id': 'i-1',
        'price': '12500.00',
        'name': 'إسمنت 50 كغ',
      }, etag: 'W/"7"');

      expect(outcome, CacheWriteOutcome.stored);
      final hit = await cache.read(ReferenceKind.items, 'i-1');
      expect(hit, isNotNull);
      expect(hit!.payload, {'id': 'i-1', 'price': '12500.00', 'name': 'إسمنت 50 كغ'});
      expect(hit.payload['price'], isA<String>());
      expect(hit.freshness, CacheFreshness.fresh);
      expect(hit.isStale, isFalse);
      expect(hit.etag, 'W/"7"');
      expect(hit.fetchedAt, DateTime.utc(2026, 12, 2, 9));
    });

    test('an unknown record is a miss, not an empty record', () async {
      expect(await cacheFor('user-1').read(ReferenceKind.items, 'nope'), isNull);
    });

    test('a second write replaces the record instead of duplicating it', () async {
      final cache = cacheFor('user-1');

      await cache.write(ReferenceKind.items, 'i-1', {'price': '10.00'});
      clock.advance(const Duration(minutes: 1));
      await cache.write(ReferenceKind.items, 'i-1', {'price': '12.00'});

      final hit = await cache.read(ReferenceKind.items, 'i-1');
      expect(hit!.payload, {'price': '12.00'});
      expect(hit.fetchedAt, DateTime.utc(2026, 12, 2, 9, 1));
      expect(await database.select(database.referenceRecords).get(), hasLength(1));
    });

    test('a row that is not a JSON object fails here, not on a screen', () async {
      // A payload is JSON by contract; if a bad write ever lands, the failure
      // names the record instead of surfacing as a cast error in a widget.
      await database
          .into(database.referenceRecords)
          .insert(
            ReferenceRecordsCompanion.insert(
              ownerId: 'user-1',
              kind: ReferenceKind.items.name,
              recordId: 'bad',
              payload: '[]',
              byteSize: 2,
              fetchedAt: DateTime.utc(2026, 12, 2, 9),
              lastUsedAt: DateTime.utc(2026, 12, 2, 9),
            ),
          );

      await expectLater(
        cacheFor('user-1').read(ReferenceKind.items, 'bad'),
        throwsA(
          isA<FormatException>().having((error) => error.message, 'message', contains('items/bad')),
        ),
      );
    });

    test('the same id under two kinds is two records', () async {
      final cache = cacheFor('user-1');

      await cache.write(ReferenceKind.items, 'shared', {'kind': 'item'});
      await cache.write(ReferenceKind.accounts, 'shared', {'kind': 'account'});

      expect((await cache.read(ReferenceKind.items, 'shared'))!.payload['kind'], 'item');
      expect((await cache.read(ReferenceKind.accounts, 'shared'))!.payload['kind'], 'account');
    });
  });

  group('freshness', () {
    test('a record past its TTL is served stale, and says so', () async {
      final cache = cacheFor('user-1');
      await cache.write(ReferenceKind.items, 'i-1', {'id': 'i-1'});

      clock.advance(const Duration(minutes: 10));

      final hit = await cache.read(ReferenceKind.items, 'i-1');
      expect(hit, isNotNull);
      expect(hit!.freshness, CacheFreshness.stale);
      expect(hit.isStale, isTrue);
    });

    test('a record past the window is gone, and the row is deleted', () async {
      final cache = cacheFor('user-1');
      await cache.write(ReferenceKind.items, 'i-1', {'id': 'i-1'});

      clock.advance(const Duration(minutes: 20));

      expect(await cache.read(ReferenceKind.items, 'i-1'), isNull);
      expect(await database.select(database.referenceRecords).get(), isEmpty);
    });

    test('a read does not make an old record fresh again', () async {
      final cache = cacheFor('user-1');
      await cache.write(ReferenceKind.items, 'i-1', {'id': 'i-1'});

      clock.advance(const Duration(minutes: 9));
      expect((await cache.read(ReferenceKind.items, 'i-1'))!.freshness, CacheFreshness.fresh);

      clock.advance(const Duration(minutes: 2));
      // 11 minutes since the server answered, even though the row was read a
      // minute ago: freshness is measured from the fetch, not from the read.
      expect((await cache.read(ReferenceKind.items, 'i-1'))!.freshness, CacheFreshness.stale);
    });
  });

  group('namespaces', () {
    test('one user never reads another user\'s record', () async {
      await cacheFor('user-1').write(ReferenceKind.items, 'i-1', {'owner': 'user-1'});

      expect(await cacheFor('user-2').read(ReferenceKind.items, 'i-1'), isNull);
    });

    test('purge on logout deletes one user and leaves the other', () async {
      final first = cacheFor('user-1');
      final second = cacheFor('user-2');
      await first.write(ReferenceKind.items, 'i-1', {'owner': 'user-1'});
      await cacheFor(
        'user-1',
        cipher: const ReversingCipher(),
      ).write(ReferenceKind.customers, 'c-1', customer);
      await second.write(ReferenceKind.items, 'i-1', {'owner': 'user-2'});

      final removed = await purgeCachedReferences(database, ownerId: 'user-1');

      expect(removed, 2);
      expect(await first.read(ReferenceKind.items, 'i-1'), isNull);
      expect(await second.read(ReferenceKind.items, 'i-1'), isNotNull);
    });
  });

  group('invalidation', () {
    test('one record of a kind can be dropped on its own', () async {
      final cache = cacheFor('user-1');
      await cache.write(ReferenceKind.items, 'i-1', {'id': 'i-1'});
      await cache.write(ReferenceKind.items, 'i-2', {'id': 'i-2'});

      expect(await cache.invalidate(ReferenceKind.items, recordId: 'i-1'), 1);
      expect(await cache.read(ReferenceKind.items, 'i-1'), isNull);
      expect(await cache.read(ReferenceKind.items, 'i-2'), isNotNull);
    });

    test('a whole kind can be dropped, and only that kind', () async {
      final cache = cacheFor('user-1');
      await cache.write(ReferenceKind.items, 'i-1', {'id': 'i-1'});
      await cache.write(ReferenceKind.items, 'i-2', {'id': 'i-2'});
      await cache.write(ReferenceKind.categories, 'c-1', {'id': 'c-1'});

      expect(await cache.invalidate(ReferenceKind.items), 2);
      expect(await cache.read(ReferenceKind.items, 'i-2'), isNull);
      expect(await cache.read(ReferenceKind.categories, 'c-1'), isNotNull);
    });

    test('invalidating an absent kind is zero, not an error', () async {
      expect(await cacheFor('user-1').invalidate(ReferenceKind.units), 0);
    });
  });

  group('last-used refresh', () {
    // Longer than the default stale window so the row survives the wait.
    const longLived = ReferenceKind('long-lived', timeToLive: Duration(days: 1));

    test('a hit within the refresh interval does not write lastUsedAt', () async {
      final cache = cacheFor('user-1');
      await cache.write(longLived, 'r-1', {'id': 'r-1'});
      final before = (await database.select(database.referenceRecords).getSingle()).lastUsedAt;

      clock.advance(const Duration(minutes: 30));
      expect((await cache.read(longLived, 'r-1'))!.freshness, CacheFreshness.fresh);

      final after = (await database.select(database.referenceRecords).getSingle()).lastUsedAt;
      expect(after.toUtc(), before.toUtc());
    });

    test('a hit past the refresh interval moves lastUsedAt forward', () async {
      final cache = cacheFor('user-1');
      await cache.write(longLived, 'r-1', {'id': 'r-1'});

      clock.advance(const Duration(hours: 1, seconds: 1));
      expect((await cache.read(longLived, 'r-1'))!.freshness, CacheFreshness.fresh);

      final after = await database.select(database.referenceRecords).getSingle();
      expect(after.lastUsedAt.toUtc(), clock.now().toUtc());
    });
  });

  group('size cap', () {
    test('the least recently read record goes first', () async {
      final cache = cacheFor(
        'user-1',
        // Every read refreshes the stamp, so the eviction order is the exact
        // access order this test is about.
        policy: const CachePolicy(
          maxBytesPerOwner: 250,
          maxBytesPerEntry: 1000,
          lastUsedRefreshInterval: Duration.zero,
        ),
      );
      final payload = {'pad': 'a' * 80};

      await cache.write(ReferenceKind.items, 'old', {'id': 'old', ...payload});
      clock.advance(const Duration(seconds: 1));
      await cache.write(ReferenceKind.items, 'middle', {'id': 'middle', ...payload});

      // Reading the oldest moves it ahead of 'middle' in the eviction order.
      clock.advance(const Duration(seconds: 1));
      await cache.read(ReferenceKind.items, 'old');

      clock.advance(const Duration(seconds: 1));
      await cache.write(ReferenceKind.items, 'new', {'id': 'new', ...payload});

      expect(await cache.read(ReferenceKind.items, 'old'), isNotNull);
      expect(await cache.read(ReferenceKind.items, 'middle'), isNull);
      expect(await cache.read(ReferenceKind.items, 'new'), isNotNull);
      expect(await database.select(database.referenceRecords).get(), hasLength(2));
    });

    test('one write evicts every row needed to get back under the cap', () async {
      final cache = cacheFor(
        'user-1',
        policy: const CachePolicy(maxBytesPerOwner: 260, maxBytesPerEntry: 1000),
      );
      final payload = {'pad': 'a' * 80};
      for (final id in ['a', 'b', 'c']) {
        await cache.write(ReferenceKind.items, id, {'id': id, ...payload});
        clock.advance(const Duration(seconds: 1));
      }

      await cache.write(ReferenceKind.items, 'd', {'id': 'd', ...payload});

      final rows = await database.select(database.referenceRecords).get();
      final total = rows.fold<int>(0, (sum, row) => sum + row.byteSize);
      expect(total, lessThanOrEqualTo(260));
      expect(rows.map((row) => row.recordId), contains('d'));
      expect(rows.length, lessThan(4));
    });

    test('a large eviction batches deletes and keeps the newest rows', () async {
      final base = clock.now().toUtc();
      final all = <ReferenceRecordsCompanion>[
        for (var i = 0; i < 430; i++)
          ReferenceRecordsCompanion.insert(
            ownerId: 'user-1',
            kind: ReferenceKind.items.name,
            recordId: 'r-$i',
            payload: '{"id":"r-$i"}',
            byteSize: '{"id":"r-$i"}'.length,
            fetchedAt: base,
            lastUsedAt: base.add(Duration(seconds: i)),
          ),
      ];
      await database.batch((batch) => batch.insertAll(database.referenceRecords, all));

      final cache = cacheFor(
        'user-1',
        policy: const CachePolicy(maxBytesPerOwner: 60, maxBytesPerEntry: 1000),
      );
      final evicted = await cache.enforceSizeCap();

      expect(evicted, greaterThan(400));
      final rows = await database.select(database.referenceRecords).get();
      final total = rows.fold<int>(0, (sum, row) => sum + row.byteSize);
      expect(total, lessThanOrEqualTo(60));
      expect(rows.length, 430 - evicted);
      final remaining = rows.map((row) => row.recordId).toSet();
      expect(remaining, contains('r-429'));
      expect(remaining, isNot(contains('r-0')));
    });

    test('a write larger than the entry cap is refused, not truncated', () async {
      final cache = cacheFor(
        'user-1',
        policy: const CachePolicy(maxBytesPerEntry: 100, maxBytesPerOwner: 10 * 1000),
      );

      final outcome = await cache.write(ReferenceKind.items, 'big', {'pad': 'a' * 200});

      expect(outcome, CacheWriteOutcome.skippedOversized);
      expect(await cache.read(ReferenceKind.items, 'big'), isNull);
    });

    test('the cap is per user, so one account cannot evict another', () async {
      const policy = CachePolicy(maxBytesPerOwner: 300, maxBytesPerEntry: 1000);
      final first = cacheFor('user-1', policy: policy);
      final second = cacheFor('user-2', policy: policy);
      final payload = {'pad': 'a' * 80};

      for (final id in ['a', 'b', 'c']) {
        await first.write(ReferenceKind.items, id, {'id': id, ...payload});
        clock.advance(const Duration(seconds: 1));
      }
      await second.write(ReferenceKind.items, 'x', {'id': 'x', ...payload});

      expect(await second.read(ReferenceKind.items, 'x'), isNotNull);
      expect(await database.select(database.referenceRecords).get(), isNot(isEmpty));
    });
  });

  group('personal data', () {
    test('without a cipher the record is refused and nothing is written', () async {
      final cache = cacheFor('user-1');

      final outcome = await cache.write(ReferenceKind.customers, 'c-1', customer);

      expect(outcome, CacheWriteOutcome.skippedPersonalData);
      expect(await cache.read(ReferenceKind.customers, 'c-1'), isNull);
      expect(await database.select(database.referenceRecords).get(), isEmpty);
    });

    test('with a cipher the bytes on disk are not the payload', () async {
      final cache = cacheFor('user-1', cipher: const ReversingCipher());

      expect(
        await cache.write(ReferenceKind.customers, 'c-1', customer, etag: 'W/"9"'),
        CacheWriteOutcome.stored,
      );

      final row = await database.select(database.referenceRecords).getSingle();
      expect(row.encrypted, isTrue);
      expect(row.payload, startsWith('enc:'));
      expect(row.payload, isNot(contains('النور')));
      expect(row.etag, 'W/"9"');

      final hit = await cache.read(ReferenceKind.customers, 'c-1');
      expect(hit!.payload['name'], 'شركة النور للتجارة');
      expect(hit.payload['balance'], '-1250.00');
    });

    test('an encrypted row read without the cipher fails loudly', () async {
      await cacheFor(
        'user-1',
        cipher: const ReversingCipher(),
      ).write(ReferenceKind.customers, 'c-1', customer);

      await expectLater(cacheFor('user-1').read(ReferenceKind.customers, 'c-1'), throwsStateError);
    });

    test('a public kind is stored in clear even when a cipher exists', () async {
      final cache = cacheFor('user-1', cipher: const ReversingCipher());

      await cache.write(ReferenceKind.items, 'i-1', {'name': 'إسمنت'});

      final row = await database.select(database.referenceRecords).getSingle();
      expect(row.encrypted, isFalse);
      expect(row.payload, contains('إسمنت'));
    });
  });
}
