import 'package:bkdash_customer/app/providers.dart';
import 'package:bkdash_customer/features/preferences/domain/app_preferences.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'support/app_harness.dart';
import 'support/memory_preferences_store.dart';

void main() {
  testWidgets('a first launch chooses language and numerals before Welcome', (tester) async {
    final app = await pumpCustomer(tester, storedPreferences: null);

    expect(find.text('اختر لغتك'), findsOneWidget);
    expect(find.text('Order from the factory'), findsNothing);

    await tester.tap(find.text('English'));
    await tester.tap(find.text('١٢٣'));
    await tester.tap(find.text('متابعة'));
    await tester.pumpAndSettle();

    expect(find.text('Order from the factory'), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.text('Order from the factory'))),
      TextDirection.ltr,
    );
    expect(
      app.preferences,
      isA<MemoryPreferencesStore>().having(
        (store) => store.stored,
        'stored',
        const AppPreferences.chosen(
          language: AppLanguage.en,
          numerals: NumeralSystem.easternArabic,
        ),
      ),
    );
  });

  testWidgets('a returning user never sees the chooser', (tester) async {
    await pumpCustomer(
      tester,
      storedPreferences: const AppPreferences.chosen(language: AppLanguage.en),
    );

    expect(find.text('Order from the factory'), findsOneWidget);
    expect(find.text('Choose your language'), findsNothing);
    expect(
      Directionality.of(tester.element(find.text('Order from the factory'))),
      TextDirection.ltr,
    );
  });

  testWidgets('a deep link survives the first-run chooser', (tester) async {
    await pumpCustomer(tester, storedPreferences: null);

    final router = GoRouter.of(tester.element(find.text('اختر لغتك')));
    router.go('/orders');
    await tester.pumpAndSettle();

    expect(router.state.uri.path, '/language');
    expect(router.state.uri.queryParameters['from'], '/orders');

    await tester.tap(find.text('متابعة'));
    await tester.pumpAndSettle();

    expect(router.state.uri.path, '/welcome');
    expect(router.state.uri.queryParameters['from'], '/orders');

    await tester.tap(find.text('تسجيل الدخول'));
    await tester.pumpAndSettle();

    expect(router.state.uri.path, '/login');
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
