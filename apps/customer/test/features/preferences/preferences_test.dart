import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_customer/app/providers.dart';
import 'package:bkdash_customer/features/preferences/application/preferences_controller.dart';
import 'package:bkdash_customer/features/preferences/data/preferences_store.dart';
import 'package:bkdash_customer/features/preferences/domain/app_preferences.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/memory_preferences_store.dart';

/// A store whose disk is broken; the controller must survive it.
final class _BrokenStore implements PreferencesStore {
  @override
  Future<AppPreferences?> read() => Future<AppPreferences?>.error(StateError('read failed'));

  @override
  Future<void> write(AppPreferences preferences) => Future<void>.error(StateError('write failed'));
}

void main() {
  group('AppPreferences', () {
    test('a first launch follows the device language and system theme', () {
      const preferences = AppPreferences.firstRun(language: AppLanguage.ar);

      expect(preferences.language, AppLanguage.ar);
      expect(preferences.theme, AppTheme.system);
      expect(preferences.onboardingSeen, isFalse);
    });

    test('a stored record round-trips every field', () {
      const chosen = AppPreferences.chosen(language: AppLanguage.en, theme: AppTheme.dark);

      final restored = AppPreferences.fromJson(chosen.toJson());

      expect(restored, chosen);
      expect(restored.onboardingSeen, isTrue);
    });

    test('an unknown language or theme falls back without re-showing onboarding', () {
      final restored = AppPreferences.fromJson(<String, Object?>{
        'language': 'fr',
        'theme': 'sepia',
      });

      expect(restored.language, AppLanguage.en);
      expect(restored.theme, AppTheme.system);
      expect(restored.onboardingSeen, isTrue);
    });

    test('the device language is Arabic only for an Arabic device', () {
      expect(AppLanguage.fromDevice('ar'), AppLanguage.ar);
      expect(AppLanguage.fromDevice('AR'), AppLanguage.ar);
      expect(AppLanguage.fromDevice('en'), AppLanguage.en);
      expect(AppLanguage.fromDevice('fr'), AppLanguage.en);
      expect(AppLanguage.fromDevice(''), AppLanguage.en);
    });

    test('copyWith changes one preference and keeps the rest', () {
      final next = const AppPreferences.firstRun(language: AppLanguage.ar)
          .copyWith(language: AppLanguage.en, theme: AppTheme.dark);

      expect(next.language, AppLanguage.en);
      expect(next.theme, AppTheme.dark);
      expect(next.onboardingSeen, isFalse);
    });
  });

  group('PreferencesController', () {
    test('load reads the stored record', () async {
      final store = MemoryPreferencesStore(
        const AppPreferences.chosen(language: AppLanguage.en, theme: AppTheme.dark),
      );
      final container = _container(store);

      await container.read(preferencesProvider.notifier).load();

      expect(
        container.read(preferencesProvider),
        const AppPreferences.chosen(language: AppLanguage.en, theme: AppTheme.dark),
      );
    });

    test('an empty store keeps the first-run defaults', () async {
      final container = _container(MemoryPreferencesStore());

      await container.read(preferencesProvider.notifier).load();

      expect(
        container.read(preferencesProvider),
        const AppPreferences.firstRun(language: AppLanguage.en),
      );
    });

    test('save applies and persists the record in one write', () async {
      final store = MemoryPreferencesStore();
      final container = _container(store);

      await container
          .read(preferencesProvider.notifier)
          .save(language: AppLanguage.en, theme: AppTheme.light);

      // The save changes the two named fields; onboarding is still due because
      // this controller never completed a first run.
      expect(
        container.read(preferencesProvider),
        const AppPreferences.chosen(
          language: AppLanguage.en,
          theme: AppTheme.light,
          onboardingSeen: false,
        ),
      );
      expect(store.writes, 1);
      expect(
        store.stored,
        const AppPreferences.chosen(
          language: AppLanguage.en,
          theme: AppTheme.light,
          onboardingSeen: false,
        ),
      );
    });

    test('the settings setters persist each choice', () async {
      final store = MemoryPreferencesStore(const AppPreferences.chosen());
      final container = _container(store);

      await container.read(preferencesProvider.notifier).setLanguage(AppLanguage.en);
      await container.read(preferencesProvider.notifier).setTheme(AppTheme.dark);

      expect(store.stored?.language, AppLanguage.en);
      expect(store.stored?.theme, AppTheme.dark);
      expect(store.writes, 2);
    });

    test('a broken store never blocks the launch or the choice', () async {
      final container = _container(_BrokenStore());

      await container.read(preferencesProvider.notifier).load();
      expect(
        container.read(preferencesProvider),
        const AppPreferences.firstRun(language: AppLanguage.en),
      );

      await container
          .read(preferencesProvider.notifier)
          .save(language: AppLanguage.ar, theme: AppTheme.dark);
      expect(container.read(preferencesProvider).language, AppLanguage.ar);
      expect(container.read(preferencesProvider).theme, AppTheme.dark);
    });
  });
}

ProviderContainer _container(PreferencesStore store) {
  final container = ProviderContainer(
    overrides: <Override>[
      preferencesStoreProvider.overrideWithValue(store),
      // The first-run default must not depend on the machine running the test.
      deviceLanguageProvider.overrideWithValue(AppLanguage.en),
      loggerProvider.overrideWithValue(const NoopLogger()),
    ],
  );
  addTearDown(container.dispose);
  return container;
}
