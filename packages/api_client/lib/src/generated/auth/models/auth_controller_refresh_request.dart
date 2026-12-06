class AuthControllerRefreshRequest {
  const AuthControllerRefreshRequest({
    /// The refresh token as issued; the server stores only its SHA-256
    required this.refreshToken,
  });

  factory AuthControllerRefreshRequest.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return AuthControllerRefreshRequest(refreshToken: json["refreshToken"] as String);
  }

  /// The refresh token as issued; the server stores only its SHA-256
  final String refreshToken;

  static const _knownKeys = <String>{"refreshToken"};

  Map<String, Object?> toJson() => {"refreshToken": this.refreshToken};
}
