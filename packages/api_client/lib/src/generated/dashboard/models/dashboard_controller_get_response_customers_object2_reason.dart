enum DashboardControllerGetResponseCustomersObject2ReasonValue {
  unavailable("unavailable"),
  timeout("timeout"),
  failed("failed");

  const DashboardControllerGetResponseCustomersObject2ReasonValue(this.value);
  final String value;
}

sealed class DashboardControllerGetResponseCustomersObject2Reason {
  const DashboardControllerGetResponseCustomersObject2Reason();
  static const unavailable = DashboardControllerGetResponseCustomersObject2ReasonKnown(
    DashboardControllerGetResponseCustomersObject2ReasonValue.unavailable,
  );
  static const timeout = DashboardControllerGetResponseCustomersObject2ReasonKnown(
    DashboardControllerGetResponseCustomersObject2ReasonValue.timeout,
  );
  static const failed = DashboardControllerGetResponseCustomersObject2ReasonKnown(
    DashboardControllerGetResponseCustomersObject2ReasonValue.failed,
  );
  factory DashboardControllerGetResponseCustomersObject2Reason.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "DashboardControllerGetResponseCustomersObject2Reason");
    }
    for (final value in DashboardControllerGetResponseCustomersObject2ReasonValue.values) {
      if (value.value == json)
        return DashboardControllerGetResponseCustomersObject2ReasonKnown(value);
    }
    return DashboardControllerGetResponseCustomersObject2ReasonUnknown(json);
  }
  String toJson();
}

final class DashboardControllerGetResponseCustomersObject2ReasonKnown
    extends DashboardControllerGetResponseCustomersObject2Reason {
  const DashboardControllerGetResponseCustomersObject2ReasonKnown(this.value);
  final DashboardControllerGetResponseCustomersObject2ReasonValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is DashboardControllerGetResponseCustomersObject2ReasonKnown && other.value == value;
  @override
  int get hashCode => Object.hash(DashboardControllerGetResponseCustomersObject2ReasonKnown, value);
}

final class DashboardControllerGetResponseCustomersObject2ReasonUnknown
    extends DashboardControllerGetResponseCustomersObject2Reason {
  const DashboardControllerGetResponseCustomersObject2ReasonUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is DashboardControllerGetResponseCustomersObject2ReasonUnknown &&
      other.rawValue == rawValue;
  @override
  int get hashCode =>
      Object.hash(DashboardControllerGetResponseCustomersObject2ReasonUnknown, rawValue);
}
