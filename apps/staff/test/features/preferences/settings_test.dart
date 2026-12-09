import 'dart:convert';

import 'package:bkdash_staff/features/preferences/data/preferences_store.dart';
import 'package:bkdash_staff/features/preferences/domain/app_lock_preferences.dart';
import 'package:bkdash_staff/features/preferences/domain/app_preferences.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/staff_harness.dart';

/// Language and appearance are the two preferences the staff settings screen
/// owns; both start at the device value and persist as soon as they change.
void main() {
  const AppPreferences returning = AppPreferences.chosen(language: AppLanguage.en);

  Future<void> openSettings(WidgetTester tester) async {
    await tester.tap(find.byIcon(Icons.tune));
    await tester.pumpAndSettle();
  }

  Future<Map<String, Object?>> stored() async {
    final prefs = await SharedPreferences.getInstance();
    return jsonDecode(prefs.getString(SharedPreferencesStore.key)!) as Map<String, Object?>;
  }

  testWidgets('the defaults follow the device and the digits note is shown', (tester) async {
    await pumpStaff(tester, session: staffSession(), storedPreferences: returning);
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
    await pumpStaff(tester, session: staffSession(), storedPreferences: returning);
    await openSettings(tester);

    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();

    expect(tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode, ThemeMode.dark);
    expect(Theme.of(tester.element(find.text('Appearance'))).brightness, Brightness.dark);
    expect((await stored())['theme'], 'dark');
  });

  testWidgets('light mode applies over a dark device setting', (tester) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);

    await pumpStaff(tester, session: staffSession(), storedPreferences: returning);
    await openSettings(tester);
    expect(Theme.of(tester.element(find.text('Appearance'))).brightness, Brightness.dark);

    await tester.tap(find.text('Light'));
    await tester.pumpAndSettle();

    expect(tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode, ThemeMode.light);
    expect(Theme.of(tester.element(find.text('Appearance'))).brightness, Brightness.light);
    expect((await stored())['theme'], 'light');
  });

  testWidgets('switching to Arabic changes the direction and is stored', (tester) async {
    await pumpStaff(tester, session: staffSession(), storedPreferences: returning);
    await openSettings(tester);

    await tester.tap(find.text('العربية'));
    await tester.pumpAndSettle();

    expect(tester.widget<MaterialApp>(find.byType(MaterialApp)).locale, const Locale('ar'));
    expect(Directionality.of(tester.element(find.text('اللغة').first)), TextDirection.rtl);
    expect((await stored())['language'], 'ar');
  });

  testWidgets('the app lock switch and timeouts persist', (tester) async {
    await pumpStaff(tester, session: staffSession(), storedPreferences: returning);
    await openSettings(tester);

    final Finder lockSwitch = find.byKey(const Key('settings_app_lock_enabled'));
    await tester.scrollUntilVisible(lockSwitch, 200, scrollable: find.byType(Scrollable).last);
    await tester.tap(lockSwitch);
    await tester.pumpAndSettle();

    final Map<String, Object?> off = (await stored())['appLock']! as Map<String, Object?>;
    expect(off['enabled'], isFalse);
    expect(find.byKey(const Key('settings_app_lock_background')), findsNothing);

    await tester.tap(lockSwitch);
    await tester.pumpAndSettle();
    expect(((await stored())['appLock']! as Map<String, Object?>)['enabled'], isTrue);

    final Finder background = find.byKey(const Key('settings_app_lock_background'));
    await tester.ensureVisible(background);
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(of: background, matching: find.byType(DropdownButton<AppLockDelay>)),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('5 minutes').last);
    await tester.pumpAndSettle();

    final Map<String, Object?> storedLock = (await stored())['appLock']! as Map<String, Object?>;
    expect(storedLock['backgroundMinutes'], 5);
    expect(storedLock['inactivityMinutes'], 10);
  });

  testWidgets('a restart applies the stored language and theme', (tester) async {
    await pumpStaff(
      tester,
      session: staffSession(),
      storedPreferences: const AppPreferences.chosen(
        language: AppLanguage.ar,
        theme: AppTheme.dark,
      ),
    );

    final MaterialApp app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.themeMode, ThemeMode.dark);
    expect(app.locale, const Locale('ar'));
  });
}
