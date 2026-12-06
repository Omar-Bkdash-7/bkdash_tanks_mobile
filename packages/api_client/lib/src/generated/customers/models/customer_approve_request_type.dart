enum CustomerApproveRequestTypeValue {
  wholesale("WHOLESALE"),
  retail("RETAIL"),
  walkIn("WALK_IN");

  const CustomerApproveRequestTypeValue(this.value);
  final String value;
}

sealed class CustomerApproveRequestType {
  const CustomerApproveRequestType();
  static const wholesale = CustomerApproveRequestTypeKnown(
    CustomerApproveRequestTypeValue.wholesale,
  );
  static const retail = CustomerApproveRequestTypeKnown(CustomerApproveRequestTypeValue.retail);
  static const walkIn = CustomerApproveRequestTypeKnown(CustomerApproveRequestTypeValue.walkIn);
  factory CustomerApproveRequestType.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "CustomerApproveRequestType");
    }
    for (final value in CustomerApproveRequestTypeValue.values) {
      if (value.value == json) return CustomerApproveRequestTypeKnown(value);
    }
    return CustomerApproveRequestTypeUnknown(json);
  }
  String toJson();
}

final class CustomerApproveRequestTypeKnown extends CustomerApproveRequestType {
  const CustomerApproveRequestTypeKnown(this.value);
  final CustomerApproveRequestTypeValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is CustomerApproveRequestTypeKnown && other.value == value;
  @override
  int get hashCode => Object.hash(CustomerApproveRequestTypeKnown, value);
}

final class CustomerApproveRequestTypeUnknown extends CustomerApproveRequestType {
  const CustomerApproveRequestTypeUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is CustomerApproveRequestTypeUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(CustomerApproveRequestTypeUnknown, rawValue);
}
