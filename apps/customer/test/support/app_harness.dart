import 'dart:convert';

import 'package:bkdash_api_client/bkdash_api_client.dart';
import 'package:bkdash_auth/bkdash_auth.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_customer/app/app.dart';
import 'package:bkdash_customer/app/bootstrap.dart';
import 'package:bkdash_customer/app/providers.dart';
import 'package:bkdash_testing/bkdash_testing.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_me_backend.dart';

AppConfig configFor(String environment) =>
    AppConfig.fromDefines(rawEnvironment: environment, rawApiBaseUrl: 'https://api.test');

SystemConfig testConfig({String? minAppVersion, String? latestAppVersion}) {
  return SystemConfig.fromJson(<String, Object?>{
    'apiVersion': 'v1',
    'contractVersion': '9.9.9',
    'baseCurrency': 'SYP',
    'secondaryCurrency': 'USD',
    'currencies': <String>['SYP', 'USD'],
    'factoryTimezone': 'Asia/Damascus',
    'money': <String, Object?>{'amountDecimals': 2, 'priceDecimals': 2, 'quantityDecimals': 3},
    'pagination': <String, Object?>{'defaultLimit': 20, 'maxLimit': 100},
    'auth': <String, Object?>{'accessTokenTtlSeconds': 900, 'otpResendIntervalSeconds': 60},
    'orderStates': <String, Object?>{
      'REQUESTED': <String, Object?>{
        'customer': <String>['cancel'],
        'staff': <String>['confirm', 'reject'],
      },
    },
    'minAppVersion': ?minAppVersion,
    'latestAppVersion': ?latestAppVersion,
  });
}

/// A JWT whose payload is [claims]; the app never verifies the signature.
String testJwt(Map<String, Object?> claims) {
  final String header = base64Url.encode(utf8.encode('{"alg":"RS256","kid":"test"}'));
  final String payload = base64Url.encode(utf8.encode(jsonEncode(claims)));
  return '${header.replaceAll('=', '')}.${payload.replaceAll('=', '')}.c2lnbmF0dXJl';
}

TokenPair testTokenPair({String userId = meTestUserId}) {
  return TokenPair(
    accessToken: testJwt(<String, Object?>{
      'sub': userId,
      'role': 'CUSTOMER',
      'permissions': <String>[],
      'sid': 'sid-1',
    }),
    refreshToken: 'refresh-1',
    accessExpiresAt: DateTime.utc(2030),
  );
}

Session signedInSession({String userId = meTestUserId}) {
  final TokenPair tokens = testTokenPair(userId: userId);
  return Session(claims: TokenClaims.fromAccessToken(tokens.accessToken), tokens: tokens);
}

/// The real auth stack over an in-memory store and the fake `/me` backend: the
/// tests exercise the real restore, sign-out and HTTP paths, not stubs of them.
AuthModule authModuleFor({Session? session, FakeMeBackend? backend}) {
  final Map<String, String>? values = session == null
      ? null
      : <String, String>{
          SecureSessionStore.keyFor(AppEnvironment.dev): jsonEncode(session.toJson()),
        };
  return AuthModule(
    baseUrl: Uri.parse('https://api.test'),
    logger: const NoopLogger(),
    store: SecureSessionStore(
      storage: InMemorySecureStorage(values),
      environment: AppEnvironment.dev,
    ),
    clock: FixedClock(DateTime.utc(2026, 1, 1)),
    adapter: MockDioAdapter(backend?.responder ?? FakeMeBackend().responder),
  );
}

/// The app and the fakes a test drives it with.
final class TestApp {
  TestApp({required this.module, required this.backend});

  final AuthModule module;
  final FakeMeBackend backend;
}

/// Mounts the real app with real wiring and a fake `/me`.
///
/// A signed-in session defaults to an ACTIVE account so the existing shell
/// tests keep testing the shell; a gate test passes its own [backend].
Future<TestApp> pumpCustomer(
  WidgetTester tester, {
  Session? session,
  SystemConfig? config,
  bool failConfig = false,
  FakeMeBackend? backend,
  List<Override> overrides = const <Override>[],
  bool settle = true,
}) async {
  final FakeMeBackend fake = backend ?? FakeMeBackend(status: session == null ? null : 'ACTIVE');
  final AuthModule module = authModuleFor(session: session, backend: fake);
  addTearDown(module.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: <Override>[
        ...customerAppOverrides(configFor('dev')),
        authStackProvider.overrideWithValue(module),
        systemConfigProvider.overrideWith((ref) async {
          if (failConfig) throw const NetworkFailure(message: 'offline');
          return config ?? testConfig();
        }),
        ...overrides,
      ],
      child: const BkdashCustomerApp(),
    ),
  );
  if (settle) await tester.pumpAndSettle();
  return TestApp(module: module, backend: fake);
}
