enum UsersControllerSetStatusRequestStatusValue {
  active("ACTIVE"),
  suspended("SUSPENDED");

  const UsersControllerSetStatusRequestStatusValue(this.value);
  final String value;
}

sealed class UsersControllerSetStatusRequestStatus {
  const UsersControllerSetStatusRequestStatus();
  static const active = UsersControllerSetStatusRequestStatusKnown(
    UsersControllerSetStatusRequestStatusValue.active,
  );
  static const suspended = UsersControllerSetStatusRequestStatusKnown(
    UsersControllerSetStatusRequestStatusValue.suspended,
  );
  factory UsersControllerSetStatusRequestStatus.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "UsersControllerSetStatusRequestStatus");
    }
    for (final value in UsersControllerSetStatusRequestStatusValue.values) {
      if (value.value == json) return UsersControllerSetStatusRequestStatusKnown(value);
    }
    return UsersControllerSetStatusRequestStatusUnknown(json);
  }
  String toJson();
}

final class UsersControllerSetStatusRequestStatusKnown
    extends UsersControllerSetStatusRequestStatus {
  const UsersControllerSetStatusRequestStatusKnown(this.value);
  final UsersControllerSetStatusRequestStatusValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is UsersControllerSetStatusRequestStatusKnown && other.value == value;
  @override
  int get hashCode => Object.hash(UsersControllerSetStatusRequestStatusKnown, value);
}

final class UsersControllerSetStatusRequestStatusUnknown
    extends UsersControllerSetStatusRequestStatus {
  const UsersControllerSetStatusRequestStatusUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is UsersControllerSetStatusRequestStatusUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(UsersControllerSetStatusRequestStatusUnknown, rawValue);
}
