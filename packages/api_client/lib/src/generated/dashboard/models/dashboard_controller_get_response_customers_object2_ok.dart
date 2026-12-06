enum DashboardControllerGetResponseCustomersObject2OkValue {
  false2(false);

  const DashboardControllerGetResponseCustomersObject2OkValue(this.value);
  final bool value;
}

sealed class DashboardControllerGetResponseCustomersObject2Ok {
  const DashboardControllerGetResponseCustomersObject2Ok();
  static const false2 = DashboardControllerGetResponseCustomersObject2OkKnown(
    DashboardControllerGetResponseCustomersObject2OkValue.false2,
  );
  factory DashboardControllerGetResponseCustomersObject2Ok.fromJson(Object? json) {
    if (!(json is bool)) {
      throw ArgumentError.value(json, "DashboardControllerGetResponseCustomersObject2Ok");
    }
    for (final value in DashboardControllerGetResponseCustomersObject2OkValue.values) {
      if (value.value == json) return DashboardControllerGetResponseCustomersObject2OkKnown(value);
    }
    return DashboardControllerGetResponseCustomersObject2OkUnknown(json);
  }
  bool toJson();
}

final class DashboardControllerGetResponseCustomersObject2OkKnown
    extends DashboardControllerGetResponseCustomersObject2Ok {
  const DashboardControllerGetResponseCustomersObject2OkKnown(this.value);
  final DashboardControllerGetResponseCustomersObject2OkValue value;
  @override
  bool toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is DashboardControllerGetResponseCustomersObject2OkKnown && other.value == value;
  @override
  int get hashCode => Object.hash(DashboardControllerGetResponseCustomersObject2OkKnown, value);
}

final class DashboardControllerGetResponseCustomersObject2OkUnknown
    extends DashboardControllerGetResponseCustomersObject2Ok {
  const DashboardControllerGetResponseCustomersObject2OkUnknown(this.rawValue);
  final bool rawValue;
  @override
  bool toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is DashboardControllerGetResponseCustomersObject2OkUnknown &&
      other.rawValue == rawValue;
  @override
  int get hashCode =>
      Object.hash(DashboardControllerGetResponseCustomersObject2OkUnknown, rawValue);
}
