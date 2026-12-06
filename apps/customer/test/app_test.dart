import 'dart:convert';

import 'package:bkdash_api_client/bkdash_api_client.dart';
import 'package:bkdash_auth/bkdash_auth.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_customer/app/app.dart';
import 'package:bkdash_customer/app/bootstrap.dart';
import 'package:bkdash_customer/app/providers.dart';
import 'package:bkdash_customer/app/routes.dart';
import 'package:bkdash_testing/bkdash_testing.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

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

Session signedInSession() {
  return Session(
    claims: const TokenClaims(
      userId: '11111111-1111-1111-1111-111111111111',
      role: Role.customer,
      permissions: <Permission>{},
      sid: 'sid-1',
    ),
    tokens: TokenPair(
      accessToken: 'header.payload.signature',
      refreshToken: 'refresh-1',
      accessExpiresAt: DateTime.utc(2030),
    ),
  );
}

/// The real auth stack over an in-memory store: the tests exercise the real
/// restore and sign-out paths, not a stub of them.
AuthModule fakeAuthModule({Session? session}) {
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
    adapter: MockDioAdapter((options) async => throw StateError('no network in this test')),
  );
}

Future<AuthModule> pumpCustomer(
  WidgetTester tester, {
  Session? session,
  SystemConfig? config,
  bool failConfig = false,
}) async {
  final module = fakeAuthModule(session: session);
  await tester.pumpWidget(
    ProviderScope(
      overrides: <Override>[
        ...customerAppOverrides(configFor('dev')),
        authStackProvider.overrideWithValue(module),
        systemConfigProvider.overrideWith((ref) async {
          if (failConfig) throw const NetworkFailure(message: 'offline');
          return config ?? testConfig();
        }),
      ],
      child: const BkdashCustomerApp(),
    ),
  );
  await tester.pumpAndSettle();
  return module;
}

void main() {
  testWidgets('an anonymous launch lands on Welcome', (tester) async {
    await pumpCustomer(tester);

    expect(find.text('Order from the factory'), findsOneWidget);
    expect(find.text('Sign in'), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
  });

  testWidgets('a restored session opens the four-tab shell', (tester) async {
    await pumpCustomer(tester, session: signedInSession());

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Catalogue'), findsWidgets);
    expect(find.text('Orders'), findsOneWidget);
    expect(find.text('Statement'), findsOneWidget);
    expect(find.text('Account'), findsOneWidget);
    expect(find.text('Sign in'), findsNothing);
  });

  testWidgets('the bottom bar moves between branches', (tester) async {
    await pumpCustomer(tester, session: signedInSession());

    await tester.tap(find.text('Orders'));
    await tester.pumpAndSettle();

    expect(find.text('Your orders will appear here.'), findsOneWidget);

    await tester.tap(find.text('Statement'));
    await tester.pumpAndSettle();

    expect(find.text('Your statement will appear here.'), findsOneWidget);
  });

  testWidgets('a hard update blocks the shell and names the version', (tester) async {
    await pumpCustomer(
      tester,
      session: signedInSession(),
      config: testConfig(minAppVersion: '9.0.0', latestAppVersion: '9.9.0'),
    );

    expect(find.text('Update required'), findsOneWidget);
    expect(find.textContaining('9.9.0'), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
  });

  testWidgets('a configuration failure shows the startup error with a retry', (tester) async {
    await pumpCustomer(tester, failConfig: true);

    expect(find.text('The app could not start'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
  });

  testWidgets('the account tab opens diagnostics and signs out', (tester) async {
    await pumpCustomer(tester, session: signedInSession());

    await tester.tap(find.text('Account'));
    await tester.pumpAndSettle();

    expect(find.text('11111111-1111-1111-1111-111111111111'), findsOneWidget);

    await tester.tap(find.text('App diagnostics'));
    await tester.pumpAndSettle();

    expect(find.textContaining('0.1.0'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();

    expect(find.text('Order from the factory'), findsOneWidget);
  });

  testWidgets('the welcome actions reach the auth routes', (tester) async {
    await pumpCustomer(tester);

    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();

    expect(find.text('This screen arrives soon.'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Create an account'));
    await tester.pumpAndSettle();

    expect(find.text('This screen arrives soon.'), findsOneWidget);
  });

  testWidgets('the account-gate routes explain each state', (tester) async {
    await pumpCustomer(tester, session: signedInSession());

    final context = tester.element(find.byType(NavigationBar));

    GoRouter.of(context).go(AppRoutes.preparing);
    // The preparing screen spins forever, so settle would never finish.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Preparing your account'), findsOneWidget);

    GoRouter.of(tester.element(find.text('Preparing your account'))).go(AppRoutes.pending);
    await tester.pumpAndSettle();
    expect(find.text('Your account is under review'), findsOneWidget);

    GoRouter.of(tester.element(find.text('Your account is under review'))).go(AppRoutes.blocked);
    await tester.pumpAndSettle();
    expect(find.text('Account suspended'), findsOneWidget);

    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();
    expect(find.text('Order from the factory'), findsOneWidget);
  });

  test('the provider graph is built from the compiled configuration', () async {
    final container = ProviderContainer(
      overrides: <Override>[appConfigProvider.overrideWithValue(configFor('dev'))],
    );
    addTearDown(container.dispose);

    expect(container.read(clockProvider), isA<SystemClock>());

    final module = container.read(authStackProvider);
    addTearDown(module.dispose);

    expect(module.http.dio.options.baseUrl, 'https://api.test');
    expect(container.read(systemConfigClientProvider).dio, same(module.http.dio));
  });
}
