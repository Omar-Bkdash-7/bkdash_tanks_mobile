import 'package:bkdash_customer/features/preferences/data/preferences_store.dart';
import 'package:bkdash_customer/features/preferences/domain/app_preferences.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues(<String, Object>{}));

  test('a written record is read back by the next launch', () async {
    const chosen = AppPreferences.chosen(language: AppLanguage.en, theme: AppTheme.dark);
    await SharedPreferencesStore().write(chosen);

    expect(await SharedPreferencesStore().read(), chosen);
  });

  test('no record is a first launch, not an error', () async {
    expect(await SharedPreferencesStore().read(), isNull);
  });

  test('an unreadable record is dropped and treated as a first launch', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      SharedPreferencesStore.key: 'not a preferences object',
    });

    expect(await SharedPreferencesStore().read(), isNull);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString(SharedPreferencesStore.key), isNull);
  });

  test('an unknown language and theme keep the documented defaults', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      SharedPreferencesStore.key: '{"language":"fr","theme":"sepia","onboardingSeen":true}',
    });

    final stored = await SharedPreferencesStore().read();

    expect(stored?.language, AppLanguage.en);
    expect(stored?.theme, AppTheme.system);
    expect(stored?.onboardingSeen, isTrue);
  });

  test('a record from the old language chooser is not shown onboarding again', () async {
    // The pre-C1.6 record had no theme and no onboarding flag; completing the
    // old chooser already counted as a first run.
    SharedPreferences.setMockInitialValues(<String, Object>{
      SharedPreferencesStore.key: '{"language":"ar","numerals":"western"}',
    });

    final stored = await SharedPreferencesStore().read();

    expect(stored?.language, AppLanguage.ar);
    expect(stored?.theme, AppTheme.system);
    expect(stored?.onboardingSeen, isTrue);
  });
}
