import 'dart:io';

import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_customer/app/app.dart';
import 'package:bkdash_customer/features/auth/domain/otp_cooldown.dart';
import 'package:bkdash_customer/features/preferences/domain/app_preferences.dart';
import 'package:bkdash_testing/bkdash_testing.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'support/app_harness.dart';
import 'support/memory_otp_cooldown_store.dart';

/// One screen in one language, exactly as a phone renders it.
const _size = Size(390, 844);

/// Golden bytes are only reproducible on the Linux rasteriser CI uses, so the
/// pixel comparison runs there; elsewhere the screen is still built and laid
/// out, which catches an overflow or a missing font.
final _comparesGoldens = Platform.isLinux;

void main() {
  setUpAll(() async {
    await _loadFamily('IBMPlexSansArabic', <String>[
      'IBMPlexSansArabic-Regular.ttf',
      'IBMPlexSansArabic-Medium.ttf',
      'IBMPlexSansArabic-SemiBold.ttf',
      'IBMPlexSansArabic-Bold.ttf',
    ]);
    await _loadFamily('IBMPlexSans', <String>[
      'IBMPlexSans-Regular.ttf',
      'IBMPlexSans-Medium.ttf',
      'IBMPlexSans-SemiBold.ttf',
      'IBMPlexSans-Bold.ttf',
    ]);
    await _loadMaterialIcons();
  });

  _golden(
    'welcome_ar_rtl',
    storedPreferences: const AppPreferences.chosen(language: AppLanguage.ar),
  );
  _golden(
    'welcome_en_ltr',
    storedPreferences: const AppPreferences.chosen(language: AppLanguage.en),
  );
  _golden('language_ar_rtl', storedPreferences: null);
  _golden(
    'register_ar_rtl',
    storedPreferences: const AppPreferences.chosen(language: AppLanguage.ar),
    route: '/register',
  );
  _golden(
    'register_en_ltr',
    storedPreferences: const AppPreferences.chosen(language: AppLanguage.en),
    route: '/register',
  );
  _golden(
    'login_ar_rtl',
    storedPreferences: const AppPreferences.chosen(language: AppLanguage.ar),
    route: '/login',
  );
  _golden(
    'login_en_ltr',
    storedPreferences: const AppPreferences.chosen(language: AppLanguage.en),
    route: '/login',
  );
  const String email = 'user@example.com';
  final DateTime now = DateTime.utc(2026, 1, 1, 12);
  final OtpCooldown cooldown = OtpCooldown(
    email: email,
    notBefore: now.add(const Duration(seconds: 45)),
  );
  _golden(
    'otp_ar_rtl',
    storedPreferences: const AppPreferences.chosen(language: AppLanguage.ar),
    route: '/otp?email=user%40example.com',
    clock: FakeClock(now),
    cooldownStore: MemoryOtpCooldownStore(cooldown),
  );
  _golden(
    'otp_en_ltr',
    storedPreferences: const AppPreferences.chosen(language: AppLanguage.en),
    route: '/otp?email=user%40example.com',
    clock: FakeClock(now),
    cooldownStore: MemoryOtpCooldownStore(cooldown),
  );
}

void _golden(
  String name, {
  required AppPreferences? storedPreferences,
  String? route,
  Clock? clock,
  MemoryOtpCooldownStore? cooldownStore,
}) {
  testWidgets('$name${_comparesGoldens ? '' : ' (layout only)'}', (tester) async {
    tester.view.physicalSize = _size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await pumpCustomer(
      tester,
      storedPreferences: storedPreferences,
      appConfig: configFor('prod'),
      clock: clock,
      otpCooldownStore: cooldownStore,
    );

    if (route != null) {
      GoRouter.of(tester.element(find.byType(Scaffold).first)).go(route);
      await tester.pumpAndSettle();
    }

    if (_comparesGoldens) {
      await expectLater(find.byType(BkdashCustomerApp), matchesGoldenFile('goldens/$name.png'));
    } else {
      expect(tester.takeException(), isNull);
    }
  });
}

/// Loads a shipped font family; the tests run from the app directory, so the
/// design system's asset tree is two levels up.
Future<void> _loadFamily(String family, List<String> files) async {
  final loader = FontLoader(family);
  for (final file in files) {
    final bytes = File('../../packages/design_system/assets/fonts/$file').readAsBytesSync();
    loader.addFont(Future.value(ByteData.sublistView(bytes)));
  }
  await loader.load();
}

/// The real Material icon font, kept beside the design-system tests; without
/// it every icon in the goldens is an Ahem box.
Future<void> _loadMaterialIcons() async {
  final file = File('../../packages/design_system/test/assets/materialicons-regular.otf');
  final loader = FontLoader('MaterialIcons')
    ..addFont(Future.value(ByteData.sublistView(file.readAsBytesSync())));
  await loader.load();
}
