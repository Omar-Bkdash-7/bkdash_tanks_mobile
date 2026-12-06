class AuthControllerVerifyOtpRequest {
  const AuthControllerVerifyOtpRequest({required this.email, required this.code});

  factory AuthControllerVerifyOtpRequest.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return AuthControllerVerifyOtpRequest(
      email: json["email"] as String,
      code: json["code"] as String,
    );
  }

  final String email;

  final String code;

  static const _knownKeys = <String>{"email", "code"};

  Map<String, Object?> toJson() => {"email": this.email, "code": this.code};
}
