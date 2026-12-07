import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_customer/app/providers.dart';
import 'package:bkdash_customer/features/preferences/application/preferences_controller.dart';
import 'package:bkdash_customer/features/preferences/data/preferences_store.dart';
import 'package:bkdash_customer/features/preferences/domain/app_preferences.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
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
    test('a first launch is Arabic, Western digits and still unchosen', () {
      const preferences = AppPreferences.firstRun();

      expect(preferences.language, AppLanguage.ar);
      expect(preferences.numerals, NumeralSystem.western);
      expect(preferences.languageChosen, isFalse);
    });

    test('a stored record proves the choice and round-trips', () {
      const chosen = AppPreferences.chosen(
        language: AppLanguage.en,
        numerals: NumeralSystem.easternArabic,
      );

      final restored = AppPreferences.fromJson(chosen.toJson());

      expect(restored, chosen);
      expect(restored.languageChosen, isTrue);
    });

    test('an unknown code keeps the documented defaults without re-asking', () {
      final restored = AppPreferences.fromJson(<String, Object?>{
        'language': 'fr',
        'numerals': 'roman',
      });

      expect(restored.language, AppLanguage.ar);
      expect(restored.numerals, NumeralSystem.western);
      expect(restored.languageChosen, isTrue);
    });

    test('copyWith records that the chooser is done', () {
      final next = const AppPreferences.firstRun().copyWith(language: AppLanguage.en);

      expect(next.language, AppLanguage.en);
      expect(next.languageChosen, isTrue);
    });
  });

  group('PreferencesController', () {
    test('load reads the stored pair', () async {
      final store = MemoryPreferencesStore(
        const AppPreferences.chosen(
          language: AppLanguage.en,
          numerals: NumeralSystem.easternArabic,
        ),
      );
      final container = _container(store);

      await container.read(preferencesProvider.notifier).load();

      expect(
        container.read(preferencesProvider),
        const AppPreferences.chosen(
          language: AppLanguage.en,
          numerals: NumeralSystem.easternArabic,
        ),
      );
    });

    test('an empty store keeps the first-run defaults', () async {
      final container = _container(MemoryPreferencesStore());
      addTearDown(container.dispose);

      await container.read(preferencesProvider.notifier).load();

      expect(container.read(preferencesProvider), const AppPreferences.firstRun());
    });

    test('save applies and persists the pair in one write', () async {
      final store = MemoryPreferencesStore();
      final container = _container(store);

      await container
          .read(preferencesProvider.notifier)
          .save(language: AppLanguage.en, numerals: NumeralSystem.easternArabic);

      expect(
        container.read(preferencesProvider),
        const AppPreferences.chosen(
          language: AppLanguage.en,
          numerals: NumeralSystem.easternArabic,
        ),
      );
      expect(store.writes, 1);
      expect(
        store.stored,
        const AppPreferences.chosen(
          language: AppLanguage.en,
          numerals: NumeralSystem.easternArabic,
        ),
      );
    });

    test('a broken store never blocks the launch or the choice', () async {
      final container = _container(_BrokenStore());

      await container.read(preferencesProvider.notifier).load();
      expect(container.read(preferencesProvider), const AppPreferences.firstRun());

      await container
          .read(preferencesProvider.notifier)
          .save(language: AppLanguage.en, numerals: NumeralSystem.easternArabic);
      expect(container.read(preferencesProvider).language, AppLanguage.en);
    });
  });
}

ProviderContainer _container(PreferencesStore store) {
  final container = ProviderContainer(
    overrides: <Override>[
      preferencesStoreProvider.overrideWithValue(store),
      loggerProvider.overrideWithValue(const NoopLogger()),
    ],
  );
  addTearDown(container.dispose);
  return container;
}
