enum DashboardControllerGetResponseTodaySalesObject2OkValue {
  false2(false);

  const DashboardControllerGetResponseTodaySalesObject2OkValue(this.value);
  final bool value;
}

sealed class DashboardControllerGetResponseTodaySalesObject2Ok {
  const DashboardControllerGetResponseTodaySalesObject2Ok();
  static const false2 = DashboardControllerGetResponseTodaySalesObject2OkKnown(
    DashboardControllerGetResponseTodaySalesObject2OkValue.false2,
  );
  factory DashboardControllerGetResponseTodaySalesObject2Ok.fromJson(Object? json) {
    if (!(json is bool)) {
      throw ArgumentError.value(json, "DashboardControllerGetResponseTodaySalesObject2Ok");
    }
    for (final value in DashboardControllerGetResponseTodaySalesObject2OkValue.values) {
      if (value.value == json) return DashboardControllerGetResponseTodaySalesObject2OkKnown(value);
    }
    return DashboardControllerGetResponseTodaySalesObject2OkUnknown(json);
  }
  bool toJson();
}

final class DashboardControllerGetResponseTodaySalesObject2OkKnown
    extends DashboardControllerGetResponseTodaySalesObject2Ok {
  const DashboardControllerGetResponseTodaySalesObject2OkKnown(this.value);
  final DashboardControllerGetResponseTodaySalesObject2OkValue value;
  @override
  bool toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is DashboardControllerGetResponseTodaySalesObject2OkKnown && other.value == value;
  @override
  int get hashCode => Object.hash(DashboardControllerGetResponseTodaySalesObject2OkKnown, value);
}

final class DashboardControllerGetResponseTodaySalesObject2OkUnknown
    extends DashboardControllerGetResponseTodaySalesObject2Ok {
  const DashboardControllerGetResponseTodaySalesObject2OkUnknown(this.rawValue);
  final bool rawValue;
  @override
  bool toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is DashboardControllerGetResponseTodaySalesObject2OkUnknown &&
      other.rawValue == rawValue;
  @override
  int get hashCode =>
      Object.hash(DashboardControllerGetResponseTodaySalesObject2OkUnknown, rawValue);
}
