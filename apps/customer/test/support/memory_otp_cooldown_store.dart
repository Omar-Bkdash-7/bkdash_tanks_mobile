import 'package:bkdash_customer/features/auth/data/otp_cooldown_store.dart';
import 'package:bkdash_customer/features/auth/domain/otp_cooldown.dart';

/// A cooldown store a test can seed and inspect without a platform channel.
final class MemoryOtpCooldownStore implements OtpCooldownStore {
  MemoryOtpCooldownStore([this.stored]);

  OtpCooldown? stored;

  /// How many times the screen or service persisted a wait.
  int writes = 0;

  @override
  Future<OtpCooldown?> read() async => stored;

  @override
  Future<void> write(OtpCooldown? cooldown) async {
    stored = cooldown;
    writes++;
  }
}
