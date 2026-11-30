/// One page of a list endpoint.
///
/// Every `/v1` list answers `{ <items>, total, limit, offset }` (see the
/// contract), so this type is the same shape for the catalogue, orders, users
/// and statements — the repository only names the items key and decodes an item.
final class Paged<T> {
  const Paged({
    required this.items,
    required this.total,
    required this.limit,
    required this.offset,
  });

  /// An empty first page, before anything is loaded.
  const Paged.empty({this.limit = 50}) : items = const [], total = 0, offset = 0;

  /// Reads the envelope the API sends.
  ///
  /// [itemsKey] is the endpoint's own name for the array (`items`, `orders`,
  /// `users`), and [decode] builds one item. A missing or ill-typed envelope is
  /// a [FormatException] naming the field, not a silent empty page.
  static Paged<T> fromJson<T>(
    Map<String, Object?> json, {
    required String itemsKey,
    required T Function(Map<String, Object?> item) decode,
  }) {
    final rawItems = json[itemsKey];
    if (rawItems is! List<Object?>) {
      throw FormatException('$itemsKey must be a list, got ${rawItems.runtimeType}');
    }
    return Paged<T>(
      items: List<T>.unmodifiable(
        rawItems.map((item) {
          if (item is! Map<String, Object?>) {
            throw FormatException('$itemsKey holds a non-object item: ${item.runtimeType}');
          }
          return decode(item);
        }),
      ),
      total: _count(json, 'total'),
      limit: _count(json, 'limit'),
      offset: _count(json, 'offset'),
    );
  }

  final List<T> items;

  /// How many rows match the query on the server, not how many are here.
  final int total;

  /// The page size that was asked for.
  final int limit;

  /// How many rows were skipped.
  final int offset;

  bool get isEmpty => items.isEmpty;

  bool get isNotEmpty => items.isNotEmpty;

  /// How many rows this client already holds, this page included.
  int get loadedCount => offset + items.length;

  /// Whether another page exists.
  ///
  /// `total` is authoritative: a short page is not proof of the end, because a
  /// server may cap `limit` below what was asked.
  bool get hasMore => loadedCount < total;

  /// The offset to request next; only meaningful when [hasMore].
  int get nextOffset => loadedCount;

  /// Appends [next] to this page, keeping the first page's `limit`/`offset`.
  Paged<T> append(Paged<T> next) => Paged<T>(
    items: List<T>.unmodifiable([...items, ...next.items]),
    total: next.total,
    limit: limit,
    offset: offset,
  );

  static int _count(Map<String, Object?> json, String key) {
    final value = json[key];
    if (value is int && value >= 0) return value;
    throw FormatException('$key must be a non-negative integer, got $value');
  }

  @override
  String toString() => 'Paged(${items.length} of $total, offset $offset, limit $limit)';
}
