enum MeControllerDeleteMeResponseOkValue {
  true2(true);

  const MeControllerDeleteMeResponseOkValue(this.value);
  final bool value;
}

sealed class MeControllerDeleteMeResponseOk {
  const MeControllerDeleteMeResponseOk();
  static const true2 = MeControllerDeleteMeResponseOkKnown(
    MeControllerDeleteMeResponseOkValue.true2,
  );
  factory MeControllerDeleteMeResponseOk.fromJson(Object? json) {
    if (!(json is bool)) {
      throw ArgumentError.value(json, "MeControllerDeleteMeResponseOk");
    }
    for (final value in MeControllerDeleteMeResponseOkValue.values) {
      if (value.value == json) return MeControllerDeleteMeResponseOkKnown(value);
    }
    return MeControllerDeleteMeResponseOkUnknown(json);
  }
  bool toJson();
}

final class MeControllerDeleteMeResponseOkKnown extends MeControllerDeleteMeResponseOk {
  const MeControllerDeleteMeResponseOkKnown(this.value);
  final MeControllerDeleteMeResponseOkValue value;
  @override
  bool toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is MeControllerDeleteMeResponseOkKnown && other.value == value;
  @override
  int get hashCode => Object.hash(MeControllerDeleteMeResponseOkKnown, value);
}

final class MeControllerDeleteMeResponseOkUnknown extends MeControllerDeleteMeResponseOk {
  const MeControllerDeleteMeResponseOkUnknown(this.rawValue);
  final bool rawValue;
  @override
  bool toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is MeControllerDeleteMeResponseOkUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(MeControllerDeleteMeResponseOkUnknown, rawValue);
}
