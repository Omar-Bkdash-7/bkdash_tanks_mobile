enum UsersControllerCreateRequestRoleValue {
  admin("ADMIN"),
  staff("STAFF");

  const UsersControllerCreateRequestRoleValue(this.value);
  final String value;
}

sealed class UsersControllerCreateRequestRole {
  const UsersControllerCreateRequestRole();
  static const admin = UsersControllerCreateRequestRoleKnown(
    UsersControllerCreateRequestRoleValue.admin,
  );
  static const staff = UsersControllerCreateRequestRoleKnown(
    UsersControllerCreateRequestRoleValue.staff,
  );
  factory UsersControllerCreateRequestRole.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "UsersControllerCreateRequestRole");
    }
    for (final value in UsersControllerCreateRequestRoleValue.values) {
      if (value.value == json) return UsersControllerCreateRequestRoleKnown(value);
    }
    return UsersControllerCreateRequestRoleUnknown(json);
  }
  String toJson();
}

final class UsersControllerCreateRequestRoleKnown extends UsersControllerCreateRequestRole {
  const UsersControllerCreateRequestRoleKnown(this.value);
  final UsersControllerCreateRequestRoleValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is UsersControllerCreateRequestRoleKnown && other.value == value;
  @override
  int get hashCode => Object.hash(UsersControllerCreateRequestRoleKnown, value);
}

final class UsersControllerCreateRequestRoleUnknown extends UsersControllerCreateRequestRole {
  const UsersControllerCreateRequestRoleUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is UsersControllerCreateRequestRoleUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(UsersControllerCreateRequestRoleUnknown, rawValue);
}
