enum CustomerApproveRequestLocaleValue {
  ar("ar"),
  en("en");

  const CustomerApproveRequestLocaleValue(this.value);
  final String value;
}

sealed class CustomerApproveRequestLocale {
  const CustomerApproveRequestLocale();
  static const ar = CustomerApproveRequestLocaleKnown(CustomerApproveRequestLocaleValue.ar);
  static const en = CustomerApproveRequestLocaleKnown(CustomerApproveRequestLocaleValue.en);
  factory CustomerApproveRequestLocale.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "CustomerApproveRequestLocale");
    }
    for (final value in CustomerApproveRequestLocaleValue.values) {
      if (value.value == json) return CustomerApproveRequestLocaleKnown(value);
    }
    return CustomerApproveRequestLocaleUnknown(json);
  }
  String toJson();
}

final class CustomerApproveRequestLocaleKnown extends CustomerApproveRequestLocale {
  const CustomerApproveRequestLocaleKnown(this.value);
  final CustomerApproveRequestLocaleValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is CustomerApproveRequestLocaleKnown && other.value == value;
  @override
  int get hashCode => Object.hash(CustomerApproveRequestLocaleKnown, value);
}

final class CustomerApproveRequestLocaleUnknown extends CustomerApproveRequestLocale {
  const CustomerApproveRequestLocaleUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is CustomerApproveRequestLocaleUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(CustomerApproveRequestLocaleUnknown, rawValue);
}
