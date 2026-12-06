enum UsersControllerListResponseUsersItemRoleValue {
  admin("ADMIN"),
  staff("STAFF"),
  customer("CUSTOMER");

  const UsersControllerListResponseUsersItemRoleValue(this.value);
  final String value;
}

sealed class UsersControllerListResponseUsersItemRole {
  const UsersControllerListResponseUsersItemRole();
  static const admin = UsersControllerListResponseUsersItemRoleKnown(
    UsersControllerListResponseUsersItemRoleValue.admin,
  );
  static const staff = UsersControllerListResponseUsersItemRoleKnown(
    UsersControllerListResponseUsersItemRoleValue.staff,
  );
  static const customer = UsersControllerListResponseUsersItemRoleKnown(
    UsersControllerListResponseUsersItemRoleValue.customer,
  );
  factory UsersControllerListResponseUsersItemRole.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "UsersControllerListResponseUsersItemRole");
    }
    for (final value in UsersControllerListResponseUsersItemRoleValue.values) {
      if (value.value == json) return UsersControllerListResponseUsersItemRoleKnown(value);
    }
    return UsersControllerListResponseUsersItemRoleUnknown(json);
  }
  String toJson();
}

final class UsersControllerListResponseUsersItemRoleKnown
    extends UsersControllerListResponseUsersItemRole {
  const UsersControllerListResponseUsersItemRoleKnown(this.value);
  final UsersControllerListResponseUsersItemRoleValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is UsersControllerListResponseUsersItemRoleKnown && other.value == value;
  @override
  int get hashCode => Object.hash(UsersControllerListResponseUsersItemRoleKnown, value);
}

final class UsersControllerListResponseUsersItemRoleUnknown
    extends UsersControllerListResponseUsersItemRole {
  const UsersControllerListResponseUsersItemRoleUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is UsersControllerListResponseUsersItemRoleUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(UsersControllerListResponseUsersItemRoleUnknown, rawValue);
}
