enum DashboardControllerGetResponseSuppliersObject2OkValue {
  false2(false);

  const DashboardControllerGetResponseSuppliersObject2OkValue(this.value);
  final bool value;
}

sealed class DashboardControllerGetResponseSuppliersObject2Ok {
  const DashboardControllerGetResponseSuppliersObject2Ok();
  static const false2 = DashboardControllerGetResponseSuppliersObject2OkKnown(
    DashboardControllerGetResponseSuppliersObject2OkValue.false2,
  );
  factory DashboardControllerGetResponseSuppliersObject2Ok.fromJson(Object? json) {
    if (!(json is bool)) {
      throw ArgumentError.value(json, "DashboardControllerGetResponseSuppliersObject2Ok");
    }
    for (final value in DashboardControllerGetResponseSuppliersObject2OkValue.values) {
      if (value.value == json) return DashboardControllerGetResponseSuppliersObject2OkKnown(value);
    }
    return DashboardControllerGetResponseSuppliersObject2OkUnknown(json);
  }
  bool toJson();
}

final class DashboardControllerGetResponseSuppliersObject2OkKnown
    extends DashboardControllerGetResponseSuppliersObject2Ok {
  const DashboardControllerGetResponseSuppliersObject2OkKnown(this.value);
  final DashboardControllerGetResponseSuppliersObject2OkValue value;
  @override
  bool toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is DashboardControllerGetResponseSuppliersObject2OkKnown && other.value == value;
  @override
  int get hashCode => Object.hash(DashboardControllerGetResponseSuppliersObject2OkKnown, value);
}

final class DashboardControllerGetResponseSuppliersObject2OkUnknown
    extends DashboardControllerGetResponseSuppliersObject2Ok {
  const DashboardControllerGetResponseSuppliersObject2OkUnknown(this.rawValue);
  final bool rawValue;
  @override
  bool toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is DashboardControllerGetResponseSuppliersObject2OkUnknown &&
      other.rawValue == rawValue;
  @override
  int get hashCode =>
      Object.hash(DashboardControllerGetResponseSuppliersObject2OkUnknown, rawValue);
}
