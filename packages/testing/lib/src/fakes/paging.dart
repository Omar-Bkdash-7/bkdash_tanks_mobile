import 'package:bkdash_core/bkdash_core.dart';

/// A page a test builds in one line, with the total defaulting to what is here.
Paged<T> pagedOf<T>(Iterable<T> items, {int? total, int limit = 50, int offset = 0}) {
  final list = List<T>.unmodifiable(items);
  return Paged<T>(items: list, total: total ?? offset + list.length, limit: limit, offset: offset);
}

/// The JSON envelope the list endpoints send, so a repository can be exercised
/// without a server: `{<itemsKey>: […], total, limit, offset}`.
Map<String, Object?> pagedJson({
  String itemsKey = 'items',
  required List<Map<String, Object?>> items,
  int? total,
  int limit = 50,
  int offset = 0,
}) => {itemsKey: items, 'total': total ?? offset + items.length, 'limit': limit, 'offset': offset};

/// A fake list endpoint: it slices [all] by the offset and limit it is asked
/// for, so a paging controller can be driven through "load more" for real.
///
/// It also counts [requests], which is how a test proves a controller did not
/// refetch what it already had.
final class FakePagedSource<T> {
  FakePagedSource(this.all, {this.limit = 20});

  final List<T> all;

  /// The page size this "server" honours.
  final int limit;

  /// How many pages have been served.
  int requests = 0;

  /// The page at [offset]; a short page at the end, like the real router.
  Paged<T> page({int offset = 0}) {
    requests++;
    final start = offset.clamp(0, all.length);
    final end = (start + limit).clamp(start, all.length);
    return Paged<T>(
      items: List<T>.unmodifiable(all.sublist(start, end)),
      total: all.length,
      limit: limit,
      offset: start,
    );
  }

  /// Every page, in order — for a test that wants the whole list.
  List<Paged<T>> allPages() {
    final pages = <Paged<T>>[];
    var offset = 0;
    while (true) {
      final page = this.page(offset: offset);
      pages.add(page);
      if (!page.hasMore || page.isEmpty) return pages;
      offset = page.nextOffset;
    }
  }
}
