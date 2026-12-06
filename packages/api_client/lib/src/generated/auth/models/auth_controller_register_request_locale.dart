enum AuthControllerRegisterRequestLocaleValue {
  ar("ar"),
  en("en");

  const AuthControllerRegisterRequestLocaleValue(this.value);
  final String value;
}

sealed class AuthControllerRegisterRequestLocale {
  const AuthControllerRegisterRequestLocale();
  static const ar = AuthControllerRegisterRequestLocaleKnown(
    AuthControllerRegisterRequestLocaleValue.ar,
  );
  static const en = AuthControllerRegisterRequestLocaleKnown(
    AuthControllerRegisterRequestLocaleValue.en,
  );
  factory AuthControllerRegisterRequestLocale.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "AuthControllerRegisterRequestLocale");
    }
    for (final value in AuthControllerRegisterRequestLocaleValue.values) {
      if (value.value == json) return AuthControllerRegisterRequestLocaleKnown(value);
    }
    return AuthControllerRegisterRequestLocaleUnknown(json);
  }
  String toJson();
}

final class AuthControllerRegisterRequestLocaleKnown extends AuthControllerRegisterRequestLocale {
  const AuthControllerRegisterRequestLocaleKnown(this.value);
  final AuthControllerRegisterRequestLocaleValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is AuthControllerRegisterRequestLocaleKnown && other.value == value;
  @override
  int get hashCode => Object.hash(AuthControllerRegisterRequestLocaleKnown, value);
}

final class AuthControllerRegisterRequestLocaleUnknown extends AuthControllerRegisterRequestLocale {
  const AuthControllerRegisterRequestLocaleUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is AuthControllerRegisterRequestLocaleUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(AuthControllerRegisterRequestLocaleUnknown, rawValue);
}
