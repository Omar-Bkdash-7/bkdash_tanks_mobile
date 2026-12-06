enum DashboardControllerGetResponseTodaySalesObject2ReasonValue {
  unavailable("unavailable"),
  timeout("timeout"),
  failed("failed");

  const DashboardControllerGetResponseTodaySalesObject2ReasonValue(this.value);
  final String value;
}

sealed class DashboardControllerGetResponseTodaySalesObject2Reason {
  const DashboardControllerGetResponseTodaySalesObject2Reason();
  static const unavailable = DashboardControllerGetResponseTodaySalesObject2ReasonKnown(
    DashboardControllerGetResponseTodaySalesObject2ReasonValue.unavailable,
  );
  static const timeout = DashboardControllerGetResponseTodaySalesObject2ReasonKnown(
    DashboardControllerGetResponseTodaySalesObject2ReasonValue.timeout,
  );
  static const failed = DashboardControllerGetResponseTodaySalesObject2ReasonKnown(
    DashboardControllerGetResponseTodaySalesObject2ReasonValue.failed,
  );
  factory DashboardControllerGetResponseTodaySalesObject2Reason.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "DashboardControllerGetResponseTodaySalesObject2Reason");
    }
    for (final value in DashboardControllerGetResponseTodaySalesObject2ReasonValue.values) {
      if (value.value == json)
        return DashboardControllerGetResponseTodaySalesObject2ReasonKnown(value);
    }
    return DashboardControllerGetResponseTodaySalesObject2ReasonUnknown(json);
  }
  String toJson();
}

final class DashboardControllerGetResponseTodaySalesObject2ReasonKnown
    extends DashboardControllerGetResponseTodaySalesObject2Reason {
  const DashboardControllerGetResponseTodaySalesObject2ReasonKnown(this.value);
  final DashboardControllerGetResponseTodaySalesObject2ReasonValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is DashboardControllerGetResponseTodaySalesObject2ReasonKnown && other.value == value;
  @override
  int get hashCode =>
      Object.hash(DashboardControllerGetResponseTodaySalesObject2ReasonKnown, value);
}

final class DashboardControllerGetResponseTodaySalesObject2ReasonUnknown
    extends DashboardControllerGetResponseTodaySalesObject2Reason {
  const DashboardControllerGetResponseTodaySalesObject2ReasonUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is DashboardControllerGetResponseTodaySalesObject2ReasonUnknown &&
      other.rawValue == rawValue;
  @override
  int get hashCode =>
      Object.hash(DashboardControllerGetResponseTodaySalesObject2ReasonUnknown, rawValue);
}
