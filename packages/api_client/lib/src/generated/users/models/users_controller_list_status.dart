enum UsersControllerListStatusValue {
  pending("PENDING"),
  active("ACTIVE"),
  suspended("SUSPENDED");

  const UsersControllerListStatusValue(this.value);
  final String value;
}

sealed class UsersControllerListStatus {
  const UsersControllerListStatus();
  static const pending = UsersControllerListStatusKnown(UsersControllerListStatusValue.pending);
  static const active = UsersControllerListStatusKnown(UsersControllerListStatusValue.active);
  static const suspended = UsersControllerListStatusKnown(UsersControllerListStatusValue.suspended);
  factory UsersControllerListStatus.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "UsersControllerListStatus");
    }
    for (final value in UsersControllerListStatusValue.values) {
      if (value.value == json) return UsersControllerListStatusKnown(value);
    }
    return UsersControllerListStatusUnknown(json);
  }
  String toJson();
}

final class UsersControllerListStatusKnown extends UsersControllerListStatus {
  const UsersControllerListStatusKnown(this.value);
  final UsersControllerListStatusValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) => other is UsersControllerListStatusKnown && other.value == value;
  @override
  int get hashCode => Object.hash(UsersControllerListStatusKnown, value);
}

final class UsersControllerListStatusUnknown extends UsersControllerListStatus {
  const UsersControllerListStatusUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is UsersControllerListStatusUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(UsersControllerListStatusUnknown, rawValue);
}
