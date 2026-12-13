import 'package:bkdash_customer/app/routes.dart';
import 'package:bkdash_customer/features/preferences/domain/app_preferences.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/app_harness.dart';
import '../../support/memory_preferences_store.dart';

/// The settings screen owns the only two preferences: language and light/dark.
/// Both start at the device value and are persisted as soon as they change.
void main() {
  Future<void> openSettings(WidgetTester tester) async {
    await tester.tap(find.text('Account'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('account_settings')));
    await tester.pumpAndSettle();
  }

  testWidgets('the defaults follow the device and the numbers note is shown', (tester) async {
    await pumpCustomer(tester, session: signedInSession());
    await openSettings(tester);

    final MaterialApp app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.themeMode, ThemeMode.system);
    expect(app.locale, const Locale('en'));
    expect(
      find.text('Numbers are always shown with Latin digits (0-9), in every language.'),
      findsOneWidget,
    );
  });

  testWidgets('dark mode applies and is stored', (tester) async {
    final app = await pumpCustomer(tester, session: signedInSession());
    await openSettings(tester);

    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();

    expect(tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode, ThemeMode.dark);
    final ThemeData theme = Theme.of(tester.element(find.text('Appearance')));
    expect(theme.brightness, Brightness.dark);
    expect((app.preferences as MemoryPreferencesStore).stored?.theme, AppTheme.dark);
  });

  testWidgets('light mode applies over a device dark setting', (tester) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);

    final app = await pumpCustomer(
      tester,
      session: signedInSession(),
      storedPreferences: const AppPreferences.chosen(
        language: AppLanguage.en,
        theme: AppTheme.system,
      ),
    );
    await openSettings(tester);

    expect(Theme.of(tester.element(find.text('Appearance'))).brightness, Brightness.dark);

    await tester.tap(find.text('Light'));
    await tester.pumpAndSettle();

    expect(tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode, ThemeMode.light);
    expect(Theme.of(tester.element(find.text('Appearance'))).brightness, Brightness.light);
    expect((app.preferences as MemoryPreferencesStore).stored?.theme, AppTheme.light);
  });

  testWidgets('switching to Arabic changes the direction and is stored', (tester) async {
    final app = await pumpCustomer(tester, session: signedInSession());
    await openSettings(tester);

    await tester.tap(find.text('العربية'));
    await tester.pumpAndSettle();

    expect(tester.widget<MaterialApp>(find.byType(MaterialApp)).locale, const Locale('ar'));
    expect(Directionality.of(tester.element(find.text('اللغة والمظهر').first)), TextDirection.rtl);
    expect((app.preferences as MemoryPreferencesStore).stored?.language, AppLanguage.ar);
  });

  testWidgets('the text-size hint previews the system scale and offers no slider', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    tester.view.physicalSize = const Size(500, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await pumpCustomer(tester, session: signedInSession());
    await openSettings(tester);

    expect(find.text('Text size'), findsOneWidget);
    expect(find.textContaining("follows your phone's display setting"), findsOneWidget);

    final Finder preview = find.text('Preview: orders, prices and the statement at this size.');
    expect(preview, findsOneWidget);
    expect(
      MediaQuery.textScalerOf(tester.element(preview)).scale(16),
      closeTo(24, 0.01),
      reason: 'the sample follows the device scale, not a value of the app\'s own',
    );
    expect(find.byType(Slider), findsNothing);
    expect(find.textContaining('digits'), findsWidgets);
  });

  testWidgets('a restart applies the stored language and theme', (tester) async {
    await pumpCustomer(
      tester,
      session: signedInSession(),
      storedPreferences: const AppPreferences.chosen(
        language: AppLanguage.ar,
        theme: AppTheme.dark,
      ),
    );

    final MaterialApp app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.themeMode, ThemeMode.dark);
    expect(app.locale, const Locale('ar'));

    // Settings is a signed-in destination: a deep link to it is carried to
    // login rather than opened for a visitor.
    expect(AppRoutes.signedInOnly, contains(AppRoutes.settings));
  });
}
