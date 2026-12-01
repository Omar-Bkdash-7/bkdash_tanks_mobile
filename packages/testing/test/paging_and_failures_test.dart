import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_testing/bkdash_testing.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('pagedOf', () {
    test('defaults the total to what the page holds', () {
      final page = pagedOf([1, 2, 3]);

      expect(page.total, 3);
      expect(page.hasMore, isFalse);
      expect(page.limit, 50);
      expect(page.offset, 0);
    });

    test('keeps an explicit total, so "more to load" is expressible', () {
      final page = pagedOf([1, 2], total: 10, limit: 2, offset: 2);

      expect(page.total, 10);
      expect(page.hasMore, isTrue);
      expect(page.nextOffset, 4);
    });

    test('the items are unmodifiable, like a decoded page', () {
      final page = pagedOf([1]);

      expect(() => page.items.add(2), throwsUnsupportedError);
    });
  });

  group('pagedJson', () {
    test('has the contract envelope', () {
      final json = pagedJson(
        items: [
          {'id': 'a'},
        ],
        limit: 1,
      );

      expect(json.keys, containsAll(['items', 'total', 'limit', 'offset']));
      expect(json['total'], 1);
      expect(json['limit'], 1);
      expect(json['offset'], 0);
    });

    test('names the items key the endpoint uses', () {
      final json = pagedJson(
        itemsKey: 'orders',
        items: [
          {'orderNo': 'O-1'},
          {'orderNo': 'O-2'},
        ],
      );

      expect(json['orders'], hasLength(2));
      expect(json.containsKey('items'), isFalse);
      expect(pagedJson(itemsKey: 'orders', items: [])['total'], 0);
    });
  });

  group('FakePagedSource', () {
    test('serves the pages a controller asks for, counting the requests', () {
      final source = FakePagedSource(List<int>.generate(25, (i) => i), limit: 10);

      final first = source.page();
      expect(first.items, [0, 1, 2, 3, 4, 5, 6, 7, 8, 9]);
      expect(first.total, 25);
      expect(first.hasMore, isTrue);

      final second = source.page(offset: first.nextOffset);
      expect(second.items, [10, 11, 12, 13, 14, 15, 16, 17, 18, 19]);
      expect(second.hasMore, isTrue);

      final third = source.page(offset: second.nextOffset);
      expect(third.items, [20, 21, 22, 23, 24]);
      expect(third.hasMore, isFalse);
      expect(third.items.length, lessThan(source.limit), reason: 'a short last page');

      expect(source.requests, 3);
    });

    test('clamps an offset past the end instead of throwing', () {
      final source = FakePagedSource([1, 2, 3], limit: 2);

      final page = source.page(offset: 99);

      expect(page.items, isEmpty);
      expect(page.offset, 3);
      expect(page.hasMore, isFalse);
    });

    test('allPages walks to the end and stops', () {
      final source = FakePagedSource(List<int>.generate(7, (i) => i), limit: 3);

      final pages = source.allPages();

      expect(pages.map((p) => p.items.length), [3, 3, 1]);
      expect(pages.expand((p) => p.items), [0, 1, 2, 3, 4, 5, 6]);
      expect(source.requests, 3);
    });

    test('an empty source is one empty page', () {
      final pages = FakePagedSource<int>([], limit: 10).allPages();

      expect(pages, hasLength(1));
      expect(pages.single.isEmpty, isTrue);
    });
  });

  group('failures', () {
    test('there is one of every kind, and they are distinct', () {
      expect(sampleFailures, hasLength(12));
      expect(
        {for (final failure in sampleFailures) failure.runtimeType},
        hasLength(11),
        reason: 'ConflictFailure appears twice, once per reason',
      );
      expect(
        sampleFailures.map((failure) => failure.code).toSet(),
        hasLength(12),
        reason: 'every sample has its own code',
      );
    });

    test('the samples cover the taxonomy, so a screen test can walk it', () {
      final kinds = {for (final failure in sampleFailures) failure.runtimeType};
      for (final type in [
        NetworkFailure,
        TimeoutFailure,
        UnauthorizedFailure,
        ForbiddenFailure,
        NotFoundFailure,
        ConflictFailure,
        ValidationFailure,
        BusinessFailure,
        RateLimitedFailure,
        ServerFailure,
        UnknownFailure,
      ]) {
        expect(kinds, contains(type));
      }
    });

    test('the supported ones carry a support code', () {
      expect(sampleFailuresWithSupport, hasLength(3));
      for (final failure in sampleFailuresWithSupport) {
        expect(failure.correlationId, isNotNull);
      }
    });

    test('the error envelope is the contract shape', () {
      final envelope = errorEnvelope(code: 'insufficient_stock');

      expect(envelope.keys, containsAll(['code', 'message', 'correlationId']));
      expect(envelope['code'], 'insufficient_stock');
      expect(envelope['correlationId'], isNotEmpty);
      expect(envelope['status'], 422);
      expect(errorEnvelope(code: 'x', details: {'field': 'y'})['details'], {'field': 'y'});
      expect(errorEnvelope(code: 'x').containsKey('details'), isFalse);
    });
  });
}
