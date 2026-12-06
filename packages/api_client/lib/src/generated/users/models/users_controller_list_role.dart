enum UsersControllerListRoleValue {
  admin("ADMIN"),
  staff("STAFF"),
  customer("CUSTOMER");

  const UsersControllerListRoleValue(this.value);
  final String value;
}

sealed class UsersControllerListRole {
  const UsersControllerListRole();
  static const admin = UsersControllerListRoleKnown(UsersControllerListRoleValue.admin);
  static const staff = UsersControllerListRoleKnown(UsersControllerListRoleValue.staff);
  static const customer = UsersControllerListRoleKnown(UsersControllerListRoleValue.customer);
  factory UsersControllerListRole.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "UsersControllerListRole");
    }
    for (final value in UsersControllerListRoleValue.values) {
      if (value.value == json) return UsersControllerListRoleKnown(value);
    }
    return UsersControllerListRoleUnknown(json);
  }
  String toJson();
}

final class UsersControllerListRoleKnown extends UsersControllerListRole {
  const UsersControllerListRoleKnown(this.value);
  final UsersControllerListRoleValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) => other is UsersControllerListRoleKnown && other.value == value;
  @override
  int get hashCode => Object.hash(UsersControllerListRoleKnown, value);
}

final class UsersControllerListRoleUnknown extends UsersControllerListRole {
  const UsersControllerListRoleUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is UsersControllerListRoleUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(UsersControllerListRoleUnknown, rawValue);
}
