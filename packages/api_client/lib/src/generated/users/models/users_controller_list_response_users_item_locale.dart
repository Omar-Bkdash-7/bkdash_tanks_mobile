enum UsersControllerListResponseUsersItemLocaleValue {
  ar("ar"),
  en("en");

  const UsersControllerListResponseUsersItemLocaleValue(this.value);
  final String value;
}

sealed class UsersControllerListResponseUsersItemLocale {
  const UsersControllerListResponseUsersItemLocale();
  static const ar = UsersControllerListResponseUsersItemLocaleKnown(
    UsersControllerListResponseUsersItemLocaleValue.ar,
  );
  static const en = UsersControllerListResponseUsersItemLocaleKnown(
    UsersControllerListResponseUsersItemLocaleValue.en,
  );
  factory UsersControllerListResponseUsersItemLocale.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "UsersControllerListResponseUsersItemLocale");
    }
    for (final value in UsersControllerListResponseUsersItemLocaleValue.values) {
      if (value.value == json) return UsersControllerListResponseUsersItemLocaleKnown(value);
    }
    return UsersControllerListResponseUsersItemLocaleUnknown(json);
  }
  String toJson();
}

final class UsersControllerListResponseUsersItemLocaleKnown
    extends UsersControllerListResponseUsersItemLocale {
  const UsersControllerListResponseUsersItemLocaleKnown(this.value);
  final UsersControllerListResponseUsersItemLocaleValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is UsersControllerListResponseUsersItemLocaleKnown && other.value == value;
  @override
  int get hashCode => Object.hash(UsersControllerListResponseUsersItemLocaleKnown, value);
}

final class UsersControllerListResponseUsersItemLocaleUnknown
    extends UsersControllerListResponseUsersItemLocale {
  const UsersControllerListResponseUsersItemLocaleUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is UsersControllerListResponseUsersItemLocaleUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(UsersControllerListResponseUsersItemLocaleUnknown, rawValue);
}
