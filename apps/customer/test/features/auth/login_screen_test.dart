import 'dart:convert';

import 'package:bkdash_customer/features/auth/domain/otp_cooldown.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_testing/bkdash_testing.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../support/app_harness.dart';
import '../../support/memory_last_email_store.dart';
import '../../support/memory_otp_cooldown_store.dart';

void main() {
  void usePhoneViewport(WidgetTester tester) {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  Future<GoRouter> openLogin(WidgetTester tester, {String query = ''}) async {
    final GoRouter router = GoRouter.of(tester.element(find.text('Order from the factory')));
    router.go('/login$query');
    await tester.pumpAndSettle();
    return router;
  }

  Future<void> submit(WidgetTester tester) async {
    await tester.tap(find.byKey(const Key('login_submit')));
    await tester.pumpAndSettle();
  }

  testWidgets('a malformed email never leaves the phone', (tester) async {
    usePhoneViewport(tester);
    int requests = 0;
    await pumpCustomer(
      tester,
      responder: (request) {
        requests++;
        return jsonResponse(<String, Object?>{}, statusCode: 500);
      },
    );
    await openLogin(tester);

    await tester.enterText(find.byKey(const Key('login_email')), 'not-an-email');
    await submit(tester);

    expect(find.text('Enter a valid email address'), findsOneWidget);
    expect(requests, 0);
  });

  testWidgets('a valid email requests one code and moves to code entry', (tester) async {
    usePhoneViewport(tester);
    final clock = FakeClock(DateTime.utc(2026, 1, 1, 12));
    final MemoryOtpCooldownStore cooldowns = MemoryOtpCooldownStore();
    RequestOptions? captured;

    await pumpCustomer(
      tester,
      clock: clock,
      otpCooldownStore: cooldowns,
      responder: (request) {
        if (request.path == '/v1/auth/otp/request') {
          captured = request;
          return jsonResponse(<String, Object?>{'ok': true}, statusCode: 202);
        }
        return jsonResponse(<String, Object?>{'code': 'not_found'}, statusCode: 404);
      },
    );
    await openLogin(tester);

    await tester.enterText(find.byKey(const Key('login_email')), 'user@example.com');
    await submit(tester);

    expect(find.byKey(const Key('otp_code')), findsOneWidget);
    expect(find.text('Sign-in code for user@example.com'), findsOneWidget);
    expect(captured!.path, '/v1/auth/otp/request');
    expect(jsonDecode(captured!.data! as String), <String, Object?>{'email': 'user@example.com'});

    final OtpCooldown? stored = cooldowns.stored;
    expect(stored, isNotNull);
    expect(stored!.email, 'user@example.com');
    expect(stored.notBefore, clock.now().add(const Duration(seconds: 60)));
  });

  testWidgets('the address in the link pre-fills the form', (tester) async {
    usePhoneViewport(tester);
    await pumpCustomer(tester);
    await openLogin(tester, query: '?email=prefilled%40example.com');

    final EditableText field = tester.widget<EditableText>(
      find.descendant(
        of: find.byKey(const Key('login_email')),
        matching: find.byType(EditableText),
      ),
    );
    expect(field.controller.text, 'prefilled@example.com');
  });

  testWidgets('the address of the last session pre-fills a fresh login', (tester) async {
    usePhoneViewport(tester);
    await pumpCustomer(tester, lastEmailStore: MemoryLastEmailStore('returning@example.com'));
    await openLogin(tester);

    final EditableText field = tester.widget<EditableText>(
      find.descendant(
        of: find.byKey(const Key('login_email')),
        matching: find.byType(EditableText),
      ),
    );
    expect(field.controller.text, 'returning@example.com');
  });

  testWidgets('the address in the link wins over the remembered one', (tester) async {
    usePhoneViewport(tester);
    await pumpCustomer(tester, lastEmailStore: MemoryLastEmailStore('old@example.com'));
    await openLogin(tester, query: '?email=new%40example.com');

    final EditableText field = tester.widget<EditableText>(
      find.descendant(
        of: find.byKey(const Key('login_email')),
        matching: find.byType(EditableText),
      ),
    );
    expect(field.controller.text, 'new@example.com');
  });

  testWidgets('a 429 counts down and re-enables the form', (tester) async {
    usePhoneViewport(tester);
    final clock = FakeClock(DateTime.utc(2026, 1, 1, 12));
    final MemoryOtpCooldownStore cooldowns = MemoryOtpCooldownStore();

    await pumpCustomer(
      tester,
      clock: clock,
      otpCooldownStore: cooldowns,
      responder: (request) {
        return jsonResponse(
          <String, Object?>{'code': 'rate_limited', 'message': 'Too many requests'},
          statusCode: 429,
          headers: <String, List<String>>{
            'retry-after': <String>['30'],
          },
        );
      },
    );
    await openLogin(tester);

    await tester.enterText(find.byKey(const Key('login_email')), 'user@example.com');
    await submit(tester);

    expect(find.text('Too many requests. Try again in 30 seconds.'), findsOneWidget);
    expect(tester.widget<BkdButton>(find.byKey(const Key('login_submit'))).onPressed, isNull);
    expect(cooldowns.stored!.notBefore, clock.now().add(const Duration(seconds: 30)));

    clock.advance(const Duration(seconds: 10));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Too many requests. Try again in 20 seconds.'), findsOneWidget);

    clock.advance(const Duration(seconds: 20));
    await tester.pump(const Duration(seconds: 1));
    expect(find.textContaining('Too many requests'), findsNothing);
    expect(tester.widget<BkdButton>(find.byKey(const Key('login_submit'))).onPressed, isNotNull);
  });
}
