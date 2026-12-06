enum UsersControllerSetStatusResponseStatusValue {
  active("ACTIVE"),
  suspended("SUSPENDED");

  const UsersControllerSetStatusResponseStatusValue(this.value);
  final String value;
}

sealed class UsersControllerSetStatusResponseStatus {
  const UsersControllerSetStatusResponseStatus();
  static const active = UsersControllerSetStatusResponseStatusKnown(
    UsersControllerSetStatusResponseStatusValue.active,
  );
  static const suspended = UsersControllerSetStatusResponseStatusKnown(
    UsersControllerSetStatusResponseStatusValue.suspended,
  );
  factory UsersControllerSetStatusResponseStatus.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "UsersControllerSetStatusResponseStatus");
    }
    for (final value in UsersControllerSetStatusResponseStatusValue.values) {
      if (value.value == json) return UsersControllerSetStatusResponseStatusKnown(value);
    }
    return UsersControllerSetStatusResponseStatusUnknown(json);
  }
  String toJson();
}

final class UsersControllerSetStatusResponseStatusKnown
    extends UsersControllerSetStatusResponseStatus {
  const UsersControllerSetStatusResponseStatusKnown(this.value);
  final UsersControllerSetStatusResponseStatusValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is UsersControllerSetStatusResponseStatusKnown && other.value == value;
  @override
  int get hashCode => Object.hash(UsersControllerSetStatusResponseStatusKnown, value);
}

final class UsersControllerSetStatusResponseStatusUnknown
    extends UsersControllerSetStatusResponseStatus {
  const UsersControllerSetStatusResponseStatusUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is UsersControllerSetStatusResponseStatusUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(UsersControllerSetStatusResponseStatusUnknown, rawValue);
}
