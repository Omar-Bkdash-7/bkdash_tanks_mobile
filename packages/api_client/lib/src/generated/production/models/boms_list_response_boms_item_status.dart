enum BomsListResponseBomsItemStatusValue {
  draft("DRAFT"),
  active("ACTIVE"),
  archived("ARCHIVED");

  const BomsListResponseBomsItemStatusValue(this.value);
  final String value;
}

sealed class BomsListResponseBomsItemStatus {
  const BomsListResponseBomsItemStatus();
  static const draft = BomsListResponseBomsItemStatusKnown(
    BomsListResponseBomsItemStatusValue.draft,
  );
  static const active = BomsListResponseBomsItemStatusKnown(
    BomsListResponseBomsItemStatusValue.active,
  );
  static const archived = BomsListResponseBomsItemStatusKnown(
    BomsListResponseBomsItemStatusValue.archived,
  );
  factory BomsListResponseBomsItemStatus.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "BomsListResponseBomsItemStatus");
    }
    for (final value in BomsListResponseBomsItemStatusValue.values) {
      if (value.value == json) return BomsListResponseBomsItemStatusKnown(value);
    }
    return BomsListResponseBomsItemStatusUnknown(json);
  }
  String toJson();
}

final class BomsListResponseBomsItemStatusKnown extends BomsListResponseBomsItemStatus {
  const BomsListResponseBomsItemStatusKnown(this.value);
  final BomsListResponseBomsItemStatusValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is BomsListResponseBomsItemStatusKnown && other.value == value;
  @override
  int get hashCode => Object.hash(BomsListResponseBomsItemStatusKnown, value);
}

final class BomsListResponseBomsItemStatusUnknown extends BomsListResponseBomsItemStatus {
  const BomsListResponseBomsItemStatusUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is BomsListResponseBomsItemStatusUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(BomsListResponseBomsItemStatusUnknown, rawValue);
}
