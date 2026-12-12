import 'package:bkdash_customer/features/cart/data/cart_store.dart';
import 'package:bkdash_customer/features/cart/domain/cart_line.dart';

/// An in-memory cart store: a test never needs the preference channel.
final class MemoryCartStore implements CartStore {
  MemoryCartStore([Map<String, List<CartLine>>? initial])
    : _rows = <String, List<CartLine>>{...?initial};

  final Map<String, List<CartLine>> _rows;

  /// The lines currently stored for [userId], for a persistence assertion.
  List<CartLine> stored(String userId) => _rows[userId] ?? const <CartLine>[];

  @override
  Future<List<CartLine>> read(String userId) async => stored(userId);

  @override
  Future<void> write(String userId, List<CartLine> lines) async {
    if (lines.isEmpty) {
      _rows.remove(userId);
      return;
    }
    _rows[userId] = <CartLine>[...lines];
  }

  @override
  Future<void> clear(String userId) async {
    _rows.remove(userId);
  }
}
