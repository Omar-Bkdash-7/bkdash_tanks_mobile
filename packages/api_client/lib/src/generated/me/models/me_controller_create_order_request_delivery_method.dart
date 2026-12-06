enum MeControllerCreateOrderRequestDeliveryMethodValue {
  pickup("PICKUP"),
  delivery("DELIVERY");

  const MeControllerCreateOrderRequestDeliveryMethodValue(this.value);
  final String value;
}

sealed class MeControllerCreateOrderRequestDeliveryMethod {
  const MeControllerCreateOrderRequestDeliveryMethod();
  static const pickup = MeControllerCreateOrderRequestDeliveryMethodKnown(
    MeControllerCreateOrderRequestDeliveryMethodValue.pickup,
  );
  static const delivery = MeControllerCreateOrderRequestDeliveryMethodKnown(
    MeControllerCreateOrderRequestDeliveryMethodValue.delivery,
  );
  factory MeControllerCreateOrderRequestDeliveryMethod.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "MeControllerCreateOrderRequestDeliveryMethod");
    }
    for (final value in MeControllerCreateOrderRequestDeliveryMethodValue.values) {
      if (value.value == json) return MeControllerCreateOrderRequestDeliveryMethodKnown(value);
    }
    return MeControllerCreateOrderRequestDeliveryMethodUnknown(json);
  }
  String toJson();
}

final class MeControllerCreateOrderRequestDeliveryMethodKnown
    extends MeControllerCreateOrderRequestDeliveryMethod {
  const MeControllerCreateOrderRequestDeliveryMethodKnown(this.value);
  final MeControllerCreateOrderRequestDeliveryMethodValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is MeControllerCreateOrderRequestDeliveryMethodKnown && other.value == value;
  @override
  int get hashCode => Object.hash(MeControllerCreateOrderRequestDeliveryMethodKnown, value);
}

final class MeControllerCreateOrderRequestDeliveryMethodUnknown
    extends MeControllerCreateOrderRequestDeliveryMethod {
  const MeControllerCreateOrderRequestDeliveryMethodUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is MeControllerCreateOrderRequestDeliveryMethodUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(MeControllerCreateOrderRequestDeliveryMethodUnknown, rawValue);
}
