import 'package:bkdash_auth/bkdash_auth.dart';

/// A `SecureStorage` that keeps everything in memory.
///
/// The real store is the platform keystore, which a widget test cannot use: the
/// session state machine is the same code either way, and
/// [values] is what a test inspects when it asserts that a logout left
/// nothing behind.
final class InMemorySecureStorage implements SecureStorage {
  InMemorySecureStorage([Map<String, String>? values]) : values = {...?values};

  /// Every value, by key, in the order a test can inspect.
  final Map<String, String> values;

  /// Every key written, in order — a test asserts one record, not five.
  final List<String> writes = [];

  /// Every key deleted, in order.
  final List<String> deletes = [];

  @override
  Future<String?> read(String key) async => values[key];

  @override
  Future<void> write(String key, String value) async {
    writes.add(key);
    values[key] = value;
  }

  @override
  Future<void> delete(String key) async {
    deletes.add(key);
    values.remove(key);
  }
}
