enum MeControllerOrdersStatusValue {
  draft("DRAFT"),
  requested("REQUESTED"),
  confirmed("CONFIRMED"),
  partiallyInvoiced("PARTIALLY_INVOICED"),
  invoiced("INVOICED"),
  cancelled("CANCELLED"),
  rejected("REJECTED");

  const MeControllerOrdersStatusValue(this.value);
  final String value;
}

sealed class MeControllerOrdersStatus {
  const MeControllerOrdersStatus();
  static const draft = MeControllerOrdersStatusKnown(MeControllerOrdersStatusValue.draft);
  static const requested = MeControllerOrdersStatusKnown(MeControllerOrdersStatusValue.requested);
  static const confirmed = MeControllerOrdersStatusKnown(MeControllerOrdersStatusValue.confirmed);
  static const partiallyInvoiced = MeControllerOrdersStatusKnown(
    MeControllerOrdersStatusValue.partiallyInvoiced,
  );
  static const invoiced = MeControllerOrdersStatusKnown(MeControllerOrdersStatusValue.invoiced);
  static const cancelled = MeControllerOrdersStatusKnown(MeControllerOrdersStatusValue.cancelled);
  static const rejected = MeControllerOrdersStatusKnown(MeControllerOrdersStatusValue.rejected);
  factory MeControllerOrdersStatus.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "MeControllerOrdersStatus");
    }
    for (final value in MeControllerOrdersStatusValue.values) {
      if (value.value == json) return MeControllerOrdersStatusKnown(value);
    }
    return MeControllerOrdersStatusUnknown(json);
  }
  String toJson();
}

final class MeControllerOrdersStatusKnown extends MeControllerOrdersStatus {
  const MeControllerOrdersStatusKnown(this.value);
  final MeControllerOrdersStatusValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) => other is MeControllerOrdersStatusKnown && other.value == value;
  @override
  int get hashCode => Object.hash(MeControllerOrdersStatusKnown, value);
}

final class MeControllerOrdersStatusUnknown extends MeControllerOrdersStatus {
  const MeControllerOrdersStatusUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is MeControllerOrdersStatusUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(MeControllerOrdersStatusUnknown, rawValue);
}
