enum AuthControllerVerifyOtpResponseTokenTypeValue {
  bearer("Bearer");

  const AuthControllerVerifyOtpResponseTokenTypeValue(this.value);
  final String value;
}

sealed class AuthControllerVerifyOtpResponseTokenType {
  const AuthControllerVerifyOtpResponseTokenType();
  static const bearer = AuthControllerVerifyOtpResponseTokenTypeKnown(
    AuthControllerVerifyOtpResponseTokenTypeValue.bearer,
  );
  factory AuthControllerVerifyOtpResponseTokenType.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "AuthControllerVerifyOtpResponseTokenType");
    }
    for (final value in AuthControllerVerifyOtpResponseTokenTypeValue.values) {
      if (value.value == json) return AuthControllerVerifyOtpResponseTokenTypeKnown(value);
    }
    return AuthControllerVerifyOtpResponseTokenTypeUnknown(json);
  }
  String toJson();
}

final class AuthControllerVerifyOtpResponseTokenTypeKnown
    extends AuthControllerVerifyOtpResponseTokenType {
  const AuthControllerVerifyOtpResponseTokenTypeKnown(this.value);
  final AuthControllerVerifyOtpResponseTokenTypeValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is AuthControllerVerifyOtpResponseTokenTypeKnown && other.value == value;
  @override
  int get hashCode => Object.hash(AuthControllerVerifyOtpResponseTokenTypeKnown, value);
}

final class AuthControllerVerifyOtpResponseTokenTypeUnknown
    extends AuthControllerVerifyOtpResponseTokenType {
  const AuthControllerVerifyOtpResponseTokenTypeUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is AuthControllerVerifyOtpResponseTokenTypeUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(AuthControllerVerifyOtpResponseTokenTypeUnknown, rawValue);
}
