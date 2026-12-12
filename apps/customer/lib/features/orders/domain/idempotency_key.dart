import 'dart:math';

/// Builds the `Idempotency-Key` of a customer order write.
///
/// design/03: `POST /me/orders` accepts an optional key and the app always
/// sends one, 8–100 characters, unique per intent. The key of one intent is
/// reused for every retry of it, so a submit that timed out after the server
/// accepted it replays the first order instead of placing a second one.
abstract final class IdempotencyKeys {
  static const String _prefix = 'cust-';

  /// A fresh key: the prefix plus 32 hex characters from a secure source.
  static String newKey({Random? random}) {
    final Random source = random ?? Random.secure();
    final StringBuffer buffer = StringBuffer(_prefix);
    for (var index = 0; index < 16; index++) {
      buffer.write(source.nextInt(256).toRadixString(16).padLeft(2, '0'));
    }
    return buffer.toString();
  }

  /// Whether [key] is inside the contract's 8–100 character window.
  static bool isValid(String key) => key.length >= 8 && key.length <= 100;
}
