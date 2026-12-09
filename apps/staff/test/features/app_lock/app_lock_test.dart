import 'package:bkdash_auth/bkdash_auth.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_staff/features/app_lock/data/device_authenticator.dart';
import 'package:bkdash_testing/bkdash_testing.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_device_authenticator.dart';
import '../../support/staff_harness.dart';

/// The app lock is a cover over the shell: these tests drive the three ways it
/// appears and the ways it can end, through the real router and session stack.
void main() {
  const Key lockScreen = Key('app_lock_screen');
  const Key unlockButton = Key('app_lock_unlock');
  const Key signOutButton = Key('app_lock_sign_out');

  testWidgets('a restored session is locked on cold start and unlocks into the shell', (
    tester,
  ) async {
    final authenticator = FakeDeviceAuthenticator(result: DeviceAuthResult.canceled);

    await pumpStaff(tester, session: staffSession(), authenticator: authenticator);

    expect(find.byKey(lockScreen), findsOneWidget);
    expect(find.text('Unlock'), findsOneWidget);
    expect(authenticator.calls, 1, reason: 'the cover prompts as soon as it appears');
    // The shell stays mounted underneath, but the cover owns every pointer:
    // nothing behind it can be tapped or read through the lock.
    expect(find.text('Staff workspace').hitTestable(), findsNothing);

    authenticator.result = DeviceAuthResult.success;
    await tester.tap(find.byKey(unlockButton));
    await tester.pumpAndSettle();

    expect(find.byKey(lockScreen), findsNothing);
    expect(find.text('Staff workspace'), findsOneWidget);
  });

  testWidgets('a device without a credential is let through, not locked in a loop', (tester) async {
    final authenticator = FakeDeviceAuthenticator(
      available: false,
      result: DeviceAuthResult.unavailable,
    );

    await pumpStaff(tester, session: staffSession(), authenticator: authenticator);

    expect(find.byKey(lockScreen), findsNothing);
    expect(find.text('Staff workspace'), findsOneWidget);
    expect(authenticator.calls, 0, reason: 'there is no prompt to show');
  });

  testWidgets('a short background stay does not lock; the configured two minutes do', (
    tester,
  ) async {
    final clock = FakeClock();
    final authenticator = FakeDeviceAuthenticator(result: DeviceAuthResult.success);

    await pumpStaff(tester, session: staffSession(), clock: clock, authenticator: authenticator);
    expect(find.byKey(lockScreen), findsNothing, reason: 'the cold-start prompt succeeded');

    // Let the next lock stay up until the test looks at it.
    authenticator.result = DeviceAuthResult.canceled;

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    clock.advance(const Duration(minutes: 1));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();

    expect(find.byKey(lockScreen), findsNothing);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    clock.advance(const Duration(minutes: 2));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();

    expect(find.byKey(lockScreen), findsOneWidget);
  });

  testWidgets('ten idle minutes lock, and a tap postpones the countdown', (tester) async {
    final authenticator = FakeDeviceAuthenticator(result: DeviceAuthResult.success);

    await pumpStaff(tester, session: staffSession(), authenticator: authenticator);
    authenticator.result = DeviceAuthResult.canceled;

    await tester.pump(const Duration(minutes: 9));
    expect(find.byKey(lockScreen), findsNothing);

    await tester.tap(find.text('Staff workspace'));
    await tester.pump();
    await tester.pump(const Duration(minutes: 9));
    expect(find.byKey(lockScreen), findsNothing);

    await tester.pump(const Duration(minutes: 2));
    await tester.pumpAndSettle();
    expect(find.byKey(lockScreen), findsOneWidget);
  });

  testWidgets('three refused prompts end the session instead of prompting forever', (tester) async {
    final authenticator = FakeDeviceAuthenticator(result: DeviceAuthResult.failed);

    final AuthModule module = await pumpStaff(
      tester,
      session: staffSession(),
      authenticator: authenticator,
    );

    expect(find.byKey(lockScreen), findsOneWidget);
    expect(find.byKey(const Key('app_lock_failed')), findsOneWidget);
    expect(authenticator.calls, 1);

    await tester.tap(find.byKey(unlockButton));
    await tester.pumpAndSettle();
    expect(find.byKey(lockScreen), findsOneWidget);
    expect(authenticator.calls, 2);

    await tester.tap(find.byKey(unlockButton));
    await tester.pumpAndSettle();

    expect(authenticator.calls, 3);
    expect(find.byKey(lockScreen), findsNothing);
    expect(find.byKey(const Key('login_email')), findsOneWidget);
    expect(module.controller.state, isA<SessionSignedOut>());
  });

  testWidgets('the lock offers a clean sign-out when the credential cannot be used', (
    tester,
  ) async {
    final authenticator = FakeDeviceAuthenticator(result: DeviceAuthResult.canceled);
    final AuthModule module = await pumpStaff(
      tester,
      session: staffSession(),
      authenticator: authenticator,
    );

    expect(find.byKey(lockScreen), findsOneWidget);
    await tester.tap(find.byKey(signOutButton));
    await tester.pumpAndSettle();

    expect(find.byKey(lockScreen), findsNothing);
    expect(find.byKey(const Key('login_email')), findsOneWidget);
    expect(module.controller.state, isA<SessionSignedOut>());
  });

  testWidgets('a revoked session removes the lock and lands on login with the notice', (
    tester,
  ) async {
    final Session session = staffSession();
    final StaffBackend backend = StaffBackend(session: session);
    final authenticator = FakeDeviceAuthenticator(result: DeviceAuthResult.canceled);

    final AuthModule module = await pumpStaff(
      tester,
      session: session,
      authenticator: authenticator,
      responder: (request) async {
        if (request.path == '/v1/auth/refresh') {
          return jsonResponse(<String, Object?>{
            'code': 'invalid_refresh_token',
            'message': 'the refresh family was revoked',
          }, statusCode: 401);
        }
        return backend.responder(request);
      },
    );

    expect(find.byKey(lockScreen), findsOneWidget);

    // Real async: the mock transport answers through the Dio stack, which the
    // fake-async widget zone would never pump on its own.
    await tester.runAsync(
      () => expectLater(module.controller.refresh(), throwsA(isA<UnauthorizedFailure>())),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(lockScreen), findsNothing);
    expect(find.byKey(const Key('login_email')), findsOneWidget);
    expect(find.byKey(const Key('login_session_lost')), findsOneWidget);
  });
}
