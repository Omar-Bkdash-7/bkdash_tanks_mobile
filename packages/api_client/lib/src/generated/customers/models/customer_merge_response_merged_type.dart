enum CustomerMergeResponseMergedTypeValue {
  wholesale("WHOLESALE"),
  retail("RETAIL"),
  walkIn("WALK_IN");

  const CustomerMergeResponseMergedTypeValue(this.value);
  final String value;
}

sealed class CustomerMergeResponseMergedType {
  const CustomerMergeResponseMergedType();
  static const wholesale = CustomerMergeResponseMergedTypeKnown(
    CustomerMergeResponseMergedTypeValue.wholesale,
  );
  static const retail = CustomerMergeResponseMergedTypeKnown(
    CustomerMergeResponseMergedTypeValue.retail,
  );
  static const walkIn = CustomerMergeResponseMergedTypeKnown(
    CustomerMergeResponseMergedTypeValue.walkIn,
  );
  factory CustomerMergeResponseMergedType.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "CustomerMergeResponseMergedType");
    }
    for (final value in CustomerMergeResponseMergedTypeValue.values) {
      if (value.value == json) return CustomerMergeResponseMergedTypeKnown(value);
    }
    return CustomerMergeResponseMergedTypeUnknown(json);
  }
  String toJson();
}

final class CustomerMergeResponseMergedTypeKnown extends CustomerMergeResponseMergedType {
  const CustomerMergeResponseMergedTypeKnown(this.value);
  final CustomerMergeResponseMergedTypeValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is CustomerMergeResponseMergedTypeKnown && other.value == value;
  @override
  int get hashCode => Object.hash(CustomerMergeResponseMergedTypeKnown, value);
}

final class CustomerMergeResponseMergedTypeUnknown extends CustomerMergeResponseMergedType {
  const CustomerMergeResponseMergedTypeUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is CustomerMergeResponseMergedTypeUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(CustomerMergeResponseMergedTypeUnknown, rawValue);
}
