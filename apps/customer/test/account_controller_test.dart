import 'package:bkdash_auth/bkdash_auth.dart';
import 'package:bkdash_customer/app/app.dart';
import 'package:bkdash_customer/app/providers.dart';
import 'package:bkdash_customer/features/account/application/account_controller.dart';
import 'package:bkdash_customer/features/account/application/account_providers.dart';
import 'package:bkdash_customer/features/account/domain/account_profile.dart';
import 'package:bkdash_customer/features/account/domain/account_state.dart';
import 'package:bkdash_testing/bkdash_testing.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/app_harness.dart';
import 'support/fake_me_backend.dart';

/// Lets queued futures and zero-delay timers run, including the HTTP round trip.
Future<void> settle({int turns = 4}) async {
  for (var i = 0; i < turns; i++) {
    await Future<void>.delayed(const Duration(milliseconds: 10));
  }
}

ProviderContainer containerWith(
  FakeMeBackend backend, {
  Session? session,
  DioResponder? responder,
  List<Duration> delays = const <Duration>[Duration(seconds: 2)],
  bool dispose = true,
}) {
  final container = ProviderContainer(
    overrides: <Override>[
      ...customerAppOverrides(configFor('dev')),
      authStackProvider.overrideWithValue(
        authModuleFor(session: session, backend: backend, responder: responder),
      ),
      accountPollDelaysProvider.overrideWithValue(delays),
    ],
  );
  if (dispose) addTearDown(container.dispose);
  return container;
}

/// A signed-in container that keeps the gate alive, as the router does in the
/// app; without a listener a test container may dispose it and silently cancel
/// the poll timer.
Future<ProviderContainer> signedInContainer(
  FakeMeBackend backend, {
  List<Duration> delays = const <Duration>[Duration(seconds: 2)],
}) async {
  final container = containerWith(backend, session: signedInSession(), delays: delays);
  await container.read(sessionControllerProvider).restore();
  final subscription = container.listen(accountProfileProvider, (previous, next) {});
  addTearDown(subscription.close);
  return container;
}

CustomerGate gateOf(ProviderContainer container) {
  return (container.read(accountProfileProvider).value! as AccountLoaded).profile.gate;
}

void main() {
  test('a signed-out scope does not call /me', () async {
    final backend = FakeMeBackend(status: 'ACTIVE');
    final container = containerWith(backend);

    expect(await container.read(accountProfileProvider.future), isA<AccountSignedOut>());
    expect(backend.calls, 0);
  });

  test('a signed-in active account loads once and does not poll', () async {
    final backend = FakeMeBackend(status: 'ACTIVE');
    final container = await signedInContainer(backend);

    final state = await container.read(accountProfileProvider.future);

    expect(state, isA<AccountLoaded>());
    expect((state as AccountLoaded).profile.gate, CustomerGate.active);
    await settle();
    expect(backend.calls, 1);
  });

  test('a provisioning account polls until the record is ready', () async {
    final backend = FakeMeBackend(status: null, statuses: <String?>[null, 'PENDING_APPROVAL']);
    final container = await signedInContainer(
      backend,
      delays: const <Duration>[Duration.zero, Duration.zero],
    );

    final initial = await container.read(accountProfileProvider.future);
    expect((initial as AccountLoaded).profile.gate, CustomerGate.notProvisioned);

    await settle();
    expect(backend.calls, 2);
    expect(gateOf(container), CustomerGate.pendingApproval);
  });

  test('the poll budget is bounded and a manual refresh restarts it', () async {
    final backend = FakeMeBackend(status: null);
    final container = await signedInContainer(backend, delays: const <Duration>[Duration.zero]);

    await container.read(accountProfileProvider.future);
    await settle();

    expect(backend.calls, 2, reason: 'the initial read plus one poll');
    expect(gateOf(container), CustomerGate.notProvisioned);

    backend.status = 'ACTIVE';
    await container.read(accountProfileProvider.notifier).refresh();

    expect(gateOf(container), CustomerGate.active);
  });

  test('the preparing budget ends with a timeout flag and a retry starts over', () async {
    final backend = FakeMeBackend(status: null);
    final container = await signedInContainer(backend, delays: const <Duration>[Duration.zero]);

    final initial = await container.read(accountProfileProvider.future) as AccountLoaded;
    expect(initial.provisioningTimedOut, isFalse);

    await settle();
    final timedOut = container.read(accountProfileProvider).value! as AccountLoaded;
    expect(timedOut.profile.gate, CustomerGate.notProvisioned);
    expect(timedOut.provisioningTimedOut, isTrue, reason: 'the single poll is spent');
    expect(backend.calls, 2);

    backend.status = 'ACTIVE';
    await container.read(accountProfileProvider.notifier).refresh();

    final active = container.read(accountProfileProvider).value! as AccountLoaded;
    expect(active.profile.gate, CustomerGate.active);
    expect(active.provisioningTimedOut, isFalse, reason: 'a manual read owns the answer');
  });

  test('a failed final poll keeps Preparing and marks the timeout', () async {
    final backend = FakeMeBackend(status: null);
    final container = await signedInContainer(backend, delays: const <Duration>[Duration.zero]);

    await container.read(accountProfileProvider.future);
    backend.meStatus = 400;
    await settle();

    final state = container.read(accountProfileProvider).value! as AccountLoaded;
    expect(state.profile.gate, CustomerGate.notProvisioned);
    expect(state.provisioningTimedOut, isTrue);
    expect(container.read(accountProfileProvider).hasError, isFalse);
  });

  test('disposing the gate stops the provisioning poll', () async {
    final backend = FakeMeBackend(status: null);
    final container = containerWith(
      backend,
      session: signedInSession(),
      delays: const <Duration>[Duration(milliseconds: 20)],
      dispose: false,
    );
    await container.read(sessionControllerProvider).restore();
    await container.read(accountProfileProvider.future);
    expect(backend.calls, 1);

    container.dispose();
    await Future<void>.delayed(const Duration(milliseconds: 80));

    expect(backend.calls, 1, reason: 'the pending timer is cancelled with the controller');
  });

  test('a failed initial read does not auto-retry', () async {
    // A 4xx is not retried by the transport, so any extra call here would be a
    // provider retry; the screen owns the retry instead.
    final backend = FakeMeBackend(status: null)..meStatus = 400;
    final container = await signedInContainer(backend);

    final state = await container.read(accountProfileProvider.future);
    await Future<void>.delayed(const Duration(milliseconds: 500));

    expect(state, isA<AccountUnavailable>());
    expect(backend.calls, 1, reason: 'the retryable screen owns the retry');
    expect(container.read(accountProfileProvider).isLoading, isFalse);
  });

  test('a server failure on refresh does not loop an expired session', () async {
    final backend = FakeMeBackend(status: 'ACTIVE');
    var refreshes = 0;
    final container = containerWith(
      backend,
      session: expiredSession(),
      responder: (request) async {
        if (request.path == '/v1/auth/refresh') {
          refreshes++;
          return jsonResponse(<String, Object?>{
            'code': 'internal_error',
            'message': 'the identity service is unavailable',
          }, statusCode: 502);
        }
        return backend.responder(request);
      },
    );
    final subscription = container.listen(accountProfileProvider, (previous, next) {});
    addTearDown(subscription.close);

    await container.read(sessionControllerProvider).restore();
    await container.read(accountProfileProvider.future);
    await settle();

    // The restore refresh and /me's request for the expired token share one
    // single flight; a failure must settle on the retryable error screen,
    // never re-trigger /me from a re-emitted session state.
    expect(refreshes, 1);
    expect(container.read(accountProfileProvider).value, isA<AccountUnavailable>());
  });

  test('a failed refresh becomes an unavailable state and a retry recovers', () async {
    final backend = FakeMeBackend(status: null);
    final container = await signedInContainer(backend, delays: const <Duration>[Duration.zero]);

    await container.read(accountProfileProvider.future);
    backend.meStatus = 400;

    await container.read(accountProfileProvider.notifier).refresh();
    expect(container.read(accountProfileProvider).value, isA<AccountUnavailable>());

    backend.meStatus = 200;
    backend.status = 'ACTIVE';
    await container.read(accountProfileProvider.notifier).refresh();

    expect(container.read(accountProfileProvider).value, isA<AccountLoaded>());
    expect(gateOf(container), CustomerGate.active);
  });
}
