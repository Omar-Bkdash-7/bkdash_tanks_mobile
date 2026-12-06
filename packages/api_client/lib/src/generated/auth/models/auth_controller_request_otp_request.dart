class AuthControllerRequestOtpRequest {
  const AuthControllerRequestOtpRequest({required this.email});

  factory AuthControllerRequestOtpRequest.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return AuthControllerRequestOtpRequest(email: json["email"] as String);
  }

  final String email;

  static const _knownKeys = <String>{"email"};

  Map<String, Object?> toJson() => {"email": this.email};
}
