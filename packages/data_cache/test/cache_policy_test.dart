import 'package:bkdash_data_cache/bkdash_data_cache.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ReferenceKind', () {
    test('two kinds with the same name are the same kind', () {
      const a = ReferenceKind('items');
      const b = ReferenceKind('items');
      const other = ReferenceKind('accounts');

      expect(a, b);
      expect(a.hashCode, b.hashCode);
      expect(a, isNot(other));
      expect(a.toString(), 'ReferenceKind(items)');
    });

    test('the catalog keeps its own TTL and the rest follow the policy', () {
      const policy = CachePolicy();
      expect(policy.timeToLiveFor(ReferenceKind.catalog), const Duration(minutes: 30));
      expect(policy.timeToLiveFor(ReferenceKind.items), const Duration(minutes: 10));
    });

    test('only the customer list is marked personal in this set', () {
      const kinds = [
        ReferenceKind.items,
        ReferenceKind.categories,
        ReferenceKind.units,
        ReferenceKind.accounts,
        ReferenceKind.priceLists,
        ReferenceKind.customers,
        ReferenceKind.catalog,
      ];

      expect(kinds.where((kind) => kind.containsPersonalData), [ReferenceKind.customers]);
    });
  });

  group('CachePolicy.freshnessOf', () {
    const policy = CachePolicy(
      timeToLive: Duration(minutes: 10),
      staleWindow: Duration(minutes: 5),
    );

    test('is fresh below the TTL', () {
      expect(policy.freshnessOf(ReferenceKind.items, Duration.zero), CacheFreshness.fresh);
      expect(
        policy.freshnessOf(ReferenceKind.items, const Duration(minutes: 9, seconds: 59)),
        CacheFreshness.fresh,
      );
    });

    test('is stale from the TTL until the end of the window', () {
      expect(
        policy.freshnessOf(ReferenceKind.items, const Duration(minutes: 10)),
        CacheFreshness.stale,
      );
      expect(
        policy.freshnessOf(ReferenceKind.items, const Duration(minutes: 14, seconds: 59)),
        CacheFreshness.stale,
      );
    });

    test('is expired once the window is over', () {
      expect(
        policy.freshnessOf(ReferenceKind.items, const Duration(minutes: 15)),
        CacheFreshness.expired,
      );
      expect(
        policy.freshnessOf(ReferenceKind.items, const Duration(days: 1)),
        CacheFreshness.expired,
      );
    });

    test('the kind override wins over the policy default', () {
      // The catalog is 30 minutes plus the policy's 5-minute window.
      expect(
        policy.freshnessOf(ReferenceKind.catalog, const Duration(minutes: 29)),
        CacheFreshness.fresh,
      );
      expect(
        policy.freshnessOf(ReferenceKind.catalog, const Duration(minutes: 34)),
        CacheFreshness.stale,
      );
      expect(
        policy.freshnessOf(ReferenceKind.catalog, const Duration(minutes: 35)),
        CacheFreshness.expired,
      );
    });

    test('a zero stale window makes the TTL the only boundary', () {
      const strict = CachePolicy(staleWindow: Duration.zero);
      expect(
        strict.freshnessOf(ReferenceKind.items, const Duration(minutes: 9)),
        CacheFreshness.fresh,
      );
      expect(
        strict.freshnessOf(ReferenceKind.items, const Duration(minutes: 10)),
        CacheFreshness.expired,
      );
    });
  });
}
