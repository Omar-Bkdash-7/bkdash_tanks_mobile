import 'dart:convert';

import 'package:bkdash_auth/bkdash_auth.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_customer/features/auth/domain/otp_cooldown.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_testing/bkdash_testing.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../support/app_harness.dart';
import '../../support/fake_me_backend.dart';
import '../../support/memory_last_email_store.dart';
import '../../support/memory_otp_cooldown_store.dart';

void main() {
  const String email = 'user@example.com';
  const String code = '123456';

  void usePhoneViewport(WidgetTester tester) {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  Future<GoRouter> openOtp(WidgetTester tester) async {
    final GoRouter router = GoRouter.of(tester.element(find.text('Order from the factory')));
    router.go(Uri(path: '/otp', queryParameters: <String, String>{'email': email}).toString());
    await tester.pumpAndSettle();
    return router;
  }

  Future<void> enterCode(WidgetTester tester, [String value = code]) async {
    await tester.enterText(find.byKey(const Key('otp_code')), value);
    await tester.pump();
  }

  /// The OTP routes over the fake transport, with `/me` answering like the real
  /// gateway so a successful sign-in reaches the shell.
  DioResponder backend({DioResponder? onRequest, DioResponder? onVerify}) {
    return (RequestOptions request) {
      if (request.path == '/v1/auth/otp/request') {
        return onRequest?.call(request) ??
            jsonResponse(<String, Object?>{'ok': true}, statusCode: 202);
      }
      if (request.path == '/v1/auth/otp/verify') {
        return onVerify?.call(request) ??
            jsonResponse(<String, Object?>{'code': 'invalid_code'}, statusCode: 401);
      }
      if (request.path == '/v1/me') {
        return jsonResponse(meJson(status: 'ACTIVE'));
      }
      return jsonResponse(<String, Object?>{'code': 'not_found'}, statusCode: 404);
    };
  }

  Map<String, Object?> tokens(String accessToken) => <String, Object?>{
    'accessToken': accessToken,
    'refreshToken': 'refresh-1',
    'tokenType': 'Bearer',
    'expiresInSeconds': 900,
  };

  String accessToken() => testJwt(<String, Object?>{
    'sub': meTestUserId,
    'role': 'CUSTOMER',
    'permissions': <String>[],
    'sid': 'sid-1',
  });

  testWidgets('arriving without a cooldown requests the first code', (tester) async {
    usePhoneViewport(tester);
    final clock = FakeClock(DateTime.utc(2026, 1, 1, 12));
    final MemoryOtpCooldownStore cooldowns = MemoryOtpCooldownStore();
    int requests = 0;

    await pumpCustomer(
      tester,
      clock: clock,
      otpCooldownStore: cooldowns,
      responder: backend(
        onRequest: (request) {
          requests++;
          return jsonResponse(<String, Object?>{'ok': true}, statusCode: 202);
        },
      ),
    );
    await openOtp(tester);

    expect(requests, 1);
    expect(find.text('Resend in 60s'), findsOneWidget);
    expect(cooldowns.stored!.notBefore, clock.now().add(const Duration(seconds: 60)));
  });

  testWidgets('a persisted cooldown survives a restart and blocks the resend', (tester) async {
    usePhoneViewport(tester);
    final clock = FakeClock(DateTime.utc(2026, 1, 1, 12));
    final MemoryOtpCooldownStore cooldowns = MemoryOtpCooldownStore(
      OtpCooldown(email: email, notBefore: clock.now().add(const Duration(seconds: 60))),
    );
    int requests = 0;

    await pumpCustomer(
      tester,
      clock: clock,
      otpCooldownStore: cooldowns,
      responder: backend(
        onRequest: (request) {
          requests++;
          return jsonResponse(<String, Object?>{'ok': true}, statusCode: 202);
        },
      ),
    );
    await openOtp(tester);

    expect(requests, 0, reason: 'the persisted wait is the server state, not a fresh install');
    expect(find.text('Resend in 60s'), findsOneWidget);
    expect(tester.widget<TextButton>(find.byKey(const Key('otp_resend'))).onPressed, isNull);

    clock.advance(const Duration(seconds: 60));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Resend code'), findsOneWidget);

    await tester.tap(find.byKey(const Key('otp_resend')));
    await tester.pumpAndSettle();
    expect(requests, 1);
    expect(find.text('Resend in 60s'), findsOneWidget);
    expect(cooldowns.stored!.notBefore, clock.now().add(const Duration(seconds: 60)));
  });

  testWidgets('a wrong code shows the attempts the server counted', (tester) async {
    usePhoneViewport(tester);
    final clock = FakeClock(DateTime.utc(2026, 1, 1, 12));
    RequestOptions? captured;
    await pumpCustomer(
      tester,
      clock: clock,
      responder: backend(
        onVerify: (request) {
          captured = request;
          return jsonResponse(<String, Object?>{
            'code': 'invalid_code',
            'message': 'Invalid or expired code',
            'attemptsLeft': 3,
          }, statusCode: 401);
        },
      ),
    );
    await openOtp(tester);

    await enterCode(tester, '000000');
    await tester.tap(find.byKey(const Key('otp_submit')));
    await tester.pumpAndSettle();

    expect(find.text('Incorrect code. Attempts left: 3'), findsOneWidget);
    expect(jsonDecode(captured!.data! as String), <String, Object?>{
      'email': email,
      'code': '000000',
    });
    final EditableText field = tester.widget<EditableText>(
      find.descendant(of: find.byKey(const Key('otp_code')), matching: find.byType(EditableText)),
    );
    expect(
      field.controller.text,
      isEmpty,
      reason: 'a refused code must be retyped, not resubmitted',
    );
  });

  testWidgets('a lockout counts down and disables verification', (tester) async {
    usePhoneViewport(tester);
    final clock = FakeClock(DateTime.utc(2026, 1, 1, 12));
    await pumpCustomer(
      tester,
      clock: clock,
      responder: backend(
        onVerify: (request) => jsonResponse(
          <String, Object?>{'code': 'otp_locked', 'message': 'Too many attempts'},
          statusCode: 429,
          headers: <String, List<String>>{
            'retry-after': <String>['60'],
          },
        ),
      ),
    );
    await openOtp(tester);

    await enterCode(tester);
    await tester.tap(find.byKey(const Key('otp_submit')));
    await tester.pumpAndSettle();

    expect(find.text('Too many incorrect attempts. Try again in 60 seconds.'), findsOneWidget);
    expect(tester.widget<BkdButton>(find.byKey(const Key('otp_submit'))).onPressed, isNull);

    clock.advance(const Duration(seconds: 10));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Too many incorrect attempts. Try again in 50 seconds.'), findsOneWidget);

    clock.advance(const Duration(seconds: 50));
    await tester.pump(const Duration(seconds: 1));
    expect(find.byKey(const Key('otp_limited')), findsNothing);
    expect(tester.widget<BkdButton>(find.byKey(const Key('otp_submit'))).onPressed, isNotNull);
  });

  testWidgets('a 429 on resend keeps the server wait instead of the config one', (tester) async {
    usePhoneViewport(tester);
    final clock = FakeClock(DateTime.utc(2026, 1, 1, 12));
    final MemoryOtpCooldownStore cooldowns = MemoryOtpCooldownStore();
    int requests = 0;

    await pumpCustomer(
      tester,
      clock: clock,
      otpCooldownStore: cooldowns,
      responder: backend(
        onRequest: (request) {
          requests++;
          if (requests == 1) {
            return jsonResponse(<String, Object?>{'ok': true}, statusCode: 202);
          }
          return jsonResponse(
            <String, Object?>{'code': 'rate_limited', 'message': 'Too many requests'},
            statusCode: 429,
            headers: <String, List<String>>{
              'retry-after': <String>['20'],
            },
          );
        },
      ),
    );
    await openOtp(tester);

    clock.advance(const Duration(seconds: 60));
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.byKey(const Key('otp_resend')));
    await tester.pumpAndSettle();

    expect(find.text('Too many requests. Try again in 20 seconds.'), findsOneWidget);
    expect(cooldowns.stored!.notBefore, clock.now().add(const Duration(seconds: 20)));
  });

  testWidgets('a correct code opens and stores the session', (tester) async {
    usePhoneViewport(tester);
    final clock = FakeClock(DateTime.utc(2026, 1, 1, 12));
    final store = SecureSessionStore(
      storage: InMemorySecureStorage(),
      environment: AppEnvironment.dev,
    );
    final lastEmails = MemoryLastEmailStore();

    await pumpCustomer(
      tester,
      clock: clock,
      sessionStore: store,
      lastEmailStore: lastEmails,
      responder: backend(onVerify: (request) => jsonResponse(tokens(accessToken()))),
    );
    final GoRouter router = await openOtp(tester);

    await enterCode(tester);
    await tester.tap(find.byKey(const Key('otp_submit')));
    await tester.pumpAndSettle();

    expect(
      await store.read(),
      isNotNull,
      reason: 'the session is written before the route moves on',
    );
    expect(lastEmails.email, email, reason: 'the address pre-fills a later login');
    expect(lastEmails.writes, 1);
    expect(find.text('Catalogue'), findsWidgets);
    expect(find.byKey(const Key('otp_code')), findsNothing);
    expect(router.routerDelegate.currentConfiguration.uri.path, '/catalogue');
  });

  testWidgets('a pasted full-length code auto-submits, with Arabic digits normalised', (
    tester,
  ) async {
    usePhoneViewport(tester);
    final clock = FakeClock(DateTime.utc(2026, 1, 1, 12));
    RequestOptions? captured;

    await pumpCustomer(
      tester,
      clock: clock,
      config: testConfig(otpCodeLength: 6),
      responder: backend(
        onVerify: (request) {
          captured = request;
          return jsonResponse(<String, Object?>{
            'code': 'invalid_code',
            'message': 'Invalid or expired code',
            'attemptsLeft': 4,
          }, statusCode: 401);
        },
      ),
    );
    await openOtp(tester);

    final TextField field = tester.widget<TextField>(
      find.descendant(of: find.byKey(const Key('otp_code')), matching: find.byType(TextField)),
    );
    expect(field.autofillHints, contains(AutofillHints.oneTimeCode));
    expect(field.keyboardType, TextInputType.number);

    // A code pasted with a separator and typed with Eastern Arabic digits:
    // the formatter keeps digits only and the sixth digit submits by itself.
    await enterCode(tester, '١٢٣ ٤٥٦');
    await tester.pumpAndSettle();

    expect(captured, isNotNull, reason: 'the sixth digit submits without a button press');
    expect(jsonDecode(captured!.data! as String)['code'], '123456');
    expect(find.text('Incorrect code. Attempts left: 4'), findsOneWidget);
  });

  testWidgets('the code and the email never reach the log', (tester) async {
    usePhoneViewport(tester);
    final clock = FakeClock(DateTime.utc(2026, 1, 1, 12));
    final logger = RecordingLogger();

    await pumpCustomer(
      tester,
      clock: clock,
      logger: logger,
      responder: backend(
        onVerify: (request) => jsonResponse(<String, Object?>{
          'code': 'invalid_code',
          'message': 'Invalid or expired code',
          'attemptsLeft': 3,
        }, statusCode: 401),
      ),
    );
    await openOtp(tester);
    await enterCode(tester);
    await tester.tap(find.byKey(const Key('otp_submit')));
    await tester.pumpAndSettle();

    final String logged = logger.records
        .map((LogEntry entry) => '${entry.message} ${entry.fields ?? ''}')
        .join('\n');
    expect(logger.records, isNotEmpty, reason: 'the HTTP stack did log something');
    expect(logged, isNot(contains(email)));
    expect(logged, isNot(contains(code)));
  });

  testWidgets('a deep link without an email returns to sign in', (tester) async {
    usePhoneViewport(tester);
    await pumpCustomer(tester);
    final GoRouter router = GoRouter.of(tester.element(find.text('Order from the factory')));
    router.go('/otp');
    await tester.pumpAndSettle();

    expect(find.text('This link has no email address. Start again from sign in.'), findsOneWidget);
    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('login_email')), findsOneWidget);
  });
}
