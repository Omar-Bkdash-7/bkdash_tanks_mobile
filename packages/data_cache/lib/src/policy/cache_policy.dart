/// How old a cached record may be before the app stops trusting it.
enum CacheFreshness {
  /// Younger than the kind's TTL: show it, do not ask the server.
  fresh,

  /// Past its TTL but inside the stale window: show it immediately and refresh
  /// in the background (stale-while-revalidate). A screen that shows it must say
  /// when it was fetched.
  stale,

  /// Past the stale window: a miss. The caller shows its loading state.
  expired,
}

/// A type of reference data, with the two facts the cache needs about it.
///
/// Kinds are values, not an enum, so a feature can add one without editing this
/// package — but two kinds with the same [name] are the same kind, which is what
/// keeps the stored rows and the callers in agreement.
final class ReferenceKind {
  const ReferenceKind(this.name, {this.timeToLive, this.containsPersonalData = false});

  /// The value stored in the `kind` column. Never change it for a shipped kind:
  /// the rows under the old name become unreachable but stay on disk.
  final String name;

  /// Overrides [CachePolicy.timeToLive] for this kind.
  final Duration? timeToLive;

  /// ADR-005: personal data is encrypted or not cached at all. A kind that
  /// carries it is only stored when a cipher (`core`'s `CacheCipher`) is
  /// configured.
  final bool containsPersonalData;

  /// Items, categories, units, accounts and price lists change slowly.
  static const items = ReferenceKind('items');
  static const categories = ReferenceKind('categories');
  static const units = ReferenceKind('units');
  static const accounts = ReferenceKind('accounts');
  static const priceLists = ReferenceKind('price-lists');

  /// The staff customer list carries names and phone numbers, so it is personal
  /// data and needs a cipher to be cached.
  static const customers = ReferenceKind('customers', containsPersonalData: true);

  /// The public catalog is what a customer may browse offline; the server sends
  /// prices as decimal strings. It follows the policy's ten-minute default: a
  /// price list can change during a working day, and C2.3 shows the fetch stamp
  /// whenever a stale page is on screen.
  static const catalog = ReferenceKind('catalog');

  @override
  bool operator ==(Object other) => other is ReferenceKind && other.name == name;

  @override
  int get hashCode => name.hashCode;

  @override
  String toString() => 'ReferenceKind($name)';
}

/// The TTL and size rules of the cache, in one place instead of per call site.
final class CachePolicy {
  /// Every duration is expected to be positive and every cap non-zero; the
  /// cache refuses a write larger than [maxBytesPerEntry] and evicts past
  /// [maxBytesPerOwner], so a zero there is a configuration bug rather than a
  /// valid mode. The defaults are those of design/07.
  /// [lastUsedRefreshInterval] is the exception: zero means refresh on every
  /// read, which tests use for an exact LRU order.
  const CachePolicy({
    this.timeToLive = const Duration(minutes: 10),
    this.staleWindow = const Duration(minutes: 10),
    this.maxBytesPerOwner = 4 * 1024 * 1024,
    this.maxBytesPerEntry = 256 * 1024,
    this.lastUsedRefreshInterval = const Duration(hours: 1),
  });

  /// The default of design/07: ten minutes per type unless the kind overrides it.
  final Duration timeToLive;
  final Duration staleWindow;

  /// Per user, so one account cannot evict another's data.
  final int maxBytesPerOwner;

  /// A single record larger than this is not worth a row: it would push a whole
  /// list out of the cache on every write.
  final int maxBytesPerEntry;

  /// A cache hit only writes `lastUsedAt` when the stored value is older than
  /// this. A read would otherwise be a SQLite write on the UI-adjacent path,
  /// and a row used a moment ago stays recent enough for eviction order.
  final Duration lastUsedRefreshInterval;

  Duration timeToLiveFor(ReferenceKind kind) => kind.timeToLive ?? timeToLive;

  CacheFreshness freshnessOf(ReferenceKind kind, Duration age) {
    final ttl = timeToLiveFor(kind);
    if (age < ttl) return CacheFreshness.fresh;
    if (age < ttl + staleWindow) return CacheFreshness.stale;
    return CacheFreshness.expired;
  }
}
