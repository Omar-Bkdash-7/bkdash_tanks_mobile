enum AuthControllerMeResponseRoleValue {
  admin("ADMIN"),
  staff("STAFF"),
  customer("CUSTOMER");

  const AuthControllerMeResponseRoleValue(this.value);
  final String value;
}

sealed class AuthControllerMeResponseRole {
  const AuthControllerMeResponseRole();
  static const admin = AuthControllerMeResponseRoleKnown(AuthControllerMeResponseRoleValue.admin);
  static const staff = AuthControllerMeResponseRoleKnown(AuthControllerMeResponseRoleValue.staff);
  static const customer = AuthControllerMeResponseRoleKnown(
    AuthControllerMeResponseRoleValue.customer,
  );
  factory AuthControllerMeResponseRole.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "AuthControllerMeResponseRole");
    }
    for (final value in AuthControllerMeResponseRoleValue.values) {
      if (value.value == json) return AuthControllerMeResponseRoleKnown(value);
    }
    return AuthControllerMeResponseRoleUnknown(json);
  }
  String toJson();
}

final class AuthControllerMeResponseRoleKnown extends AuthControllerMeResponseRole {
  const AuthControllerMeResponseRoleKnown(this.value);
  final AuthControllerMeResponseRoleValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is AuthControllerMeResponseRoleKnown && other.value == value;
  @override
  int get hashCode => Object.hash(AuthControllerMeResponseRoleKnown, value);
}

final class AuthControllerMeResponseRoleUnknown extends AuthControllerMeResponseRole {
  const AuthControllerMeResponseRoleUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is AuthControllerMeResponseRoleUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(AuthControllerMeResponseRoleUnknown, rawValue);
}
