enum CustomerCreateResponseCustomerTypeValue {
  wholesale("WHOLESALE"),
  retail("RETAIL"),
  walkIn("WALK_IN");

  const CustomerCreateResponseCustomerTypeValue(this.value);
  final String value;
}

sealed class CustomerCreateResponseCustomerType {
  const CustomerCreateResponseCustomerType();
  static const wholesale = CustomerCreateResponseCustomerTypeKnown(
    CustomerCreateResponseCustomerTypeValue.wholesale,
  );
  static const retail = CustomerCreateResponseCustomerTypeKnown(
    CustomerCreateResponseCustomerTypeValue.retail,
  );
  static const walkIn = CustomerCreateResponseCustomerTypeKnown(
    CustomerCreateResponseCustomerTypeValue.walkIn,
  );
  factory CustomerCreateResponseCustomerType.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "CustomerCreateResponseCustomerType");
    }
    for (final value in CustomerCreateResponseCustomerTypeValue.values) {
      if (value.value == json) return CustomerCreateResponseCustomerTypeKnown(value);
    }
    return CustomerCreateResponseCustomerTypeUnknown(json);
  }
  String toJson();
}

final class CustomerCreateResponseCustomerTypeKnown extends CustomerCreateResponseCustomerType {
  const CustomerCreateResponseCustomerTypeKnown(this.value);
  final CustomerCreateResponseCustomerTypeValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is CustomerCreateResponseCustomerTypeKnown && other.value == value;
  @override
  int get hashCode => Object.hash(CustomerCreateResponseCustomerTypeKnown, value);
}

final class CustomerCreateResponseCustomerTypeUnknown extends CustomerCreateResponseCustomerType {
  const CustomerCreateResponseCustomerTypeUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is CustomerCreateResponseCustomerTypeUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(CustomerCreateResponseCustomerTypeUnknown, rawValue);
}
