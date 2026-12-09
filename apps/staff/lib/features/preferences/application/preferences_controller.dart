import 'dart:ui';

import 'package:bkdash_core/bkdash_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../data/preferences_store.dart';
import '../domain/app_lock_preferences.dart';
import '../domain/app_preferences.dart';

/// The platform store the app writes; a test overrides it with an in-memory
/// one, so no widget test needs a preference channel.
final preferencesStoreProvider = Provider<PreferencesStore>((ref) {
  return SharedPreferencesStore();
});

/// The language the device asks for, narrowed to the two this build ships.
///
/// It is a provider rather than a direct `PlatformDispatcher` read so a test
/// can pin the first launch to Arabic or English without touching the host
/// platform.
final deviceLanguageProvider = Provider<AppLanguage>((ref) {
  return AppLanguage.fromDevice(PlatformDispatcher.instance.locale.languageCode);
});

/// The language, theme and first-run state every screen reads.
///
/// [BkdashStaffApp] awaits [PreferencesController.load] behind the splash, so
/// the first real screen already has the right language and palette. Until a
/// record exists, the device language, the device theme and onboarding are the
/// defaults.
final preferencesProvider = NotifierProvider<PreferencesController, AppPreferences>(
  PreferencesController.new,
);

final class PreferencesController extends Notifier<AppPreferences> {
  @override
  AppPreferences build() => AppPreferences.firstRun(language: ref.read(deviceLanguageProvider));

  /// Reads the stored record; a storage failure keeps the defaults and is
  /// logged rather than turning into a startup failure.
  Future<void> load() async {
    try {
      final stored = await ref.read(preferencesStoreProvider).read();
      if (stored != null) state = stored;
    } on Object catch (error, stackTrace) {
      ref
          .read(loggerProvider)
          .log(
            LogLevel.warning,
            'could not read the device preferences; using the defaults',
            error: error,
            stackTrace: stackTrace,
          );
    }
  }

  /// Applies a change and persists it. The first run does not call this: its
  /// language and theme are already the device's.
  Future<void> save({
    AppLanguage? language,
    AppTheme? theme,
    bool? onboardingSeen,
    AppLockPreferences? appLock,
  }) {
    return _save(
      state.copyWith(
        language: language,
        theme: theme,
        onboardingSeen: onboardingSeen,
        appLock: appLock,
      ),
    );
  }

  /// Changes the UI language from the settings screen.
  Future<void> setLanguage(AppLanguage language) => save(language: language);

  /// Changes the light/dark mode from the settings screen.
  Future<void> setTheme(AppTheme theme) => save(theme: theme);

  /// Changes whether and when the app locks from the settings screen.
  Future<void> setAppLock(AppLockPreferences appLock) => save(appLock: appLock);

  /// Marks the first-run onboarding done, whether the user read it or skipped.
  Future<void> completeOnboarding() => save(onboardingSeen: true);

  /// Applies first, then persists: the setting is useful for this session even
  /// when the disk write fails, and the failure is logged instead of blocking
  /// the screen.
  Future<void> _save(AppPreferences next) async {
    state = next;
    try {
      await ref.read(preferencesStoreProvider).write(next);
    } on Object catch (error, stackTrace) {
      ref
          .read(loggerProvider)
          .log(
            LogLevel.warning,
            'could not persist the device preferences',
            error: error,
            stackTrace: stackTrace,
          );
    }
  }
}
