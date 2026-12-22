import 'dart:convert';

import 'package:bkdash_api_client/bkdash_api_client.dart';
import 'package:bkdash_auth/bkdash_auth.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_customer/app/app.dart';
import 'package:bkdash_customer/app/bootstrap.dart';
import 'package:bkdash_customer/app/connectivity.dart';
import 'package:bkdash_customer/app/dev_server.dart';
import 'package:bkdash_customer/app/providers.dart';
import 'package:bkdash_customer/features/auth/application/last_email.dart';
import 'package:bkdash_customer/features/auth/application/otp_service.dart';
import 'package:bkdash_customer/features/auth/data/last_email_store.dart';
import 'package:bkdash_customer/features/auth/data/otp_cooldown_store.dart';
import 'package:bkdash_customer/features/cart/application/cart_controller.dart';
import 'package:bkdash_customer/features/cart/data/cart_store.dart';
import 'package:bkdash_customer/features/orders/application/order_providers.dart';
import 'package:bkdash_customer/features/orders/data/order_seen_store.dart';
import 'package:bkdash_customer/features/preferences/application/preferences_controller.dart';
import 'package:bkdash_customer/features/preferences/data/preferences_store.dart';
import 'package:bkdash_customer/features/preferences/domain/app_preferences.dart';
import 'package:bkdash_data_cache/bkdash_data_cache.dart';
import 'package:bkdash_testing/bkdash_testing.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_me_backend.dart';
import 'memory_cart_store.dart';
import 'memory_dev_server_store.dart';
import 'memory_last_email_store.dart';
import 'memory_order_seen_store.dart';
import 'memory_otp_cooldown_store.dart';
import 'memory_preferences_store.dart';

AppConfig configFor(String environment) =>
    AppConfig.fromDefines(rawEnvironment: environment, rawApiBaseUrl: 'https://api.test');

SystemConfig testConfig({
  String? minAppVersion,
  String? latestAppVersion,
  Map<String, Object?>? legal,
  Map<String, Object?>? support,
  int? otpCodeLength,
}) {
  return SystemConfig.fromJson(<String, Object?>{
    'apiVersion': 'v1',
    'contractVersion': '9.9.9',
    'baseCurrency': 'SYP',
    'secondaryCurrency': 'USD',
    'currencies': <String>['SYP', 'USD'],
    'factoryTimezone': 'Asia/Damascus',
    'money': <String, Object?>{'amountDecimals': 2, 'priceDecimals': 2, 'quantityDecimals': 3},
    'pagination': <String, Object?>{'defaultLimit': 20, 'maxLimit': 100},
    'auth': <String, Object?>{
      'accessTokenTtlSeconds': 900,
      'otpResendIntervalSeconds': 60,
      'otpCodeLength': ?otpCodeLength,
    },
    'orderStates': <String, Object?>{
      'REQUESTED': <String, Object?>{
        'customer': <String>['cancel'],
        'staff': <String>['confirm', 'reject'],
      },
    },
    'minAppVersion': ?minAppVersion,
    'latestAppVersion': ?latestAppVersion,
    'legal': ?legal,
    'support': ?support,
  });
}

/// A JWT whose payload is [claims]; the app never verifies the signature.
String testJwt(Map<String, Object?> claims) {
  final String header = base64Url.encode(utf8.encode('{"alg":"RS256","kid":"test"}'));
  final String payload = base64Url.encode(utf8.encode(jsonEncode(claims)));
  return '${header.replaceAll('=', '')}.${payload.replaceAll('=', '')}.c2lnbmF0dXJl';
}

TokenPair testTokenPair({String userId = meTestUserId, DateTime? accessExpiresAt}) {
  return TokenPair(
    accessToken: testJwt(<String, Object?>{
      'sub': userId,
      'role': 'CUSTOMER',
      'permissions': <String>[],
      'sid': 'sid-1',
    }),
    refreshToken: 'refresh-1',
    accessExpiresAt: accessExpiresAt ?? DateTime.utc(2030),
  );
}

Session signedInSession({String userId = meTestUserId}) {
  final TokenPair tokens = testTokenPair(userId: userId);
  return Session(claims: TokenClaims.fromAccessToken(tokens.accessToken), tokens: tokens);
}

/// A session whose access token is already past expiry at the default test
/// clock (2026-01-01), so a launch restores through a refresh.
Session expiredSession({String userId = meTestUserId}) {
  final TokenPair tokens = testTokenPair(userId: userId, accessExpiresAt: DateTime.utc(2025));
  return Session(claims: TokenClaims.fromAccessToken(tokens.accessToken), tokens: tokens);
}

/// The real auth stack over an in-memory store and the fake `/me` backend: the
/// tests exercise the real restore, sign-out and HTTP paths, not stubs of them.
///
/// [responder] replaces the fake backend's answers, so a test can drive the
/// other routes on the same transport (the registration tests do).
AuthModule authModuleFor({
  Session? session,
  FakeMeBackend? backend,
  DioResponder? responder,
  SessionStore? store,
  BkdashLogger? logger,
  Clock? clock,
}) {
  final Map<String, String>? values = session == null || store != null
      ? null
      : <String, String>{
          SecureSessionStore.keyFor(AppEnvironment.dev): jsonEncode(session.toJson()),
        };
  return AuthModule(
    baseUrl: Uri.parse('https://api.test'),
    logger: logger ?? const NoopLogger(),
    store:
        store ??
        SecureSessionStore(storage: InMemorySecureStorage(values), environment: AppEnvironment.dev),
    clock: clock ?? FixedClock(DateTime.utc(2026, 1, 1)),
    adapter: MockDioAdapter(responder ?? backend?.responder ?? FakeMeBackend().responder),
  );
}

/// The app and the fakes a test drives it with.
final class TestApp {
  TestApp({
    required this.module,
    required this.backend,
    required this.preferences,
    required this.devServer,
  });

  final AuthModule module;
  final FakeMeBackend backend;
  final PreferencesStore preferences;
  final DevServerStore devServer;
}

/// Mounts the real app with real wiring and a fake `/me`.
///
/// A signed-in session defaults to an ACTIVE account so the existing shell
/// tests keep testing the shell; a gate test passes its own [backend]. A test
/// about the first-run chooser passes `storedPreferences: null`; every other
/// test starts in English, so its assertions spell out the copy they mean
/// rather than depending on the phone's locale.
Future<TestApp> pumpCustomer(
  WidgetTester tester, {
  Session? session,
  SystemConfig? config,
  AppConfig? appConfig,
  bool failConfig = false,
  Future<SystemConfig> Function()? systemConfigLoader,
  FakeMeBackend? backend,
  BkdCacheDatabase? cacheDatabase,
  AppPreferences? storedPreferences = const AppPreferences.chosen(language: AppLanguage.en),
  PreferencesStore? preferencesStore,
  DevServerStore? devServerStore,
  OtpCooldownStore? otpCooldownStore,
  CartStore? cartStore,
  OrderSeenStore? orderSeenStore,
  LastEmailStore? lastEmailStore,
  SessionStore? sessionStore,
  DioResponder? responder,
  BkdashLogger? logger,
  Clock? clock,
  List<Override> overrides = const <Override>[],
  bool offline = false,
  bool settle = true,
}) async {
  final FakeMeBackend fake = backend ?? FakeMeBackend(status: session == null ? null : 'ACTIVE');
  final AuthModule module = authModuleFor(
    session: session,
    backend: fake,
    responder: responder,
    store: sessionStore,
    logger: logger,
    clock: clock,
  );
  final PreferencesStore preferences =
      preferencesStore ?? MemoryPreferencesStore(storedPreferences);
  final DevServerStore devServer = devServerStore ?? MemoryDevServerStore();
  final OtpCooldownStore cooldowns = otpCooldownStore ?? MemoryOtpCooldownStore();
  final LastEmailStore lastEmails = lastEmailStore ?? MemoryLastEmailStore();
  final CartStore carts = cartStore ?? MemoryCartStore();
  final OrderSeenStore seenOrders = orderSeenStore ?? MemoryOrderSeenStore();
  addTearDown(module.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: <Override>[
        ...customerAppOverrides(appConfig ?? configFor('dev')),
        authStackProvider.overrideWithValue(module),
        // Tests never read the real application-support directory. A seeded
        // database can be supplied by a test that needs offline rows.
        cacheDatabaseProvider.overrideWith((ref) async {
          final database = cacheDatabase ?? openBkdCacheInMemory();
          ref.onDispose(database.close);
          return database;
        }),
        systemConfigProvider.overrideWith((ref) async {
          if (systemConfigLoader != null) return systemConfigLoader();
          if (failConfig) throw const NetworkFailure(message: 'offline');
          return config ?? testConfig();
        }),
        preferencesStoreProvider.overrideWithValue(preferences),
        devServerStoreProvider.overrideWithValue(devServer),
        otpCooldownStoreProvider.overrideWithValue(cooldowns),
        lastEmailStoreProvider.overrideWithValue(lastEmails),
        cartStoreProvider.overrideWithValue(carts),
        orderSeenStoreProvider.overrideWithValue(seenOrders),
        if (clock != null) clockProvider.overrideWithValue(clock),
        offlineProvider.overrideWithValue(offline),
        ...overrides,
      ],
      child: const BkdashCustomerApp(),
    ),
  );
  if (settle) await tester.pumpAndSettle();
  return TestApp(module: module, backend: fake, preferences: preferences, devServer: devServer);
}
