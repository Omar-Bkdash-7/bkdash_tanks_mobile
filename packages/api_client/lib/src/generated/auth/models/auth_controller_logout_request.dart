class AuthControllerLogoutRequest {
  const AuthControllerLogoutRequest({required this.refreshToken});

  factory AuthControllerLogoutRequest.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return AuthControllerLogoutRequest(refreshToken: json["refreshToken"] as String);
  }

  final String refreshToken;

  static const _knownKeys = <String>{"refreshToken"};

  Map<String, Object?> toJson() => {"refreshToken": this.refreshToken};
}
