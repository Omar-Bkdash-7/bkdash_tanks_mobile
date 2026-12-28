import 'package:bkdash_customer/app/providers.dart';
import 'package:bkdash_customer/features/preferences/application/preferences_controller.dart';
import 'package:bkdash_customer/features/preferences/domain/app_preferences.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'support/app_harness.dart';
import 'support/memory_preferences_store.dart';

/// The first run as C1.6 defines it: the device language applies at once, the
/// onboarding explains the app, and the completion is the only thing asked of
/// the user. There is no language question and no digit question.
void main() {
  testWidgets('a first launch follows the device language into onboarding', (tester) async {
    await pumpCustomer(
      tester,
      storedPreferences: null,
      overrides: <Override>[deviceLanguageProvider.overrideWithValue(AppLanguage.ar)],
    );

    expect(find.text('أسعار المصنع في متناول يدك'), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.text('أسعار المصنع في متناول يدك'))),
      TextDirection.rtl,
    );
    expect(find.text('Order from the factory'), findsNothing);
  });

  testWidgets('an English device gets the English onboarding', (tester) async {
    await pumpCustomer(
      tester,
      storedPreferences: null,
      overrides: <Override>[deviceLanguageProvider.overrideWithValue(AppLanguage.en)],
    );

    expect(find.text('Factory prices, your catalogue'), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.text('Factory prices, your catalogue'))),
      TextDirection.ltr,
    );
  });

  testWidgets('skipping persists the flag and lands on Welcome', (tester) async {
    final app = await pumpCustomer(tester, storedPreferences: null);

    await tester.tap(find.byKey(const Key('onboarding_skip')));
    await tester.pumpAndSettle();

    expect(find.text('Order from the factory'), findsOneWidget);
    expect((app.preferences as MemoryPreferencesStore).stored?.onboardingSeen, isTrue);
  });

  testWidgets('the last page starts the app', (tester) async {
    await pumpCustomer(tester, storedPreferences: null);

    for (var page = 0; page < 3; page++) {
      await tester.tap(find.byKey(const Key('onboarding_next')));
      await tester.pumpAndSettle();
    }

    expect(find.text('Order from the factory'), findsOneWidget);
  });

  testWidgets('reduced motion jumps between onboarding pages', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(
      disableAnimations: true,
    );
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await pumpCustomer(tester, storedPreferences: null);

    await tester.tap(find.byKey(const Key('onboarding_next')));
    await tester.pump();
    await tester.pump();

    expect(find.text('Order in a few taps'), findsOneWidget);
    final AnimatedContainer dot = tester.widget<AnimatedContainer>(
      find.byType(AnimatedContainer).first,
    );
    expect(dot.duration, Duration.zero);
  });

  testWidgets('a returning user never sees onboarding', (tester) async {
    await pumpCustomer(
      tester,
      storedPreferences: const AppPreferences.chosen(language: AppLanguage.en),
    );

    expect(find.text('Order from the factory'), findsOneWidget);
    expect(find.byKey(const Key('onboarding_skip')), findsNothing);
  });

  testWidgets('a deep link survives onboarding', (tester) async {
    await pumpCustomer(tester, storedPreferences: null);

    final router = GoRouter.of(tester.element(find.byKey(const Key('onboarding_skip'))));
    router.go('/orders');
    await tester.pumpAndSettle();

    expect(router.state.uri.path, '/onboarding');
    expect(router.state.uri.queryParameters['from'], '/orders');

    await tester.tap(find.byKey(const Key('onboarding_skip')));
    await tester.pumpAndSettle();

    expect(router.state.uri.path, '/welcome');
    expect(router.state.uri.queryParameters['from'], '/orders');
  });

  testWidgets('legal links stay hidden when the deployment publishes none', (tester) async {
    await pumpCustomer(
      tester,
      storedPreferences: const AppPreferences.chosen(language: AppLanguage.en),
    );

    expect(find.text('Terms of use'), findsNothing);
    expect(find.text('Privacy policy'), findsNothing);
  });

  testWidgets('a configured legal link opens outside the app', (tester) async {
    Uri? opened;
    await pumpCustomer(
      tester,
      storedPreferences: const AppPreferences.chosen(language: AppLanguage.en),
      config: testConfig(
        legal: <String, Object?>{
          'termsUrl': 'https://bkdash.example/terms',
          'privacyUrl': 'https://bkdash.example/privacy',
        },
      ),
      overrides: <Override>[
        urlOpenerProvider.overrideWithValue((Uri url) async {
          opened = url;
          return true;
        }),
      ],
    );

    expect(find.text('Terms of use'), findsOneWidget);
    expect(find.text('Privacy policy'), findsOneWidget);

    await tester.tap(find.text('Terms of use'));
    await tester.pumpAndSettle();

    expect(opened, Uri.parse('https://bkdash.example/terms'));
  });

  testWidgets('a link with no browser explains instead of failing silently', (tester) async {
    await pumpCustomer(
      tester,
      storedPreferences: const AppPreferences.chosen(language: AppLanguage.en),
      config: testConfig(legal: <String, Object?>{'privacyUrl': 'https://bkdash.example/privacy'}),
      overrides: <Override>[urlOpenerProvider.overrideWithValue((Uri url) async => false)],
    );

    await tester.tap(find.text('Privacy policy'));
    await tester.pumpAndSettle();

    expect(find.text('Could not open the link'), findsOneWidget);
  });
}
