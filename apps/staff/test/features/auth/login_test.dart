import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_testing/bkdash_testing.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/staff_harness.dart';

/// Staff sign-in is email OTP only: no password, no registration. The flow
/// ends in the role gate, which sends a staff account to the shell and a
/// customer account to its explanation.
void main() {
  testWidgets('the login screen asks for a work email', (tester) async {
    await pumpStaff(tester);

    expect(find.text('Staff sign in'), findsOneWidget);
    expect(find.byKey(const Key('login_email')), findsOneWidget);
    expect(find.byKey(const Key('login_submit')), findsOneWidget);
    expect(find.text('Create an account'), findsNothing);
  });

  testWidgets('an invalid address is rejected before any request', (tester) async {
    final StaffBackend backend = StaffBackend();
    await pumpStaff(tester, backend: backend);

    await tester.enterText(find.byKey(const Key('login_email')), 'not-an-email');
    await tester.tap(find.byKey(const Key('login_submit')));
    await tester.pumpAndSettle();

    expect(backend.lastOtpEmail, isNull);
    expect(find.textContaining('valid email'), findsOneWidget);
  });

  testWidgets('a requested code opens the code step and is remembered', (tester) async {
    final StaffBackend backend = StaffBackend();
    await pumpStaff(tester, backend: backend);

    await tester.enterText(find.byKey(const Key('login_email')), 'staff@bkdash.example');
    await tester.tap(find.byKey(const Key('login_submit')));
    await tester.pumpAndSettle();

    expect(backend.lastOtpEmail, 'staff@bkdash.example');
    expect(find.byKey(const Key('otp_code')), findsOneWidget);
    expect(find.textContaining('staff@bkdash.example'), findsOneWidget);
    // Arriving from the form uses the code already sent: no duplicate request.
    expect(find.byKey(const Key('otp_resend')), findsOneWidget);
  });

  testWidgets('a correct code opens the staff shell', (tester) async {
    final StaffBackend backend = StaffBackend();
    await pumpStaff(tester, backend: backend);

    await tester.enterText(find.byKey(const Key('login_email')), 'staff@bkdash.example');
    await tester.tap(find.byKey(const Key('login_submit')));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('otp_code')), '123456');
    await tester.tap(find.byKey(const Key('otp_submit')));
    await tester.pumpAndSettle();

    expect(backend.lastOtpCode, '123456');
    expect(find.text('Staff workspace'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
  });

  testWidgets('an administrator reaches the module only an admin holds', (tester) async {
    final StaffBackend backend = StaffBackend(meRole: Role.admin);
    await pumpStaff(tester, backend: backend);

    await tester.enterText(find.byKey(const Key('login_email')), 'admin@bkdash.example');
    await tester.tap(find.byKey(const Key('login_submit')));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('otp_code')), '123456');
    await tester.tap(find.byKey(const Key('otp_submit')));
    await tester.pumpAndSettle();

    expect(find.text('Staff workspace'), findsOneWidget);

    await tester.tap(find.descendant(of: find.byType(NavigationBar), matching: find.text('More')));
    await tester.pumpAndSettle();
    expect(find.text('Admin'), findsOneWidget);

    await tester.tap(find.text('Admin'));
    await tester.pumpAndSettle();

    expect(find.text('Admin'), findsWidgets);
    expect(find.textContaining('later task'), findsOneWidget);
  });

  testWidgets('a customer code is refused with the staff-only explanation', (tester) async {
    final StaffBackend backend = StaffBackend();
    backend.mePermissions = const <String>[];
    await pumpStaff(
      tester,
      backend: backend,
      responder: (request) async {
        if (request.path == '/v1/auth/otp/request') {
          return jsonResponse(<String, Object?>{'ok': true}, statusCode: 202);
        }
        if (request.path == '/v1/auth/otp/verify') {
          return jsonResponse(<String, Object?>{
            'accessToken': staffJwt(
              staffClaims(role: Role.customer, permissions: const <String>[]),
            ),
            'refreshToken': 'refresh-1',
            'tokenType': 'Bearer',
            'expiresInSeconds': 900,
          });
        }
        return jsonResponse(<String, Object?>{'code': 'not_found'}, statusCode: 404);
      },
    );

    await tester.enterText(find.byKey(const Key('login_email')), 'customer@example.com');
    await tester.tap(find.byKey(const Key('login_submit')));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('otp_code')), '123456');
    await tester.tap(find.byKey(const Key('otp_submit')));
    await tester.pumpAndSettle();

    expect(find.text('Staff account required'), findsWidgets);
    expect(find.text('Sign out'), findsOneWidget);
  });
}
