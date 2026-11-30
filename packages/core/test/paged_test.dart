import 'package:bkdash_core/bkdash_core.dart';
import 'package:test/test.dart';

Map<String, Object?> envelope({
  List<Object?> items = const ['a', 'b'],
  int total = 5,
  int limit = 2,
  int offset = 0,
  String key = 'items',
}) => {key: items, 'total': total, 'limit': limit, 'offset': offset};

void main() {
  test('reads the API envelope and decodes every item', () {
    final page = Paged.fromJson<Map<String, Object?>>(
      envelope(
        items: [
          {'orderNo': 'O-1'},
          {'orderNo': 'O-2'},
        ],
        key: 'orders',
      ),
      itemsKey: 'orders',
      decode: (item) => item,
    );

    expect(page.items.map((order) => order['orderNo']), ['O-1', 'O-2']);
    expect(page.total, 5);
    expect(page.limit, 2);
    expect(page.offset, 0);
  });

  test('knows how much is left from total, not from a short page', () {
    final first = Paged.fromJson<String>(
      envelope(
        items: [
          {'x': 'a'},
          {'x': 'b'},
        ],
      ),
      itemsKey: 'items',
      decode: (item) => item['x']! as String,
    );

    expect(first.hasMore, isTrue);
    expect(first.nextOffset, 2);
    expect(first.loadedCount, 2);

    final last = Paged.fromJson<String>(
      envelope(
        items: [
          {'x': 'e'},
        ],
        total: 3,
        offset: 2,
      ),
      itemsKey: 'items',
      decode: (item) => item['x']! as String,
    );
    expect(last.hasMore, isFalse);
  });

  test('a capped limit still means more pages while total says so', () {
    // The server capped the page at 2 even though 100 were asked for.
    const page = Paged(items: ['a', 'b'], total: 10, limit: 100, offset: 0);

    expect(page.hasMore, isTrue);
    expect(page.nextOffset, 2);
  });

  test('append keeps the first page offset and limit and takes the new total', () {
    const first = Paged(items: ['a', 'b'], total: 4, limit: 2, offset: 0);
    const second = Paged(items: ['c', 'd'], total: 4, limit: 2, offset: 2);

    final merged = first.append(second);

    expect(merged.items, ['a', 'b', 'c', 'd']);
    expect(merged.total, 4);
    expect(merged.offset, 0);
    expect(merged.limit, 2);
    expect(merged.hasMore, isFalse);
  });

  test('an empty page is the first page of nothing', () {
    const page = Paged<String>.empty();

    expect(page.items, isEmpty);
    expect(page.isEmpty, isTrue);
    expect(page.isNotEmpty, isFalse);
    expect(page.total, 0);
    expect(page.limit, 50);
    expect(page.hasMore, isFalse);
    expect(page.loadedCount, 0);
  });

  test('names the field when the envelope is wrong', () {
    expect(
      () => Paged.fromJson<String>(
        {'items': 'nope', 'total': 0, 'limit': 1, 'offset': 0},
        itemsKey: 'items',
        decode: (item) => '',
      ),
      throwsA(isA<FormatException>().having((e) => e.message, 'message', contains('items'))),
    );
    expect(
      () => Paged.fromJson<String>(
        {
          'items': [1],
          'total': 0,
          'limit': 1,
          'offset': 0,
        },
        itemsKey: 'items',
        decode: (item) => '',
      ),
      throwsFormatException,
    );
    expect(
      () => Paged.fromJson<String>(
        {'items': <Object?>[], 'limit': 1, 'offset': 0},
        itemsKey: 'items',
        decode: (item) => '',
      ),
      throwsA(isA<FormatException>().having((e) => e.message, 'message', contains('total'))),
    );
    expect(
      () => Paged.fromJson<String>(
        {'items': <Object?>[], 'total': -1, 'limit': 1, 'offset': 0},
        itemsKey: 'items',
        decode: (item) => '',
      ),
      throwsFormatException,
    );
  });

  test('prints a line that is useful in a log', () {
    const page = Paged(items: ['a'], total: 9, limit: 1, offset: 4);

    expect(page.toString(), 'Paged(1 of 9, offset 4, limit 1)');
  });
}
