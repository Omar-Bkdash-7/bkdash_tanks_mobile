enum DashboardControllerGetResponseStockObject2ReasonValue {
  unavailable("unavailable"),
  timeout("timeout"),
  failed("failed");

  const DashboardControllerGetResponseStockObject2ReasonValue(this.value);
  final String value;
}

sealed class DashboardControllerGetResponseStockObject2Reason {
  const DashboardControllerGetResponseStockObject2Reason();
  static const unavailable = DashboardControllerGetResponseStockObject2ReasonKnown(
    DashboardControllerGetResponseStockObject2ReasonValue.unavailable,
  );
  static const timeout = DashboardControllerGetResponseStockObject2ReasonKnown(
    DashboardControllerGetResponseStockObject2ReasonValue.timeout,
  );
  static const failed = DashboardControllerGetResponseStockObject2ReasonKnown(
    DashboardControllerGetResponseStockObject2ReasonValue.failed,
  );
  factory DashboardControllerGetResponseStockObject2Reason.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "DashboardControllerGetResponseStockObject2Reason");
    }
    for (final value in DashboardControllerGetResponseStockObject2ReasonValue.values) {
      if (value.value == json) return DashboardControllerGetResponseStockObject2ReasonKnown(value);
    }
    return DashboardControllerGetResponseStockObject2ReasonUnknown(json);
  }
  String toJson();
}

final class DashboardControllerGetResponseStockObject2ReasonKnown
    extends DashboardControllerGetResponseStockObject2Reason {
  const DashboardControllerGetResponseStockObject2ReasonKnown(this.value);
  final DashboardControllerGetResponseStockObject2ReasonValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is DashboardControllerGetResponseStockObject2ReasonKnown && other.value == value;
  @override
  int get hashCode => Object.hash(DashboardControllerGetResponseStockObject2ReasonKnown, value);
}

final class DashboardControllerGetResponseStockObject2ReasonUnknown
    extends DashboardControllerGetResponseStockObject2Reason {
  const DashboardControllerGetResponseStockObject2ReasonUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is DashboardControllerGetResponseStockObject2ReasonUnknown &&
      other.rawValue == rawValue;
  @override
  int get hashCode =>
      Object.hash(DashboardControllerGetResponseStockObject2ReasonUnknown, rawValue);
}
