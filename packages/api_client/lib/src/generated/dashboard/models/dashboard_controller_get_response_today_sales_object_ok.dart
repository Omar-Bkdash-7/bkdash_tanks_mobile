enum DashboardControllerGetResponseTodaySalesObjectOkValue {
  true2(true);

  const DashboardControllerGetResponseTodaySalesObjectOkValue(this.value);
  final bool value;
}

sealed class DashboardControllerGetResponseTodaySalesObjectOk {
  const DashboardControllerGetResponseTodaySalesObjectOk();
  static const true2 = DashboardControllerGetResponseTodaySalesObjectOkKnown(
    DashboardControllerGetResponseTodaySalesObjectOkValue.true2,
  );
  factory DashboardControllerGetResponseTodaySalesObjectOk.fromJson(Object? json) {
    if (!(json is bool)) {
      throw ArgumentError.value(json, "DashboardControllerGetResponseTodaySalesObjectOk");
    }
    for (final value in DashboardControllerGetResponseTodaySalesObjectOkValue.values) {
      if (value.value == json) return DashboardControllerGetResponseTodaySalesObjectOkKnown(value);
    }
    return DashboardControllerGetResponseTodaySalesObjectOkUnknown(json);
  }
  bool toJson();
}

final class DashboardControllerGetResponseTodaySalesObjectOkKnown
    extends DashboardControllerGetResponseTodaySalesObjectOk {
  const DashboardControllerGetResponseTodaySalesObjectOkKnown(this.value);
  final DashboardControllerGetResponseTodaySalesObjectOkValue value;
  @override
  bool toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is DashboardControllerGetResponseTodaySalesObjectOkKnown && other.value == value;
  @override
  int get hashCode => Object.hash(DashboardControllerGetResponseTodaySalesObjectOkKnown, value);
}

final class DashboardControllerGetResponseTodaySalesObjectOkUnknown
    extends DashboardControllerGetResponseTodaySalesObjectOk {
  const DashboardControllerGetResponseTodaySalesObjectOkUnknown(this.rawValue);
  final bool rawValue;
  @override
  bool toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is DashboardControllerGetResponseTodaySalesObjectOkUnknown &&
      other.rawValue == rawValue;
  @override
  int get hashCode =>
      Object.hash(DashboardControllerGetResponseTodaySalesObjectOkUnknown, rawValue);
}
