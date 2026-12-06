enum InvoicesControllerCreateRequestDeliveryMethodValue {
  pickup("PICKUP"),
  delivery("DELIVERY");

  const InvoicesControllerCreateRequestDeliveryMethodValue(this.value);
  final String value;
}

sealed class InvoicesControllerCreateRequestDeliveryMethod {
  const InvoicesControllerCreateRequestDeliveryMethod();
  static const pickup = InvoicesControllerCreateRequestDeliveryMethodKnown(
    InvoicesControllerCreateRequestDeliveryMethodValue.pickup,
  );
  static const delivery = InvoicesControllerCreateRequestDeliveryMethodKnown(
    InvoicesControllerCreateRequestDeliveryMethodValue.delivery,
  );
  factory InvoicesControllerCreateRequestDeliveryMethod.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "InvoicesControllerCreateRequestDeliveryMethod");
    }
    for (final value in InvoicesControllerCreateRequestDeliveryMethodValue.values) {
      if (value.value == json) return InvoicesControllerCreateRequestDeliveryMethodKnown(value);
    }
    return InvoicesControllerCreateRequestDeliveryMethodUnknown(json);
  }
  String toJson();
}

final class InvoicesControllerCreateRequestDeliveryMethodKnown
    extends InvoicesControllerCreateRequestDeliveryMethod {
  const InvoicesControllerCreateRequestDeliveryMethodKnown(this.value);
  final InvoicesControllerCreateRequestDeliveryMethodValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is InvoicesControllerCreateRequestDeliveryMethodKnown && other.value == value;
  @override
  int get hashCode => Object.hash(InvoicesControllerCreateRequestDeliveryMethodKnown, value);
}

final class InvoicesControllerCreateRequestDeliveryMethodUnknown
    extends InvoicesControllerCreateRequestDeliveryMethod {
  const InvoicesControllerCreateRequestDeliveryMethodUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is InvoicesControllerCreateRequestDeliveryMethodUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(InvoicesControllerCreateRequestDeliveryMethodUnknown, rawValue);
}
