import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// The generated `AppLocalizations` is code the app depends on, so it is
/// exercised like any other: the delegate resolves, every locale answers every
/// string, and an unsupported locale fails loudly instead of silently falling
/// back to English copy on an Arabic screen.
void main() {
  test('the delegate supports Arabic and English and reloads', () async {
    final delegate = AppLocalizations.delegate;

    expect(AppLocalizations.supportedLocales, containsAll(const [Locale('ar'), Locale('en')]));
    expect(delegate.isSupported(const Locale('ar')), isTrue);
    expect(delegate.isSupported(const Locale('en')), isTrue);
    expect(delegate.isSupported(const Locale('fr')), isFalse);
    expect(await delegate.load(const Locale('ar')), isA<AppLocalizations>());
  });

  test('both locales load every string', () async {
    final ar = await AppLocalizations.delegate.load(const Locale('ar'));
    final en = await AppLocalizations.delegate.load(const Locale('en'));

    for (final strings in [ar, en]) {
      for (final value in [
        strings.appTitle,
        strings.actionRetry,
        strings.actionCancel,
        strings.stateLoading,
        strings.stateEmpty,
        strings.stateOffline,
        strings.stateForbidden,
        strings.errorUnexpected,
        strings.errorUnknownCode,
        strings.errorNetwork,
        strings.errorTimeout,
        strings.errorUnauthorized,
        strings.errorRateLimited,
        strings.timeJustNow,
        strings.timeYesterday,
        strings.errorSupportCode('c-1'),
        strings.timeMinutesAgo(3),
        strings.timeHoursAgo(2),
      ]) {
        expect(value.trim(), isNotEmpty, reason: '${strings.localeName}: $value');
      }
    }
    expect(ar.appTitle, 'بكداش');
    expect(en.appTitle, 'Bkdash');
    expect(ar.localeName, 'ar');
    expect(en.localeName, 'en');
  });

  test('an unsupported locale throws instead of showing the wrong language', () {
    expect(() => lookupAppLocalizations(const Locale('fr')), throwsA(isA<FlutterError>()));
  });

  testWidgets('a widget picks the Arabic strings from the locale', (tester) async {
    late String title;
    await tester.pumpWidget(
      Localizations(
        locale: const Locale('ar'),
        delegates: AppLocalizations.localizationsDelegates,
        child: Builder(
          builder: (context) {
            title = AppLocalizations.of(context).appTitle;
            return Text(title, textDirection: TextDirection.rtl);
          },
        ),
      ),
    );

    expect(title, 'بكداش');
    expect(find.text('بكداش'), findsOneWidget);
  });
}
