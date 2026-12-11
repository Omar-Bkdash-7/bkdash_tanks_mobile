import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_customer/features/catalogue/data/catalogue_cache.dart';
import 'package:bkdash_customer/features/catalogue/domain/catalog_item.dart';
import 'package:bkdash_data_cache/bkdash_data_cache.dart';
import 'package:flutter_test/flutter_test.dart';

import 'catalogue_fixture.dart';

void main() {
  late BkdCacheDatabase database;
  late FixedClock clock;

  CatalogueCache cacheFor(String ownerId) => CatalogueCache(
    cache: ReferenceCache(database: database, clock: clock, ownerId: ownerId),
  );

  setUp(() {
    database = openBkdCacheInMemory();
    clock = FixedClock(DateTime.utc(2026, 12, 11, 9));
  });

  tearDown(() => database.close());

  test('a written page comes back with its prices still decimal strings', () async {
    final CatalogueCache cache = cacheFor('user-1');
    final CatalogPage page = catalogPage(items: <CatalogItem>[catalogItem()]);

    expect(await cache.write('SYP', page), CacheWriteOutcome.stored);

    final CachedCatalogue? hit = await cache.read('SYP');
    expect(hit, isNotNull);
    expect(hit!.isFresh, isTrue);
    expect(hit.page.total, 3);
    expect(hit.page.items.single.unitPrice.toApiString(), '100.000000');
    expect(hit.fetchedAt, DateTime.utc(2026, 12, 11, 9));
  });

  test('currencies are separate records, so a switch cannot mix prices', () async {
    final CatalogueCache cache = cacheFor('user-1');
    await cache.write('SYP', catalogPage(items: <CatalogItem>[catalogItem()]));
    await cache.write(
      'USD',
      catalogPage(
        items: <CatalogItem>[catalogItem(currency: 'USD', unitPrice: '1.00')],
      ),
    );

    expect((await cache.read('SYP'))!.page.items.single.currency, 'SYP');
    expect((await cache.read('USD'))!.page.items.single.currency, 'USD');
  });

  test('ten minutes is stale and twenty is a miss that deletes the row', () async {
    final CatalogueCache cache = cacheFor('user-1');
    await cache.write('SYP', catalogPage(items: <CatalogItem>[catalogItem()]));

    clock.advance(const Duration(minutes: 10));
    final CachedCatalogue? stale = await cache.read('SYP');
    expect(stale, isNotNull);
    expect(stale!.isStale, isTrue);

    clock.advance(const Duration(minutes: 10));
    expect(await cache.read('SYP'), isNull);
    expect(await database.select(database.referenceRecords).get(), isEmpty);
  });

  test('invalidate drops every currency of the kind', () async {
    final CatalogueCache cache = cacheFor('user-1');
    await cache.write('SYP', catalogPage(items: <CatalogItem>[catalogItem()]));
    await cache.write('USD', catalogPage(items: <CatalogItem>[catalogItem()]));

    expect(await cache.invalidate(), 2);
    expect(await cache.read('SYP'), isNull);
    expect(await cache.read('USD'), isNull);
  });

  test('purge deletes this owner only', () async {
    final CatalogueCache first = cacheFor('user-1');
    final CatalogueCache second = cacheFor('user-2');
    await first.write('SYP', catalogPage(items: <CatalogItem>[catalogItem()]));
    await second.write('SYP', catalogPage(items: <CatalogItem>[catalogItem()]));

    expect(await first.purge(), 1);
    expect(await first.read('SYP'), isNull);
    expect(await second.read('SYP'), isNotNull);
  });
}
