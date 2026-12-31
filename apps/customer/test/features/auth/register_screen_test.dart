import 'dart:convert';

import 'package:bkdash_customer/features/auth/domain/phone_country.dart';
import 'package:bkdash_customer/features/auth/presentation/phone_country_picker.dart';
import 'package:bkdash_testing/bkdash_testing.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../support/app_harness.dart';

void main() {
  /// A phone-shaped viewport, so every field of the form is on screen.
  void usePhoneViewport(WidgetTester tester) {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  /// Opens the form from Welcome, the way a new customer reaches it.
  Future<GoRouter> openRegister(WidgetTester tester) async {
    final GoRouter router = GoRouter.of(tester.element(find.text('Order from the factory')));
    await tester.tap(find.text('Create an account'));
    await tester.pumpAndSettle();
    return router;
  }

  Future<void> fill(
    WidgetTester tester, {
    String email = 'new@example.com',
    String fullName = 'New Customer',
    String phone = '999 123 456',
  }) async {
    await tester.enterText(find.byKey(const Key('register_email')), email);
    await tester.enterText(find.byKey(const Key('register_full_name')), fullName);
    await tester.enterText(find.byKey(const Key('register_phone')), phone);
  }

  Future<void> submit(WidgetTester tester) async {
    await tester.tap(find.byKey(const Key('register_submit')));
    await tester.pumpAndSettle();
  }

  testWidgets('a typo is answered on the field without a round trip', (tester) async {
    usePhoneViewport(tester);
    int requests = 0;
    await pumpCustomer(
      tester,
      responder: (request) {
        requests++;
        return jsonResponse(<String, Object?>{}, statusCode: 500);
      },
    );
    await openRegister(tester);

    await fill(tester, email: 'not-an-email', phone: '+0123');
    await submit(tester);

    expect(find.text('Enter a valid email address'), findsOneWidget);
    expect(find.text('Enter a valid phone number for the selected country'), findsOneWidget);
    expect(requests, 0, reason: 'a value the contract would refuse never leaves the phone');
  });

  testWidgets('a body_validation answer lands on the fields the server named', (tester) async {
    usePhoneViewport(tester);
    Map<String, Object?>? sent;
    await pumpCustomer(
      tester,
      responder: (request) {
        sent = jsonDecode(request.data! as String) as Map<String, Object?>;
        return jsonResponse(<String, Object?>{
          'code': 'body_validation',
          'message': 'Validation failed',
          'details': <String, Object?>{
            'issues': <Object?>[
              <String, Object?>{
                'path': 'email',
                'code': 'invalid_format',
                'message': 'Invalid email address',
              },
              <String, Object?>{
                'path': 'phone',
                'code': 'invalid_format',
                'message': 'Invalid phone number',
              },
            ],
          },
        }, statusCode: 400);
      },
    );
    await openRegister(tester);

    await fill(tester);
    await submit(tester);

    expect(sent, isNotNull);
    expect(sent!['phone'], '+963999123456');
    expect(find.text('Enter a valid email address'), findsOneWidget);
    expect(find.text('Enter a valid phone number for the selected country'), findsOneWidget);
  });

  testWidgets('a duplicate email offers sign-in with that address', (tester) async {
    usePhoneViewport(tester);
    await pumpCustomer(
      tester,
      responder: (request) {
        return jsonResponse(<String, Object?>{
          'code': 'duplicate_email',
          'message': 'Email already registered',
        }, statusCode: 409);
      },
    );
    final GoRouter router = GoRouter.of(tester.element(find.text('Order from the factory')));
    router.go('/register?from=%2Forders');
    await tester.pumpAndSettle();

    await fill(tester);
    await submit(tester);

    expect(find.text('Email already registered'), findsOneWidget);
    expect(find.text('This account already exists.'), findsOneWidget);

    await tester.tap(find.byKey(const Key('register_sign_in_instead')));
    await tester.pumpAndSettle();

    expect(router.state.uri.path, '/login');
    expect(router.state.uri.queryParameters['email'], 'new@example.com');
    expect(router.state.uri.queryParameters['from'], '/orders');
  });

  testWidgets('a created account goes to the OTP step with address and target', (tester) async {
    usePhoneViewport(tester);
    await pumpCustomer(
      tester,
      responder: (request) {
        if (request.path == '/v1/auth/otp/request') {
          return jsonResponse(<String, Object?>{'ok': true}, statusCode: 202);
        }
        return jsonResponse(<String, Object?>{'userId': 'user-1'}, statusCode: 201);
      },
    );
    final GoRouter router = GoRouter.of(tester.element(find.text('Order from the factory')));
    router.go('/register?from=%2Forders');
    await tester.pumpAndSettle();

    await fill(tester);
    await submit(tester);

    expect(router.state.uri.path, '/otp');
    expect(router.state.uri.queryParameters['email'], 'new@example.com');
    expect(router.state.uri.queryParameters['from'], '/orders');
    expect(find.text('Sign-in code for new@example.com'), findsOneWidget);
  });

  testWidgets('the chosen country composes the number that is sent', (tester) async {
    usePhoneViewport(tester);
    Map<String, Object?>? sent;
    await pumpCustomer(
      tester,
      responder: (request) {
        if (request.path == '/v1/auth/otp/request') {
          return jsonResponse(<String, Object?>{'ok': true}, statusCode: 202);
        }
        sent = jsonDecode(request.data! as String) as Map<String, Object?>;
        return jsonResponse(<String, Object?>{'userId': 'user-1'}, statusCode: 201);
      },
      overrides: <Override>[
        phoneCountryPickerProvider.overrideWithValue(
          (BuildContext context) async => const PhoneCountry(isoCode: 'US', callingCode: '1'),
        ),
      ],
    );
    await openRegister(tester);

    await tester.tap(find.byKey(const Key('register_country')));
    await tester.pumpAndSettle();
    expect(find.text('+1'), findsOneWidget);

    await fill(tester, phone: '201 555 0123');
    await submit(tester);

    expect(sent!['phone'], '+12015550123');
    expect(sent!['locale'], 'en');
  });
}
