import 'package:bkdash_customer/features/orders/data/order_seen_store.dart';

/// An in-memory seen-orders record: a test never touches the preference
/// channel and can seed the badge's baseline before the app mounts.
final class MemoryOrderSeenStore implements OrderSeenStore {
  MemoryOrderSeenStore([Map<String, Map<String, String>>? initial])
    : _rows = <String, Map<String, String>>{...?initial};

  final Map<String, Map<String, String>> _rows;

  /// The statuses stored for [userId], for a persistence assertion.
  Map<String, String> stored(String userId) => _rows[userId] ?? const <String, String>{};

  @override
  Future<Map<String, String>> read(String userId) async => stored(userId);

  @override
  Future<void> write(String userId, Map<String, String> statuses) async {
    if (statuses.isEmpty) {
      _rows.remove(userId);
      return;
    }
    _rows[userId] = <String, String>{...statuses};
  }

  @override
  Future<void> clear(String userId) async {
    _rows.remove(userId);
  }
}
