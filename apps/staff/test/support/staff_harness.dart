import 'dart:convert';

import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_staff/app/app.dart';
import 'package:bkdash_staff/app/providers.dart';
import 'package:bkdash_staff/features/preferences/data/preferences_store.dart';
import 'package:bkdash_staff/features/preferences/domain/app_preferences.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// A compiled staff configuration for a test scope.
AppConfig staffConfig([String environment = 'dev']) =>
    AppConfig.fromDefines(rawEnvironment: environment, rawApiBaseUrl: 'https://api.bkdash.example');

/// Mounts the staff app with a real preference store backed by the
/// shared-preferences mock, then waits for the splash load to finish.
Future<void> pumpStaff(
  WidgetTester tester, {
  AppConfig? config,
  AppPreferences? storedPreferences,
  List<Override> overrides = const <Override>[],
}) async {
  SharedPreferences.setMockInitialValues(
    storedPreferences == null
        ? <String, Object>{}
        : <String, Object>{SharedPreferencesStore.key: jsonEncode(storedPreferences.toJson())},
  );

  await tester.pumpWidget(
    ProviderScope(
      overrides: <Override>[
        appConfigProvider.overrideWithValue(config ?? staffConfig()),
        ...overrides,
      ],
      child: const BkdashStaffApp(),
    ),
  );
  await tester.pumpAndSettle();
}
