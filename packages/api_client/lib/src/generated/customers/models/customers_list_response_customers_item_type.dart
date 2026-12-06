enum CustomersListResponseCustomersItemTypeValue {
  wholesale("WHOLESALE"),
  retail("RETAIL"),
  walkIn("WALK_IN");

  const CustomersListResponseCustomersItemTypeValue(this.value);
  final String value;
}

sealed class CustomersListResponseCustomersItemType {
  const CustomersListResponseCustomersItemType();
  static const wholesale = CustomersListResponseCustomersItemTypeKnown(
    CustomersListResponseCustomersItemTypeValue.wholesale,
  );
  static const retail = CustomersListResponseCustomersItemTypeKnown(
    CustomersListResponseCustomersItemTypeValue.retail,
  );
  static const walkIn = CustomersListResponseCustomersItemTypeKnown(
    CustomersListResponseCustomersItemTypeValue.walkIn,
  );
  factory CustomersListResponseCustomersItemType.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "CustomersListResponseCustomersItemType");
    }
    for (final value in CustomersListResponseCustomersItemTypeValue.values) {
      if (value.value == json) return CustomersListResponseCustomersItemTypeKnown(value);
    }
    return CustomersListResponseCustomersItemTypeUnknown(json);
  }
  String toJson();
}

final class CustomersListResponseCustomersItemTypeKnown
    extends CustomersListResponseCustomersItemType {
  const CustomersListResponseCustomersItemTypeKnown(this.value);
  final CustomersListResponseCustomersItemTypeValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is CustomersListResponseCustomersItemTypeKnown && other.value == value;
  @override
  int get hashCode => Object.hash(CustomersListResponseCustomersItemTypeKnown, value);
}

final class CustomersListResponseCustomersItemTypeUnknown
    extends CustomersListResponseCustomersItemType {
  const CustomersListResponseCustomersItemTypeUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is CustomersListResponseCustomersItemTypeUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(CustomersListResponseCustomersItemTypeUnknown, rawValue);
}
