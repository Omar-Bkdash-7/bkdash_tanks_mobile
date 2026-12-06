enum UsersControllerCreateRequestLocaleValue {
  ar("ar"),
  en("en");

  const UsersControllerCreateRequestLocaleValue(this.value);
  final String value;
}

sealed class UsersControllerCreateRequestLocale {
  const UsersControllerCreateRequestLocale();
  static const ar = UsersControllerCreateRequestLocaleKnown(
    UsersControllerCreateRequestLocaleValue.ar,
  );
  static const en = UsersControllerCreateRequestLocaleKnown(
    UsersControllerCreateRequestLocaleValue.en,
  );
  factory UsersControllerCreateRequestLocale.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "UsersControllerCreateRequestLocale");
    }
    for (final value in UsersControllerCreateRequestLocaleValue.values) {
      if (value.value == json) return UsersControllerCreateRequestLocaleKnown(value);
    }
    return UsersControllerCreateRequestLocaleUnknown(json);
  }
  String toJson();
}

final class UsersControllerCreateRequestLocaleKnown extends UsersControllerCreateRequestLocale {
  const UsersControllerCreateRequestLocaleKnown(this.value);
  final UsersControllerCreateRequestLocaleValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is UsersControllerCreateRequestLocaleKnown && other.value == value;
  @override
  int get hashCode => Object.hash(UsersControllerCreateRequestLocaleKnown, value);
}

final class UsersControllerCreateRequestLocaleUnknown extends UsersControllerCreateRequestLocale {
  const UsersControllerCreateRequestLocaleUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is UsersControllerCreateRequestLocaleUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(UsersControllerCreateRequestLocaleUnknown, rawValue);
}
