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
        strings.app_title,
        strings.common_actionRetry,
        strings.common_actionCancel,
        strings.common_loading,
        strings.common_empty,
        strings.common_offline,
        strings.common_forbidden,
        strings.error_unexpected,
        strings.error_unknownCode,
        strings.error_network,
        strings.error_timeout,
        strings.error_unauthorized,
        strings.error_rateLimited,
        strings.time_justNow,
        strings.time_yesterday,
        strings.error_supportCode('c-1'),
        strings.time_minutesAgo(3),
        strings.time_hoursAgo(2),
      ]) {
        expect(value.trim(), isNotEmpty, reason: '${strings.localeName}: $value');
      }
    }
    expect(ar.app_title, 'بكداش');
    expect(en.app_title, 'Bkdash');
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
            title = AppLocalizations.of(context).app_title;
            return Text(title, textDirection: TextDirection.rtl);
          },
        ),
      ),
    );

    expect(title, 'بكداش');
    expect(find.text('بكداش'), findsOneWidget);
  });
}
