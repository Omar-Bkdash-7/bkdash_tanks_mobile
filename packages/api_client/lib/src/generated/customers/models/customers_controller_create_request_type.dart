enum CustomersControllerCreateRequestTypeValue {
  wholesale("WHOLESALE"),
  retail("RETAIL"),
  walkIn("WALK_IN");

  const CustomersControllerCreateRequestTypeValue(this.value);
  final String value;
}

sealed class CustomersControllerCreateRequestType {
  const CustomersControllerCreateRequestType();
  static const wholesale = CustomersControllerCreateRequestTypeKnown(
    CustomersControllerCreateRequestTypeValue.wholesale,
  );
  static const retail = CustomersControllerCreateRequestTypeKnown(
    CustomersControllerCreateRequestTypeValue.retail,
  );
  static const walkIn = CustomersControllerCreateRequestTypeKnown(
    CustomersControllerCreateRequestTypeValue.walkIn,
  );
  factory CustomersControllerCreateRequestType.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "CustomersControllerCreateRequestType");
    }
    for (final value in CustomersControllerCreateRequestTypeValue.values) {
      if (value.value == json) return CustomersControllerCreateRequestTypeKnown(value);
    }
    return CustomersControllerCreateRequestTypeUnknown(json);
  }
  String toJson();
}

final class CustomersControllerCreateRequestTypeKnown extends CustomersControllerCreateRequestType {
  const CustomersControllerCreateRequestTypeKnown(this.value);
  final CustomersControllerCreateRequestTypeValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is CustomersControllerCreateRequestTypeKnown && other.value == value;
  @override
  int get hashCode => Object.hash(CustomersControllerCreateRequestTypeKnown, value);
}

final class CustomersControllerCreateRequestTypeUnknown
    extends CustomersControllerCreateRequestType {
  const CustomersControllerCreateRequestTypeUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is CustomersControllerCreateRequestTypeUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(CustomersControllerCreateRequestTypeUnknown, rawValue);
}
