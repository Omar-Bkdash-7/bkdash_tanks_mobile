enum ReturnsControllerListStatusValue {
  draft("DRAFT"),
  confirmed("CONFIRMED"),
  cancelled("CANCELLED");

  const ReturnsControllerListStatusValue(this.value);
  final String value;
}

sealed class ReturnsControllerListStatus {
  const ReturnsControllerListStatus();
  static const draft = ReturnsControllerListStatusKnown(ReturnsControllerListStatusValue.draft);
  static const confirmed = ReturnsControllerListStatusKnown(
    ReturnsControllerListStatusValue.confirmed,
  );
  static const cancelled = ReturnsControllerListStatusKnown(
    ReturnsControllerListStatusValue.cancelled,
  );
  factory ReturnsControllerListStatus.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "ReturnsControllerListStatus");
    }
    for (final value in ReturnsControllerListStatusValue.values) {
      if (value.value == json) return ReturnsControllerListStatusKnown(value);
    }
    return ReturnsControllerListStatusUnknown(json);
  }
  String toJson();
}

final class ReturnsControllerListStatusKnown extends ReturnsControllerListStatus {
  const ReturnsControllerListStatusKnown(this.value);
  final ReturnsControllerListStatusValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is ReturnsControllerListStatusKnown && other.value == value;
  @override
  int get hashCode => Object.hash(ReturnsControllerListStatusKnown, value);
}

final class ReturnsControllerListStatusUnknown extends ReturnsControllerListStatus {
  const ReturnsControllerListStatusUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is ReturnsControllerListStatusUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(ReturnsControllerListStatusUnknown, rawValue);
}
