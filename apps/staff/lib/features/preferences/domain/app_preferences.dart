import 'app_lock_preferences.dart';

/// The two UI languages the customer app ships (ADR 007 revision).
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

  /// The language a device asks for, narrowed to the two this build ships.
  ///
  /// The device language is the first-launch default: an Arabic phone starts
  /// in Arabic, every other phone starts in English. The value is persisted
  /// once the first run completes, so a later device change cannot switch the
  /// UI under the user; the settings screen changes it explicitly.
  static AppLanguage fromDevice(String languageCode) =>
      languageCode.toLowerCase() == 'ar' ? AppLanguage.ar : AppLanguage.en;
}

/// How the app picks light or dark colours.
///
/// [system] is the first-launch default and follows the device; [light] and
/// [dark] are the explicit overrides offered by the settings screen. The value
/// is a preference, not a style: [BkdTheme] already ships both palettes.
enum AppTheme {
  system,
  light,
  dark;

  /// The stored code, or null when the record names a mode this build does
  /// not know.
  static AppTheme? fromCode(String? code) => switch (code) {
    'system' => AppTheme.system,
    'light' => AppTheme.light,
    'dark' => AppTheme.dark,
    _ => null,
  };
}

/// The device preferences design/03 keeps in plain storage.
///
/// [language] is the UI language, [theme] the light/dark choice,
/// [onboardingSeen] the first-run flag the router reads and [appLock] the
/// device-credential lock the settings screen controls. Numerals are not a
/// preference: every formatter uses Latin digits (`0-9`) in every language.
final class AppPreferences {
  const AppPreferences({
    required this.language,
    required this.theme,
    required this.onboardingSeen,
    this.appLock = AppLockPreferences.defaults,
  });

  /// A first launch: the device language, the device theme and onboarding
  /// still due.
  const AppPreferences.firstRun({required this.language})
    : theme = AppTheme.system,
      onboardingSeen = false,
      appLock = AppLockPreferences.defaults;

  /// A stored or test-built record; the first run is behind the user.
  const AppPreferences.chosen({
    this.language = AppLanguage.ar,
    this.theme = AppTheme.system,
    this.onboardingSeen = true,
    this.appLock = AppLockPreferences.defaults,
  });

  /// Reads one stored record.
  ///
  /// A record without [onboardingSeen] predates C1.6; it was written by the
  /// old language chooser, so the user has already completed a first run and
  /// must not be shown onboarding again. An unknown language or theme falls
  /// back to the documented default without re-showing onboarding: the record
  /// proves the first run is done.
  factory AppPreferences.fromJson(Map<String, Object?> json) {
    return AppPreferences(
      language: AppLanguage.fromCode(json['language'] as String?) ?? AppLanguage.en,
      theme: AppTheme.fromCode(json['theme'] as String?) ?? AppTheme.system,
      onboardingSeen: json['onboardingSeen'] as bool? ?? true,
      appLock: AppLockPreferences.fromJson(
        json['appLock'] is Map<String, Object?>
            ? json['appLock']! as Map<String, Object?>
            : const <String, Object?>{},
      ),
    );
  }

  final AppLanguage language;

  /// The light/dark choice; [AppTheme.system] follows the device.
  final AppTheme theme;

  /// Whether the first-run onboarding was completed or skipped.
  final bool onboardingSeen;

  /// The device-credential lock: whether it is on, and after how long.
  final AppLockPreferences appLock;

  /// The same preferences with a new language, theme, onboarding state or lock.
  AppPreferences copyWith({
    AppLanguage? language,
    AppTheme? theme,
    bool? onboardingSeen,
    AppLockPreferences? appLock,
  }) {
    return AppPreferences(
      language: language ?? this.language,
      theme: theme ?? this.theme,
      onboardingSeen: onboardingSeen ?? this.onboardingSeen,
      appLock: appLock ?? this.appLock,
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'language': language.name,
    'theme': theme.name,
    'onboardingSeen': onboardingSeen,
    'appLock': appLock.toJson(),
  };

  @override
  bool operator ==(Object other) =>
      other is AppPreferences &&
      other.language == language &&
      other.theme == theme &&
      other.onboardingSeen == onboardingSeen &&
      other.appLock == appLock;

  @override
  int get hashCode => Object.hash(language, theme, onboardingSeen, appLock);

  @override
  String toString() =>
      'AppPreferences(${language.name}, ${theme.name}, onboarding: $onboardingSeen, $appLock)';
}
