enum DashboardControllerGetResponseAccountsObject2ReasonValue {
  unavailable("unavailable"),
  timeout("timeout"),
  failed("failed");

  const DashboardControllerGetResponseAccountsObject2ReasonValue(this.value);
  final String value;
}

sealed class DashboardControllerGetResponseAccountsObject2Reason {
  const DashboardControllerGetResponseAccountsObject2Reason();
  static const unavailable = DashboardControllerGetResponseAccountsObject2ReasonKnown(
    DashboardControllerGetResponseAccountsObject2ReasonValue.unavailable,
  );
  static const timeout = DashboardControllerGetResponseAccountsObject2ReasonKnown(
    DashboardControllerGetResponseAccountsObject2ReasonValue.timeout,
  );
  static const failed = DashboardControllerGetResponseAccountsObject2ReasonKnown(
    DashboardControllerGetResponseAccountsObject2ReasonValue.failed,
  );
  factory DashboardControllerGetResponseAccountsObject2Reason.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "DashboardControllerGetResponseAccountsObject2Reason");
    }
    for (final value in DashboardControllerGetResponseAccountsObject2ReasonValue.values) {
      if (value.value == json)
        return DashboardControllerGetResponseAccountsObject2ReasonKnown(value);
    }
    return DashboardControllerGetResponseAccountsObject2ReasonUnknown(json);
  }
  String toJson();
}

final class DashboardControllerGetResponseAccountsObject2ReasonKnown
    extends DashboardControllerGetResponseAccountsObject2Reason {
  const DashboardControllerGetResponseAccountsObject2ReasonKnown(this.value);
  final DashboardControllerGetResponseAccountsObject2ReasonValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is DashboardControllerGetResponseAccountsObject2ReasonKnown && other.value == value;
  @override
  int get hashCode => Object.hash(DashboardControllerGetResponseAccountsObject2ReasonKnown, value);
}

final class DashboardControllerGetResponseAccountsObject2ReasonUnknown
    extends DashboardControllerGetResponseAccountsObject2Reason {
  const DashboardControllerGetResponseAccountsObject2ReasonUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is DashboardControllerGetResponseAccountsObject2ReasonUnknown &&
      other.rawValue == rawValue;
  @override
  int get hashCode =>
      Object.hash(DashboardControllerGetResponseAccountsObject2ReasonUnknown, rawValue);
}
