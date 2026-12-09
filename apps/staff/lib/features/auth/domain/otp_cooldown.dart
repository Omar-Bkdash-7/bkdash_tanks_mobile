/// The wait between two OTP sends, as one persisted record.
///
/// The interval is the auth service's (`auth.otpResendIntervalSeconds` in
/// `GET /v1/config`), and the record outlives the process: a restart inside the
/// window must not offer a resend the server would answer with a 429. The email
/// is part of the record so a different address is not held to the previous
/// one's wait.
final class OtpCooldown {
  const OtpCooldown({required this.email, required this.notBefore});

  /// The address the wait belongs to.
  final String email;

  /// The first instant another request may be sent.
  final DateTime notBefore;

  /// Whether [email] is the address this record was written for.
  bool isFor(String email) => this.email.trim().toLowerCase() == email.trim().toLowerCase();

  /// Whether the wait is still running at [now].
  bool isActiveAt(DateTime now) => notBefore.isAfter(now);

  /// The wait left at [now], or zero once it elapsed.
  Duration remainingAt(DateTime now) {
    final Duration left = notBefore.difference(now);
    return left.isNegative ? Duration.zero : left;
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'email': email,
    // Milliseconds, not ISO text: an integer cannot carry a timezone surprise.
    'notBefore': notBefore.millisecondsSinceEpoch,
  };

  /// Reads a stored record, or null when it is not the expected shape.
  static OtpCooldown? fromJson(Object? json) {
    if (json is! Map) return null;
    final Object? email = json['email'];
    final Object? notBefore = json['notBefore'];
    if (email is! String || email.trim().isEmpty) return null;
    if (notBefore is! int) return null;
    return OtpCooldown(
      email: email,
      notBefore: DateTime.fromMillisecondsSinceEpoch(notBefore, isUtc: true),
    );
  }
}
