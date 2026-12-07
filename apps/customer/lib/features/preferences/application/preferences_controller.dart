import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../data/preferences_store.dart';
import '../domain/app_preferences.dart';

/// The platform store the app writes; a test overrides it with an in-memory
/// one, so no widget test needs a preference channel.
final preferencesStoreProvider = Provider<PreferencesStore>((ref) {
  return SharedPreferencesStore();
});

/// The language and numeral choice every screen reads.
///
/// The bootstrap awaits [PreferencesController.load] before the router picks a
/// screen, so the first frame already has the right language. The default is
/// design/03's first launch: Arabic and Western digits.
final preferencesProvider = NotifierProvider<PreferencesController, AppPreferences>(
  PreferencesController.new,
);

final class PreferencesController extends Notifier<AppPreferences> {
  @override
  AppPreferences build() => const AppPreferences.firstRun();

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

  /// Applies the choice and persists it. The first-run chooser passes both
  /// halves; the Account screen changes one at a time. The write is one record,
  /// so a crash between two fields cannot leave a half-chosen pair.
  Future<void> save({AppLanguage? language, NumeralSystem? numerals}) {
    return _save(state.copyWith(language: language, numerals: numerals));
  }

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
