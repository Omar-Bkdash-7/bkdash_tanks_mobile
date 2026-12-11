import 'dart:async';

import 'package:bkdash_api_client/bkdash_api_client.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_customer/app/providers.dart';
import 'package:bkdash_customer/features/catalogue/application/catalogue_controller.dart';
import 'package:bkdash_customer/features/catalogue/application/catalogue_providers.dart';
import 'package:bkdash_customer/features/catalogue/data/catalog_repository.dart';
import 'package:bkdash_customer/features/catalogue/data/catalogue_cache.dart';
import 'package:bkdash_customer/features/catalogue/domain/catalog_item.dart';
import 'package:bkdash_data_cache/bkdash_data_cache.dart';
import 'package:bkdash_testing/bkdash_testing.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'catalogue_fixture.dart';

void main() {
  late BkdCacheDatabase database;
  late FixedClock clock;

  setUp(() {
    database = openBkdCacheInMemory();
    clock = FixedClock(DateTime.utc(2026, 12, 11, 9));
  });

  tearDown(() => database.close());

  CatalogueCache cacheFor(String ownerId) => CatalogueCache(
    cache: ReferenceCache(database: database, clock: clock, ownerId: ownerId),
  );

  /// Waits for [condition], letting the cache's real database work finish.
  ///
  /// The cache runs on drift's event loop, so `pumpEventQueue` alone can return
  /// before a query resolves; polling with a small real delay keeps the tests
  /// deterministic without asserting on an implementation detail.
  Future<void> waitFor(bool Function() condition, {required String reason}) async {
    final Stopwatch watch = Stopwatch()..start();
    while (!condition()) {
      if (watch.elapsed > const Duration(seconds: 5)) {
        fail('timed out waiting for $reason');
      }
      await Future<void>.delayed(const Duration(milliseconds: 5));
    }
  }

  ProviderContainer containerFor(DioResponder responder, {CatalogueCache? cache}) {
    final Dio dio = Dio(BaseOptions(baseUrl: 'https://api.test'))
      ..httpClientAdapter = MockDioAdapter(responder);
    final container = ProviderContainer(
      overrides: <Override>[
        catalogRepositoryProvider.overrideWithValue(CatalogRepository(MeClient(dio))),
        catalogueEffectiveCurrencyProvider.overrideWithValue('SYP'),
        catalogueCacheProvider.overrideWith((ref) async => cache),
        clockProvider.overrideWithValue(clock),
        loggerProvider.overrideWithValue(const NoopLogger()),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  test('loads the first page and keeps the price-list metadata', () async {
    final container = containerFor((request) async {
      expect(request.path, '/v1/me/catalog');
      expect(request.queryParameters['currency'], 'SYP');
      expect(request.queryParameters['limit'], 100);
      expect(request.queryParameters['offset'], 0);
      return jsonResponse(
        catalogPageJson(catalogPage(items: <CatalogItem>[catalogItem()], total: 1)),
      );
    });

    expect(container.read(catalogueControllerProvider).loadingFirstPage, isTrue);
    await waitFor(
      () => !container.read(catalogueControllerProvider).loadingFirstPage,
      reason: 'the first page to settle',
    );

    final CatalogueState state = container.read(catalogueControllerProvider);
    expect(state.loadingFirstPage, isFalse);
    expect(state.items.single.sku, 'CEM-50');
    expect(state.total, 1);
    expect(state.priceListCode, 'WHOLESALE-1');
    expect(state.fromCache, isFalse);
    expect(state.updatedAt, clock.now());
  });

  test('a fresh cache answers without a request', () async {
    final CatalogueCache cache = cacheFor('user-1');
    await cache.write('SYP', catalogPage(items: <CatalogItem>[catalogItem()], total: 1));
    var calls = 0;
    final container = containerFor((request) async {
      calls++;
      return jsonResponse(<String, Object?>{'code': 'internal_error'}, statusCode: 500);
    }, cache: cache);

    await waitFor(
      () => !container.read(catalogueControllerProvider).loadingFirstPage,
      reason: 'the cached page to be read',
    );

    final CatalogueState state = container.read(catalogueControllerProvider);
    expect(calls, 0);
    expect(state.fromCache, isTrue);
    expect(state.items.single.sku, 'CEM-50');
    expect(state.updatedAt, clock.now());
  });

  test('a stale cache is shown and revalidated behind it', () async {
    final CatalogueCache cache = cacheFor('user-1');
    await cache.write('SYP', catalogPage(items: <CatalogItem>[catalogItem()], total: 1));
    clock.advance(const Duration(minutes: 10));

    final CatalogItem fresh = catalogItem(name: 'Cement 50 kg (new price)', unitPrice: '110.00');
    var calls = 0;
    final container = containerFor((request) async {
      calls++;
      return jsonResponse(catalogPageJson(catalogPage(items: <CatalogItem>[fresh], total: 1)));
    }, cache: cache);

    await waitFor(() {
      final CatalogueState state = container.read(catalogueControllerProvider);
      return !state.loadingFirstPage && !state.refreshing;
    }, reason: 'the stale page and its revalidation');

    final CatalogueState state = container.read(catalogueControllerProvider);
    expect(calls, 1);
    expect(state.items.single.name, 'Cement 50 kg (new price)');
    expect(state.fromCache, isFalse);
  });

  test('loadMore appends, de-duplicates and keeps the total', () async {
    final CatalogItem first = catalogItem(id: 'a', sku: 'A');
    final CatalogItem repeated = catalogItem(id: 'b', sku: 'B');
    final CatalogItem last = catalogItem(id: 'c', sku: 'C');
    final container = containerFor((request) async {
      final int offset = int.parse('${request.queryParameters['offset']}');
      final List<CatalogItem> items = offset == 0
          ? <CatalogItem>[first, repeated]
          : <CatalogItem>[repeated, last];
      return jsonResponse(catalogPageJson(catalogPage(items: items, total: 3, offset: offset)));
    });

    await waitFor(
      () => container.read(catalogueControllerProvider).items.length == 2,
      reason: 'the first page rows',
    );
    expect(container.read(catalogueControllerProvider).items, hasLength(2));

    await container.read(catalogueControllerProvider.notifier).loadMore();

    final CatalogueState state = container.read(catalogueControllerProvider);
    expect(state.items.map((item) => item.id), <String>['a', 'b', 'c']);
    expect(state.total, 3);
    expect(state.loadingMore, isFalse);
  });

  test('a failed first page is state, not an unhandled exception', () async {
    final container = containerFor(
      (request) async => jsonResponse(<String, Object?>{'code': 'internal_error'}, statusCode: 500),
    );

    await waitFor(
      () => !container.read(catalogueControllerProvider).loadingFirstPage,
      reason: 'the failed first page to settle',
    );

    final CatalogueState state = container.read(catalogueControllerProvider);
    expect(state.firstPageFailure, isA<AppFailure>());
    expect(state.loadingFirstPage, isFalse);
    expect(state.items, isEmpty);
  });

  test('a new search cancels the request it replaced', () async {
    final Completer<ResponseBody> first = Completer<ResponseBody>();
    final List<RequestOptions> requests = <RequestOptions>[];
    final container = containerFor((request) {
      requests.add(request);
      if (requests.length == 1) return first.future;
      return jsonResponse(catalogPageJson(catalogPage(items: <CatalogItem>[], total: 0)));
    });

    container.read(catalogueControllerProvider);
    await waitFor(() => requests.isNotEmpty, reason: 'the first request');
    expect(requests, hasLength(1));

    container.read(catalogueSearchProvider.notifier).set('cement');
    // Without a screen listening, reading the controller is what applies the
    // search dependency and starts the replacement request.
    container.read(catalogueControllerProvider);
    await waitFor(() => requests.length == 2, reason: 'the replacement request');

    expect(requests.first.cancelToken?.isCancelled, isTrue);
    expect(requests, hasLength(2));
    first.complete(jsonResponse(catalogPageJson(catalogPage(items: <CatalogItem>[], total: 0))));
    await waitFor(
      () => !container.read(catalogueControllerProvider).loadingFirstPage,
      reason: 'the replaced answer to be ignored',
    );

    final CatalogueState state = container.read(catalogueControllerProvider);
    expect(state.search, 'cement');
    expect(state.items, isEmpty);
  });
}
