enum DashboardControllerGetResponseStockObjectOkValue {
  true2(true);

  const DashboardControllerGetResponseStockObjectOkValue(this.value);
  final bool value;
}

sealed class DashboardControllerGetResponseStockObjectOk {
  const DashboardControllerGetResponseStockObjectOk();
  static const true2 = DashboardControllerGetResponseStockObjectOkKnown(
    DashboardControllerGetResponseStockObjectOkValue.true2,
  );
  factory DashboardControllerGetResponseStockObjectOk.fromJson(Object? json) {
    if (!(json is bool)) {
      throw ArgumentError.value(json, "DashboardControllerGetResponseStockObjectOk");
    }
    for (final value in DashboardControllerGetResponseStockObjectOkValue.values) {
      if (value.value == json) return DashboardControllerGetResponseStockObjectOkKnown(value);
    }
    return DashboardControllerGetResponseStockObjectOkUnknown(json);
  }
  bool toJson();
}

final class DashboardControllerGetResponseStockObjectOkKnown
    extends DashboardControllerGetResponseStockObjectOk {
  const DashboardControllerGetResponseStockObjectOkKnown(this.value);
  final DashboardControllerGetResponseStockObjectOkValue value;
  @override
  bool toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is DashboardControllerGetResponseStockObjectOkKnown && other.value == value;
  @override
  int get hashCode => Object.hash(DashboardControllerGetResponseStockObjectOkKnown, value);
}

final class DashboardControllerGetResponseStockObjectOkUnknown
    extends DashboardControllerGetResponseStockObjectOk {
  const DashboardControllerGetResponseStockObjectOkUnknown(this.rawValue);
  final bool rawValue;
  @override
  bool toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is DashboardControllerGetResponseStockObjectOkUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(DashboardControllerGetResponseStockObjectOkUnknown, rawValue);
}
