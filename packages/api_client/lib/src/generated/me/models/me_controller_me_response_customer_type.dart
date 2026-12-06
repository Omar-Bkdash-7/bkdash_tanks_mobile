enum MeControllerMeResponseCustomerTypeValue {
  wholesale("WHOLESALE"),
  retail("RETAIL"),
  walkIn("WALK_IN");

  const MeControllerMeResponseCustomerTypeValue(this.value);
  final String value;
}

sealed class MeControllerMeResponseCustomerType {
  const MeControllerMeResponseCustomerType();
  static const wholesale = MeControllerMeResponseCustomerTypeKnown(
    MeControllerMeResponseCustomerTypeValue.wholesale,
  );
  static const retail = MeControllerMeResponseCustomerTypeKnown(
    MeControllerMeResponseCustomerTypeValue.retail,
  );
  static const walkIn = MeControllerMeResponseCustomerTypeKnown(
    MeControllerMeResponseCustomerTypeValue.walkIn,
  );
  factory MeControllerMeResponseCustomerType.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "MeControllerMeResponseCustomerType");
    }
    for (final value in MeControllerMeResponseCustomerTypeValue.values) {
      if (value.value == json) return MeControllerMeResponseCustomerTypeKnown(value);
    }
    return MeControllerMeResponseCustomerTypeUnknown(json);
  }
  String toJson();
}

final class MeControllerMeResponseCustomerTypeKnown extends MeControllerMeResponseCustomerType {
  const MeControllerMeResponseCustomerTypeKnown(this.value);
  final MeControllerMeResponseCustomerTypeValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is MeControllerMeResponseCustomerTypeKnown && other.value == value;
  @override
  int get hashCode => Object.hash(MeControllerMeResponseCustomerTypeKnown, value);
}

final class MeControllerMeResponseCustomerTypeUnknown extends MeControllerMeResponseCustomerType {
  const MeControllerMeResponseCustomerTypeUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is MeControllerMeResponseCustomerTypeUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(MeControllerMeResponseCustomerTypeUnknown, rawValue);
}
