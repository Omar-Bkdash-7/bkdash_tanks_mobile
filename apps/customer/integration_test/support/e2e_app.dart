import 'package:bkdash_auth/bkdash_auth.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_customer/app/app.dart';
import 'package:bkdash_customer/app/dev_server.dart';
import 'package:bkdash_customer/app/providers.dart';
import 'package:bkdash_customer/features/orders/domain/customer_order.dart';
import 'package:bkdash_customer/features/orders/presentation/order_status_labels.dart';
import 'package:bkdash_customer/features/preferences/application/preferences_controller.dart';
import 'package:bkdash_customer/features/preferences/data/preferences_store.dart';
import 'package:bkdash_customer/features/preferences/domain/app_preferences.dart';
import 'package:bkdash_data_cache/bkdash_data_cache.dart';
import 'package:bkdash_testing/bkdash_testing.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'e2e_environment.dart';

/// Mounts the real app with the real network stack and only the storage seams
/// a disposable journey needs: an in-memory session, a seeded language and a
/// fresh cache.
///
/// The router, providers, screens, generated clients and error mapping are the
/// shipped ones. Nothing here fakes a response.
Future<ProviderContainer> launchE2EApp(WidgetTester tester, E2EEnvironment environment) async {
  final AuthModule module = AuthModule(
    baseUrl: environment.config.apiBaseUrl,
    logger: const NoopLogger(),
    store: SecureSessionStore(
      storage: InMemorySecureStorage(),
      environment: environment.config.environment,
    ),
    clock: const SystemClock(),
  );
  addTearDown(module.dispose);

  await tester.pumpWidget(
    ProviderScope(
      overrides: <Override>[
        ...customerAppOverrides(environment.config),
        authStackProvider.overrideWithValue(module),
        // The phone may carry a language or an origin from an earlier manual
        // run; the journey starts from a known first launch.
        preferencesStoreProvider.overrideWithValue(
          _SeededPreferencesStore(AppPreferences.chosen(language: environment.language)),
        ),
        devServerStoreProvider.overrideWithValue(const _NoDevServerStore()),
        cacheDatabaseProvider.overrideWith((ref) async {
          final BkdCacheDatabase database = openBkdCacheInMemory();
          ref.onDispose(database.close);
          return database;
        }),
      ],
      child: const BkdashCustomerApp(),
    ),
  );

  await waitForKey(tester, 'welcome_create_account', timeout: const Duration(seconds: 90));
  return ProviderScope.containerOf(tester.element(find.byType(BkdashCustomerApp)));
}

/// Pumps in real time until [finder] finds something.
///
/// `pumpAndSettle` is not usable here: the app polls `/me` and the orders it
/// shows can stay non-terminal, so an animation may legitimately never settle.
Future<void> waitFor(
  WidgetTester tester,
  Finder finder, {
  Duration timeout = const Duration(seconds: 30),
  String? description,
}) async {
  final DateTime deadline = DateTime.now().add(timeout);
  while (DateTime.now().isBefore(deadline)) {
    await tester.pump(const Duration(milliseconds: 100));
    if (finder.evaluate().isNotEmpty) return;
    await Future<void>.delayed(const Duration(milliseconds: 100));
  }
  throw TestFailure(
    'timed out after ${timeout.inSeconds}s waiting for '
    '${description ?? finder.toString()}',
  );
}

Future<void> waitForKey(
  WidgetTester tester,
  String key, {
  Duration timeout = const Duration(seconds: 30),
}) {
  return waitFor(tester, find.byKey(Key(key)), timeout: timeout, description: 'key "$key"');
}

/// Pumps until one of [keys] exists and returns the first that does.
///
/// The gate can go from "preparing" to "pending" faster than a test can look,
/// so waiting for either is the race-free form of "the OTP worked".
Future<String> waitForAnyKey(
  WidgetTester tester,
  List<String> keys, {
  Duration timeout = const Duration(seconds: 30),
}) async {
  final DateTime deadline = DateTime.now().add(timeout);
  while (DateTime.now().isBefore(deadline)) {
    await tester.pump(const Duration(milliseconds: 100));
    for (final String key in keys) {
      if (find.byKey(Key(key)).evaluate().isNotEmpty) return key;
    }
    await Future<void>.delayed(const Duration(milliseconds: 100));
  }
  throw TestFailure('timed out after ${timeout.inSeconds}s waiting for any of ${keys.join(', ')}');
}

/// Scrolls [finder] into view and taps it, dismissing the keyboard first so the
/// tap reaches the button rather than the IME.
Future<void> tapFinder(WidgetTester tester, Finder finder) async {
  FocusManager.instance.primaryFocus?.unfocus();
  await tester.pump(const Duration(milliseconds: 100));
  await tester.ensureVisible(finder);
  await tester.pump(const Duration(milliseconds: 100));
  await tester.tap(finder);
  await tester.pump(const Duration(milliseconds: 100));
}

Future<void> tapKey(WidgetTester tester, String key) {
  return tapFinder(tester, find.byKey(Key(key)));
}

/// Pumps until the order detail chip names [status].
Future<void> waitForOrderStatus(
  WidgetTester tester,
  OrderStatus status, {
  Duration timeout = const Duration(seconds: 60),
}) async {
  final Finder finder = find.byKey(const Key('order_detail_status'));
  final DateTime deadline = DateTime.now().add(timeout);
  while (DateTime.now().isBefore(deadline)) {
    await tester.pump(const Duration(milliseconds: 100));
    if (finder.evaluate().isNotEmpty) {
      final OrderStatusChip chip = tester.widget<OrderStatusChip>(finder);
      if (chip.status == status) return;
    }
    await Future<void>.delayed(const Duration(milliseconds: 100));
  }
  throw TestFailure('the order detail did not reach $status within ${timeout.inSeconds}s');
}

/// One line of journey evidence in the CI log. It never carries an address, a
/// phone number, a code or a token.
void logStep(String message) => debugPrint('[C5.4] $message');

final class _SeededPreferencesStore implements PreferencesStore {
  _SeededPreferencesStore(this._value);

  AppPreferences? _value;

  @override
  Future<AppPreferences?> read() async => _value;

  @override
  Future<void> write(AppPreferences preferences) async {
    _value = preferences;
  }
}

final class _NoDevServerStore implements DevServerStore {
  const _NoDevServerStore();

  @override
  Future<Uri?> read() async => null;

  @override
  Future<void> write(Uri? value) async {}
}
