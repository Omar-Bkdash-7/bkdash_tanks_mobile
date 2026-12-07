import 'package:bkdash_customer/features/preferences/data/preferences_store.dart';
import 'package:bkdash_customer/features/preferences/domain/app_preferences.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues(<String, Object>{}));

  test('a written pair is read back by the next launch', () async {
    const chosen = AppPreferences.chosen(
      language: AppLanguage.en,
      numerals: NumeralSystem.easternArabic,
    );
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

  test('a record with an unknown language keeps its other half', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      SharedPreferencesStore.key: '{"language":"fr","numerals":"easternArabic"}',
    });

    final stored = await SharedPreferencesStore().read();

    expect(stored?.language, AppLanguage.ar);
    expect(stored?.numerals, NumeralSystem.easternArabic);
    expect(stored?.languageChosen, isTrue);
  });
}
