enum CustomerMergeResponseCustomerTypeValue {
  wholesale("WHOLESALE"),
  retail("RETAIL"),
  walkIn("WALK_IN");

  const CustomerMergeResponseCustomerTypeValue(this.value);
  final String value;
}

sealed class CustomerMergeResponseCustomerType {
  const CustomerMergeResponseCustomerType();
  static const wholesale = CustomerMergeResponseCustomerTypeKnown(
    CustomerMergeResponseCustomerTypeValue.wholesale,
  );
  static const retail = CustomerMergeResponseCustomerTypeKnown(
    CustomerMergeResponseCustomerTypeValue.retail,
  );
  static const walkIn = CustomerMergeResponseCustomerTypeKnown(
    CustomerMergeResponseCustomerTypeValue.walkIn,
  );
  factory CustomerMergeResponseCustomerType.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "CustomerMergeResponseCustomerType");
    }
    for (final value in CustomerMergeResponseCustomerTypeValue.values) {
      if (value.value == json) return CustomerMergeResponseCustomerTypeKnown(value);
    }
    return CustomerMergeResponseCustomerTypeUnknown(json);
  }
  String toJson();
}

final class CustomerMergeResponseCustomerTypeKnown extends CustomerMergeResponseCustomerType {
  const CustomerMergeResponseCustomerTypeKnown(this.value);
  final CustomerMergeResponseCustomerTypeValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is CustomerMergeResponseCustomerTypeKnown && other.value == value;
  @override
  int get hashCode => Object.hash(CustomerMergeResponseCustomerTypeKnown, value);
}

final class CustomerMergeResponseCustomerTypeUnknown extends CustomerMergeResponseCustomerType {
  const CustomerMergeResponseCustomerTypeUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is CustomerMergeResponseCustomerTypeUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(CustomerMergeResponseCustomerTypeUnknown, rawValue);
}
