enum CustomerUpdateRequestTypeValue {
  wholesale("WHOLESALE"),
  retail("RETAIL"),
  walkIn("WALK_IN");

  const CustomerUpdateRequestTypeValue(this.value);
  final String value;
}

sealed class CustomerUpdateRequestType {
  const CustomerUpdateRequestType();
  static const wholesale = CustomerUpdateRequestTypeKnown(CustomerUpdateRequestTypeValue.wholesale);
  static const retail = CustomerUpdateRequestTypeKnown(CustomerUpdateRequestTypeValue.retail);
  static const walkIn = CustomerUpdateRequestTypeKnown(CustomerUpdateRequestTypeValue.walkIn);
  factory CustomerUpdateRequestType.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "CustomerUpdateRequestType");
    }
    for (final value in CustomerUpdateRequestTypeValue.values) {
      if (value.value == json) return CustomerUpdateRequestTypeKnown(value);
    }
    return CustomerUpdateRequestTypeUnknown(json);
  }
  String toJson();
}

final class CustomerUpdateRequestTypeKnown extends CustomerUpdateRequestType {
  const CustomerUpdateRequestTypeKnown(this.value);
  final CustomerUpdateRequestTypeValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) => other is CustomerUpdateRequestTypeKnown && other.value == value;
  @override
  int get hashCode => Object.hash(CustomerUpdateRequestTypeKnown, value);
}

final class CustomerUpdateRequestTypeUnknown extends CustomerUpdateRequestType {
  const CustomerUpdateRequestTypeUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is CustomerUpdateRequestTypeUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(CustomerUpdateRequestTypeUnknown, rawValue);
}
