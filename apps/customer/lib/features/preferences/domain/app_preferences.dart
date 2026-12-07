import 'package:bkdash_l10n/bkdash_l10n.dart';

/// The two UI languages the customer app ships (ADR 007).
enum AppLanguage {
  ar,
  en;

  /// The stored code, or null when the record names a language this build
  /// does not know.
  static AppLanguage? fromCode(String? code) => switch (code) {
    'ar' => AppLanguage.ar,
    'en' => AppLanguage.en,
    _ => null,
  };
}

/// The device's language and numeral choice, as design/03's prefs row holds it.
///
/// The two are independent on purpose: ADR 007 keeps the digits an explicit
/// setting, so an English reader may still prefer Eastern Arabic numerals and
/// an Arabic reader may prefer Western ones.
final class AppPreferences {
  const AppPreferences({
    required this.language,
    required this.numerals,
    required this.languageChosen,
  });

  /// The first launch: Arabic, Western digits, and the chooser still due.
  const AppPreferences.firstRun()
    : language = AppLanguage.ar,
      numerals = NumeralSystem.western,
      languageChosen = false;

  /// A stored or test-built pair; the chooser is behind the user.
  const AppPreferences.chosen({
    this.language = AppLanguage.ar,
    this.numerals = NumeralSystem.western,
  }) : languageChosen = true;

  /// Reads one stored record. An unknown language falls back to Arabic rather
  /// than re-showing the chooser: the record proves the user already chose.
  factory AppPreferences.fromJson(Map<String, Object?> json) {
    return AppPreferences(
      language: AppLanguage.fromCode(json['language'] as String?) ?? AppLanguage.ar,
      numerals: _numerals(json['numerals'] as String?),
      languageChosen: true,
    );
  }

  final AppLanguage language;
  final NumeralSystem numerals;

  /// Whether the first-run chooser was completed. Until it is, the router
  /// sends a signed-out launch to `/language`.
  final bool languageChosen;

  /// The same preferences with a new choice. A choice is what marks the chooser
  /// done, so the result is always `languageChosen`.
  AppPreferences copyWith({AppLanguage? language, NumeralSystem? numerals}) {
    return AppPreferences(
      language: language ?? this.language,
      numerals: numerals ?? this.numerals,
      languageChosen: true,
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'language': language.name,
    'numerals': numerals.name,
  };

  static NumeralSystem _numerals(String? raw) => switch (raw) {
    'easternArabic' => NumeralSystem.easternArabic,
    // A missing or newer value keeps the documented default.
    _ => NumeralSystem.western,
  };

  @override
  bool operator ==(Object other) =>
      other is AppPreferences &&
      other.language == language &&
      other.numerals == numerals &&
      other.languageChosen == languageChosen;

  @override
  int get hashCode => Object.hash(language, numerals, languageChosen);

  @override
  String toString() =>
      'AppPreferences(${language.name}, ${numerals.name}, chosen: $languageChosen)';
}
