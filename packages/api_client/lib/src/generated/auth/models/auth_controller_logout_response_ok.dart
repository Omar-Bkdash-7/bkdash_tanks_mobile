enum AuthControllerLogoutResponseOkValue {
  true2(true);

  const AuthControllerLogoutResponseOkValue(this.value);
  final bool value;
}

sealed class AuthControllerLogoutResponseOk {
  const AuthControllerLogoutResponseOk();
  static const true2 = AuthControllerLogoutResponseOkKnown(
    AuthControllerLogoutResponseOkValue.true2,
  );
  factory AuthControllerLogoutResponseOk.fromJson(Object? json) {
    if (!(json is bool)) {
      throw ArgumentError.value(json, "AuthControllerLogoutResponseOk");
    }
    for (final value in AuthControllerLogoutResponseOkValue.values) {
      if (value.value == json) return AuthControllerLogoutResponseOkKnown(value);
    }
    return AuthControllerLogoutResponseOkUnknown(json);
  }
  bool toJson();
}

final class AuthControllerLogoutResponseOkKnown extends AuthControllerLogoutResponseOk {
  const AuthControllerLogoutResponseOkKnown(this.value);
  final AuthControllerLogoutResponseOkValue value;
  @override
  bool toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is AuthControllerLogoutResponseOkKnown && other.value == value;
  @override
  int get hashCode => Object.hash(AuthControllerLogoutResponseOkKnown, value);
}

final class AuthControllerLogoutResponseOkUnknown extends AuthControllerLogoutResponseOk {
  const AuthControllerLogoutResponseOkUnknown(this.rawValue);
  final bool rawValue;
  @override
  bool toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is AuthControllerLogoutResponseOkUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(AuthControllerLogoutResponseOkUnknown, rawValue);
}
