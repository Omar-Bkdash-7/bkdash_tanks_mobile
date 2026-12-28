import 'dart:convert';

import 'package:bkdash_staff/features/preferences/application/preferences_controller.dart';
import 'package:bkdash_staff/features/preferences/data/preferences_store.dart';
import 'package:bkdash_staff/features/preferences/domain/app_preferences.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/staff_harness.dart';

/// The staff first run mirrors the customer one: the device language applies
/// immediately, onboarding is the only question and sign-in follows it.
void main() {
  testWidgets('an Arabic device gets the Arabic onboarding', (tester) async {
    await pumpStaff(
      tester,
      storedPreferences: null,
      overrides: <Override>[deviceLanguageProvider.overrideWithValue(AppLanguage.ar)],
    );

    expect(find.text('المصنع كله في لمحة'), findsOneWidget);
    expect(Directionality.of(tester.element(find.text('المصنع كله في لمحة'))), TextDirection.rtl);
    expect(find.text('Your factory at a glance'), findsNothing);
  });

  testWidgets('an English device gets the English onboarding', (tester) async {
    await pumpStaff(
      tester,
      storedPreferences: null,
      overrides: <Override>[deviceLanguageProvider.overrideWithValue(AppLanguage.en)],
    );

    expect(find.text('Your factory at a glance'), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.text('Your factory at a glance'))),
      TextDirection.ltr,
    );
  });

  testWidgets('skipping persists the flag and opens sign in', (tester) async {
    await pumpStaff(tester, storedPreferences: null);

    await tester.tap(find.byKey(const Key('onboarding_skip')));
    await tester.pumpAndSettle();

    expect(find.text('Staff sign in'), findsOneWidget);
    final prefs = await SharedPreferences.getInstance();
    final stored = jsonDecode(prefs.getString(SharedPreferencesStore.key)!) as Map<String, Object?>;
    expect(stored['onboardingSeen'], isTrue);
  });

  testWidgets('the last page opens sign in', (tester) async {
    await pumpStaff(tester, storedPreferences: null);

    for (var page = 0; page < 3; page++) {
      await tester.tap(find.byKey(const Key('onboarding_next')));
      await tester.pumpAndSettle();
    }

    expect(find.text('Staff sign in'), findsOneWidget);
  });

  testWidgets('reduced motion jumps between onboarding pages', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(
      disableAnimations: true,
    );
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await pumpStaff(tester, storedPreferences: null);

    await tester.tap(find.byKey(const Key('onboarding_next')));
    await tester.pump();
    await tester.pump();

    expect(find.text('Take orders and record payments'), findsOneWidget);
    final AnimatedContainer dot = tester.widget<AnimatedContainer>(
      find.byType(AnimatedContainer).first,
    );
    expect(dot.duration, Duration.zero);
  });

  testWidgets('a returning user never sees onboarding', (tester) async {
    await pumpStaff(
      tester,
      storedPreferences: const AppPreferences.chosen(language: AppLanguage.en),
    );

    expect(find.text('Staff sign in'), findsOneWidget);
    expect(find.byKey(const Key('onboarding_skip')), findsNothing);
  });

  testWidgets('a restored session skips onboarding and opens the shell', (tester) async {
    await pumpStaff(tester, session: staffSession(), storedPreferences: null);

    expect(find.text('Staff workspace'), findsOneWidget);
    expect(find.byKey(const Key('onboarding_skip')), findsNothing);
  });
}
