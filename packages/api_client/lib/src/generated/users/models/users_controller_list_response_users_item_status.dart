enum UsersControllerListResponseUsersItemStatusValue {
  pending("PENDING"),
  active("ACTIVE"),
  suspended("SUSPENDED");

  const UsersControllerListResponseUsersItemStatusValue(this.value);
  final String value;
}

sealed class UsersControllerListResponseUsersItemStatus {
  const UsersControllerListResponseUsersItemStatus();
  static const pending = UsersControllerListResponseUsersItemStatusKnown(
    UsersControllerListResponseUsersItemStatusValue.pending,
  );
  static const active = UsersControllerListResponseUsersItemStatusKnown(
    UsersControllerListResponseUsersItemStatusValue.active,
  );
  static const suspended = UsersControllerListResponseUsersItemStatusKnown(
    UsersControllerListResponseUsersItemStatusValue.suspended,
  );
  factory UsersControllerListResponseUsersItemStatus.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "UsersControllerListResponseUsersItemStatus");
    }
    for (final value in UsersControllerListResponseUsersItemStatusValue.values) {
      if (value.value == json) return UsersControllerListResponseUsersItemStatusKnown(value);
    }
    return UsersControllerListResponseUsersItemStatusUnknown(json);
  }
  String toJson();
}

final class UsersControllerListResponseUsersItemStatusKnown
    extends UsersControllerListResponseUsersItemStatus {
  const UsersControllerListResponseUsersItemStatusKnown(this.value);
  final UsersControllerListResponseUsersItemStatusValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is UsersControllerListResponseUsersItemStatusKnown && other.value == value;
  @override
  int get hashCode => Object.hash(UsersControllerListResponseUsersItemStatusKnown, value);
}

final class UsersControllerListResponseUsersItemStatusUnknown
    extends UsersControllerListResponseUsersItemStatus {
  const UsersControllerListResponseUsersItemStatusUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is UsersControllerListResponseUsersItemStatusUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(UsersControllerListResponseUsersItemStatusUnknown, rawValue);
}
