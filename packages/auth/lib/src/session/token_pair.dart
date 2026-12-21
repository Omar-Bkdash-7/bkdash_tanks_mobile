/// The pair `POST /v1/auth/otp/verify` and `POST /v1/auth/refresh` return.
///
/// The expiry is absolute from the moment the response was read, not a countdown
/// a background timer decrements: an app that was suspended for an hour must
/// know the token is dead as soon as it looks at it.
final class TokenPair {
  const TokenPair({
    required this.accessToken,
    required this.refreshToken,
    required this.accessExpiresAt,
  });

  /// Reads the contract's response: `tokenType` is `"Bearer"` and the lifetime
  /// an integer of seconds (`ContractVersion` in `contracts/openapi.json`).
  ///
  /// A pair this build cannot interpret is a `FormatException`, not a session:
  /// guessing the lifetime would refresh too late and sign the user out in the
  /// middle of a screen.
  factory TokenPair.fromResponse({
    required String accessToken,
    required String refreshToken,
    required String tokenType,
    required int expiresInSeconds,
    required DateTime issuedAt,
  }) {
    if (tokenType != 'Bearer') {
      throw FormatException('the token type is "$tokenType", not Bearer');
    }
    if (accessToken.isEmpty || refreshToken.isEmpty) {
      throw const FormatException('the token pair carries an empty token');
    }
    if (expiresInSeconds <= 0) {
      throw FormatException('the access token lives $expiresInSeconds seconds');
    }
    return TokenPair(
      accessToken: accessToken,
      refreshToken: refreshToken,
      accessExpiresAt: issuedAt.toUtc().add(Duration(seconds: expiresInSeconds)),
    );
  }

  /// Reads the record this package wrote, for the session store.
  factory TokenPair.fromJson(Map<String, Object?> json) {
    final accessToken = json['accessToken'];
    final refreshToken = json['refreshToken'];
    final expiresAt = json['accessExpiresAt'];
    if (accessToken is! String || refreshToken is! String || expiresAt is! String) {
      throw const FormatException('the stored token pair is incomplete');
    }
    final parsed = DateTime.tryParse(expiresAt);
    if (parsed == null) {
      throw FormatException('the stored expiry "$expiresAt" is not an instant');
    }
    return TokenPair(
      accessToken: accessToken,
      refreshToken: refreshToken,
      accessExpiresAt: parsed.toUtc(),
    );
  }

  /// The access token; the gateway verifies it, the app never parses it.
  final String accessToken;

  /// The refresh token; every use rotates it (design/04 rule 5).
  final String refreshToken;

  /// When [accessToken] stops working, in UTC.
  final DateTime accessExpiresAt;

  /// Whether the token is inside [window] of its expiry — the check behind the
  /// exp − 60 s refresh before a request uses the token and on app resume.
  bool expiresWithin(Duration window, DateTime now) {
    final threshold = now.toUtc().add(window);
    return !accessExpiresAt.isAfter(threshold);
  }

  Map<String, Object?> toJson() => {
    'accessToken': accessToken,
    'refreshToken': refreshToken,
    'accessExpiresAt': accessExpiresAt.toUtc().toIso8601String(),
  };

  @override
  String toString() => 'TokenPair(expires ${accessExpiresAt.toIso8601String()})';
}
