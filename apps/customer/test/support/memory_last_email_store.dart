import 'package:bkdash_customer/features/auth/data/last_email_store.dart';

/// A remembered-address store a test can seed and inspect without a platform
/// channel.
final class MemoryLastEmailStore implements LastEmailStore {
  MemoryLastEmailStore([this.email]);

  String? email;

  /// How many times a successful sign-in wrote the address.
  int writes = 0;

  /// How many times the sign-out purge removed it.
  int clears = 0;

  @override
  Future<String?> read() async => email;

  @override
  Future<void> write(String value) async {
    email = value.trim();
    writes++;
  }

  @override
  Future<void> clear() async {
    email = null;
    clears++;
  }
}
