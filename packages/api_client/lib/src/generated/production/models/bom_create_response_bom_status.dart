enum BomCreateResponseBomStatusValue {
  draft("DRAFT"),
  active("ACTIVE"),
  archived("ARCHIVED");

  const BomCreateResponseBomStatusValue(this.value);
  final String value;
}

sealed class BomCreateResponseBomStatus {
  const BomCreateResponseBomStatus();
  static const draft = BomCreateResponseBomStatusKnown(BomCreateResponseBomStatusValue.draft);
  static const active = BomCreateResponseBomStatusKnown(BomCreateResponseBomStatusValue.active);
  static const archived = BomCreateResponseBomStatusKnown(BomCreateResponseBomStatusValue.archived);
  factory BomCreateResponseBomStatus.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "BomCreateResponseBomStatus");
    }
    for (final value in BomCreateResponseBomStatusValue.values) {
      if (value.value == json) return BomCreateResponseBomStatusKnown(value);
    }
    return BomCreateResponseBomStatusUnknown(json);
  }
  String toJson();
}

final class BomCreateResponseBomStatusKnown extends BomCreateResponseBomStatus {
  const BomCreateResponseBomStatusKnown(this.value);
  final BomCreateResponseBomStatusValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is BomCreateResponseBomStatusKnown && other.value == value;
  @override
  int get hashCode => Object.hash(BomCreateResponseBomStatusKnown, value);
}

final class BomCreateResponseBomStatusUnknown extends BomCreateResponseBomStatus {
  const BomCreateResponseBomStatusUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is BomCreateResponseBomStatusUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(BomCreateResponseBomStatusUnknown, rawValue);
}
