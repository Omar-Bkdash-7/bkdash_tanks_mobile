enum MeControllerMeResponseProvisioningValue {
  pending("PENDING"),
  ready("READY");

  const MeControllerMeResponseProvisioningValue(this.value);
  final String value;
}

sealed class MeControllerMeResponseProvisioning {
  const MeControllerMeResponseProvisioning();
  static const pending = MeControllerMeResponseProvisioningKnown(
    MeControllerMeResponseProvisioningValue.pending,
  );
  static const ready = MeControllerMeResponseProvisioningKnown(
    MeControllerMeResponseProvisioningValue.ready,
  );
  factory MeControllerMeResponseProvisioning.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "MeControllerMeResponseProvisioning");
    }
    for (final value in MeControllerMeResponseProvisioningValue.values) {
      if (value.value == json) return MeControllerMeResponseProvisioningKnown(value);
    }
    return MeControllerMeResponseProvisioningUnknown(json);
  }
  String toJson();
}

final class MeControllerMeResponseProvisioningKnown extends MeControllerMeResponseProvisioning {
  const MeControllerMeResponseProvisioningKnown(this.value);
  final MeControllerMeResponseProvisioningValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is MeControllerMeResponseProvisioningKnown && other.value == value;
  @override
  int get hashCode => Object.hash(MeControllerMeResponseProvisioningKnown, value);
}

final class MeControllerMeResponseProvisioningUnknown extends MeControllerMeResponseProvisioning {
  const MeControllerMeResponseProvisioningUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is MeControllerMeResponseProvisioningUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(MeControllerMeResponseProvisioningUnknown, rawValue);
}
