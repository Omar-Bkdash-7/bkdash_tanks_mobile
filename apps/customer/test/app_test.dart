import 'dart:convert';

import 'package:bkdash_auth/bkdash_auth.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_customer/app/providers.dart';
import 'package:bkdash_customer/features/account/application/session_cleanup.dart';
import 'package:bkdash_customer/features/auth/domain/otp_cooldown.dart';
import 'package:bkdash_customer/features/statement/presentation/statement_screen.dart';
import 'package:bkdash_testing/bkdash_testing.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'support/app_harness.dart';
import 'support/fake_me_backend.dart';
import 'support/memory_last_email_store.dart';
import 'support/memory_otp_cooldown_store.dart';

void main() {
  testWidgets('an anonymous launch lands on Welcome', (tester) async {
    await pumpCustomer(tester);

    expect(find.text('Order from the factory'), findsOneWidget);
    expect(find.text('Sign in'), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
  });

  testWidgets('a dev build has no environment banner', (tester) async {
    await pumpCustomer(tester);

    final Iterable<Banner> banners = tester
        .widgetList<Banner>(find.byType(Banner))
        .where((banner) => banner.message != 'DEBUG');
    expect(banners, isEmpty);
  });

  testWidgets('the system back on an inner screen pops it without an exit prompt', (tester) async {
    await pumpCustomer(tester);

    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('login_email')), findsOneWidget);

    expect(await tester.binding.handlePopRoute(), isTrue);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('login_email')), findsNothing);
    expect(find.byKey(const Key('exit_confirm_dialog')), findsNothing);
  });

  testWidgets('the system back at the root asks before closing the customer app', (tester) async {
    await pumpCustomer(tester, session: signedInSession());
    final List<MethodCall> platformCalls = <MethodCall>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (
      call,
    ) async {
      platformCalls.add(call);
      return null;
    });
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );

    final Future<bool> firstBack = tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('exit_confirm_dialog')), findsOneWidget);

    await tester.tap(find.byKey(const Key('exit_confirm_cancel')));
    await tester.pumpAndSettle();
    expect(await firstBack, isTrue);
    expect(find.byKey(const Key('exit_confirm_dialog')), findsNothing);
    expect(platformCalls.where((call) => call.method == 'SystemNavigator.pop'), isEmpty);

    final Future<bool> secondBack = tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('exit_confirm_exit')));
    await tester.pumpAndSettle();
    expect(await secondBack, isTrue);
    expect(platformCalls.where((call) => call.method == 'SystemNavigator.pop'), isNotEmpty);
  });

  testWidgets('a restored active session opens the four-tab shell', (tester) async {
    final app = await pumpCustomer(tester, session: signedInSession());

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Catalogue'), findsWidgets);
    expect(find.text('Orders'), findsOneWidget);
    expect(find.text('Statement'), findsOneWidget);
    expect(find.text('Account'), findsOneWidget);
    expect(find.text('Sign in'), findsNothing);
    expect(app.backend.calls, 1, reason: 'the gate reads /me once');
  });

  testWidgets('the bottom bar moves between branches', (tester) async {
    await pumpCustomer(tester, session: signedInSession());

    await tester.tap(find.text('Orders'));
    await tester.pumpAndSettle();

    expect(find.text('No orders'), findsOneWidget);

    await tester.tap(find.text('Statement'));
    await tester.pumpAndSettle();

    expect(find.byType(StatementScreen), findsOneWidget);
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

    expect(find.text(meTestUserId), findsOneWidget);

    await tester.tap(find.text('App diagnostics'));
    await tester.pumpAndSettle();

    expect(find.textContaining('0.1.0'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('sign_out_dialog')), findsOneWidget);

    // Cancel proves the confirmation is not a decoration: the session stays.
    await tester.tap(find.byKey(const Key('sign_out_cancel')));
    await tester.pumpAndSettle();
    expect(find.byType(NavigationBar), findsOneWidget);

    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('sign_out_confirm')));
    await tester.pumpAndSettle();

    expect(find.text('Order from the factory'), findsOneWidget);
  });

  testWidgets('the welcome actions reach the auth routes', (tester) async {
    await pumpCustomer(tester);

    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('login_email')), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Create an account'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('register_submit')), findsOneWidget);
    expect(find.byKey(const Key('login_email')), findsNothing);
  });

  testWidgets('a login does not flash the account error while /me loads', (tester) async {
    final app = await pumpCustomer(tester, backend: FakeMeBackend(status: 'ACTIVE'));

    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('login_email')), findsOneWidget);

    await app.module.controller.signIn(testTokenPair());
    // The session change reaches the router before the account notifier has
    // rebuilt; the stale signed-out value must read as loading, not failure.
    await tester.pump();
    await tester.pump();
    expect(find.text('Could not load your account'), findsNothing);

    await tester.pumpAndSettle();
    expect(find.byType(NavigationBar), findsOneWidget);
  });

  testWidgets('a not-provisioned account waits on Preparing and can check again', (tester) async {
    final app = await pumpCustomer(
      tester,
      session: signedInSession(),
      backend: FakeMeBackend(status: null),
      settle: false,
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Preparing your account'), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);

    app.backend.status = 'ACTIVE';
    await tester.tap(find.text('Check again'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    // Entering the shell mounts the catalogue tab, whose first request must
    // complete before the test tears the tree down.
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
  });

  testWidgets('a pending account is held on its explanation screen', (tester) async {
    final app = await pumpCustomer(
      tester,
      session: signedInSession(),
      backend: FakeMeBackend(status: 'PENDING_APPROVAL'),
    );

    expect(find.text('Your account is under review'), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);

    app.backend.status = 'ACTIVE';
    await tester.tap(find.text('Check again'));
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
  });

  testWidgets('a blocked account explains and signs out', (tester) async {
    await pumpCustomer(
      tester,
      session: signedInSession(),
      backend: FakeMeBackend(status: 'BLOCKED'),
    );

    expect(find.text('Account suspended'), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);

    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('sign_out_confirm')));
    await tester.pumpAndSettle();

    expect(find.text('Order from the factory'), findsOneWidget);
  });

  testWidgets('a failed /me shows a retryable screen and recovers', (tester) async {
    final app = await pumpCustomer(
      tester,
      session: signedInSession(),
      backend: FakeMeBackend(status: 'ACTIVE')..meStatus = 400,
    );

    expect(find.text('Could not load your account'), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);

    app.backend.meStatus = 200;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
  });

  testWidgets('a deep link survives the login it triggers', (tester) async {
    final app = await pumpCustomer(tester, backend: FakeMeBackend(status: 'ACTIVE'));

    final router = GoRouter.of(tester.element(find.text('Order from the factory')));
    router.go('/orders');
    await tester.pumpAndSettle();

    expect(find.text('Order from the factory'), findsOneWidget);

    // The real path: the user taps Sign in, so the `from` target must survive
    // the Welcome → Login navigation too, not only the session change.
    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('login_email')), findsOneWidget);
    expect(router.state.uri.path, '/login');
    expect(router.state.uri.queryParameters['from'], '/orders');

    await app.module.controller.signIn(testTokenPair());
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('No orders'), findsOneWidget);
  });

  testWidgets('a deep link opens its branch for a signed-in account', (tester) async {
    await pumpCustomer(tester, session: signedInSession());

    final router = GoRouter.of(tester.element(find.byType(NavigationBar)));
    router.go('/statement');
    await tester.pumpAndSettle();

    expect(find.byType(StatementScreen), findsOneWidget);
  });

  testWidgets('an unknown deep link keeps the not-found screen', (tester) async {
    await pumpCustomer(tester, session: signedInSession());

    final router = GoRouter.of(tester.element(find.byType(NavigationBar)));
    router.go('/no-such-screen');
    await tester.pumpAndSettle();

    expect(find.text('Page not found'), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
  });

  testWidgets('signing out purges the data and a failed purger does not block it', (tester) async {
    final List<String> purged = <String>[];
    await pumpCustomer(
      tester,
      session: signedInSession(),
      overrides: <Override>[
        sessionDataPurgersProvider.overrideWithValue(<SessionDataPurger>[
          (String userId) async => throw StateError('the cache is locked'),
          (String userId) async => purged.add(userId),
        ]),
      ],
    );

    await tester.tap(find.text('Account'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('sign_out_confirm')));
    await tester.pumpAndSettle();

    expect(purged, <String>[meTestUserId]);
    expect(find.text('Order from the factory'), findsOneWidget);
  });

  testWidgets('a revoked session returns to Login with the message and the address', (
    tester,
  ) async {
    final storage = InMemorySecureStorage(<String, String>{
      SecureSessionStore.keyFor(AppEnvironment.dev): jsonEncode(signedInSession().toJson()),
    });
    final store = SecureSessionStore(storage: storage, environment: AppEnvironment.dev);
    final lastEmails = MemoryLastEmailStore('returning@example.com');
    final backend = FakeMeBackend(status: 'ACTIVE');

    final app = await pumpCustomer(
      tester,
      sessionStore: store,
      lastEmailStore: lastEmails,
      backend: backend,
      responder: (request) async {
        if (request.path == '/v1/auth/refresh') {
          return jsonResponse(<String, Object?>{
            'code': 'invalid_refresh_token',
            'message': 'Invalid or revoked refresh token',
          }, statusCode: 401);
        }
        return backend.responder(request);
      },
    );
    expect(find.byType(NavigationBar), findsOneWidget);

    // The server revokes the family; the next refresh ends the session. The
    // call is not awaited: inside a widget test the HTTP chain advances while
    // frames are pumped, and awaiting it from the test body would never resume.
    app.module.controller.refresh().ignore();
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('login_email')), findsOneWidget);
    expect(find.byKey(const Key('login_session_lost')), findsOneWidget);
    expect(
      find.text('Your session expired or was revoked. Sign in again to continue.'),
      findsOneWidget,
    );
    final EditableText field = tester.widget<EditableText>(
      find.descendant(
        of: find.byKey(const Key('login_email')),
        matching: find.byType(EditableText),
      ),
    );
    expect(field.controller.text, 'returning@example.com');
    expect(storage.values, isEmpty);
  });

  testWidgets('a killed process restores its session on the next launch', (tester) async {
    final storage = InMemorySecureStorage();
    final store = SecureSessionStore(storage: storage, environment: AppEnvironment.dev);

    final first = await pumpCustomer(
      tester,
      sessionStore: store,
      backend: FakeMeBackend(status: 'ACTIVE'),
    );
    await first.module.controller.signIn(testTokenPair());
    await tester.pumpAndSettle();
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(storage.values, isNotEmpty);

    // The process dies: the widget tree and its scope go away, the keystore
    // does not.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();

    await pumpCustomer(
      tester,
      sessionStore: store,
      backend: FakeMeBackend(status: 'ACTIVE'),
    );

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byKey(const Key('login_email')), findsNothing);
    expect(storage.values, isNotEmpty);
  });

  testWidgets('an expired stored session refreshes before the first screen', (tester) async {
    final storage = InMemorySecureStorage(<String, String>{
      SecureSessionStore.keyFor(AppEnvironment.dev): jsonEncode(expiredSession().toJson()),
    });
    final store = SecureSessionStore(storage: storage, environment: AppEnvironment.dev);
    final rotated = testTokenPair();
    final backend = FakeMeBackend(status: 'ACTIVE');
    var refreshes = 0;

    await pumpCustomer(
      tester,
      sessionStore: store,
      backend: backend,
      responder: (request) async {
        if (request.path == '/v1/auth/refresh') {
          refreshes++;
          return jsonResponse(<String, Object?>{
            'accessToken': rotated.accessToken,
            'refreshToken': rotated.refreshToken,
            'tokenType': 'Bearer',
            'expiresInSeconds': 900,
          });
        }
        return backend.responder(request);
      },
    );

    expect(refreshes, 1, reason: 'the launch refreshes instead of using the old pair');
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byKey(const Key('login_email')), findsNothing);
    expect(
      (await store.read())!.tokens.accessToken,
      rotated.accessToken,
      reason: 'the rotated pair is stored before the shell asks for data',
    );
  });

  testWidgets('signing out empties the keystore and the remembered address', (tester) async {
    final storage = InMemorySecureStorage(<String, String>{
      SecureSessionStore.keyFor(AppEnvironment.dev): jsonEncode(signedInSession().toJson()),
    });
    final store = SecureSessionStore(storage: storage, environment: AppEnvironment.dev);
    final lastEmails = MemoryLastEmailStore('returning@example.com');
    final cooldowns = MemoryOtpCooldownStore(
      OtpCooldown(email: 'returning@example.com', notBefore: DateTime.utc(2030)),
    );

    await pumpCustomer(
      tester,
      sessionStore: store,
      lastEmailStore: lastEmails,
      otpCooldownStore: cooldowns,
      backend: FakeMeBackend(status: 'ACTIVE'),
    );

    await tester.tap(find.text('Account'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('sign_out_confirm')));
    await tester.pumpAndSettle();

    expect(storage.values, isEmpty);
    expect(lastEmails.email, isNull);
    expect(lastEmails.clears, 1);
    expect(cooldowns.stored, isNull);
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
