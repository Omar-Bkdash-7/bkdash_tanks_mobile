enum DashboardControllerGetResponseSuppliersObject2ReasonValue {
  unavailable("unavailable"),
  timeout("timeout"),
  failed("failed");

  const DashboardControllerGetResponseSuppliersObject2ReasonValue(this.value);
  final String value;
}

sealed class DashboardControllerGetResponseSuppliersObject2Reason {
  const DashboardControllerGetResponseSuppliersObject2Reason();
  static const unavailable = DashboardControllerGetResponseSuppliersObject2ReasonKnown(
    DashboardControllerGetResponseSuppliersObject2ReasonValue.unavailable,
  );
  static const timeout = DashboardControllerGetResponseSuppliersObject2ReasonKnown(
    DashboardControllerGetResponseSuppliersObject2ReasonValue.timeout,
  );
  static const failed = DashboardControllerGetResponseSuppliersObject2ReasonKnown(
    DashboardControllerGetResponseSuppliersObject2ReasonValue.failed,
  );
  factory DashboardControllerGetResponseSuppliersObject2Reason.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "DashboardControllerGetResponseSuppliersObject2Reason");
    }
    for (final value in DashboardControllerGetResponseSuppliersObject2ReasonValue.values) {
      if (value.value == json)
        return DashboardControllerGetResponseSuppliersObject2ReasonKnown(value);
    }
    return DashboardControllerGetResponseSuppliersObject2ReasonUnknown(json);
  }
  String toJson();
}

final class DashboardControllerGetResponseSuppliersObject2ReasonKnown
    extends DashboardControllerGetResponseSuppliersObject2Reason {
  const DashboardControllerGetResponseSuppliersObject2ReasonKnown(this.value);
  final DashboardControllerGetResponseSuppliersObject2ReasonValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is DashboardControllerGetResponseSuppliersObject2ReasonKnown && other.value == value;
  @override
  int get hashCode => Object.hash(DashboardControllerGetResponseSuppliersObject2ReasonKnown, value);
}

final class DashboardControllerGetResponseSuppliersObject2ReasonUnknown
    extends DashboardControllerGetResponseSuppliersObject2Reason {
  const DashboardControllerGetResponseSuppliersObject2ReasonUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is DashboardControllerGetResponseSuppliersObject2ReasonUnknown &&
      other.rawValue == rawValue;
  @override
  int get hashCode =>
      Object.hash(DashboardControllerGetResponseSuppliersObject2ReasonUnknown, rawValue);
}
