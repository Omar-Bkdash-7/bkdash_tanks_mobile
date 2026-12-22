import 'dart:async';

import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_customer/app/router.dart';
import 'package:bkdash_customer/features/notifications/application/notification_tap_sync.dart';
import 'package:bkdash_customer/features/notifications/application/push_permission_controller.dart';
import 'package:bkdash_customer/features/notifications/application/push_registration.dart';
import 'package:bkdash_customer/features/notifications/domain/push_permission.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/app_harness.dart';
import '../support/fake_me_backend.dart';

final class _FakeGateway implements PushPermissionGateway {
  _FakeGateway({required this.permission, this.requestResult});

  PushPermission permission;
  bool dismissed = false;
  PushPermission? requestResult;
  int requests = 0;

  @override
  Future<PushPermission> current() async => permission;

  @override
  Future<PushPermission> request() async {
    requests++;
    permission = requestResult ?? permission;
    return permission;
  }

  @override
  Future<bool> promptDismissed() async => dismissed;

  @override
  Future<void> markPromptDismissed() async {
    dismissed = true;
  }
}

final class _FakeTapSource implements NotificationTapSource {
  _FakeTapSource({this.initial, Stream<Map<String, Object?>>? opened})
    : _opened = opened ?? const Stream<Map<String, Object?>>.empty();

  final Map<String, Object?>? initial;
  final Stream<Map<String, Object?>> _opened;

  @override
  Future<Map<String, Object?>?> initialTap() async => initial;

  @override
  Stream<Map<String, Object?>> get opened => _opened;
}

void backgroundAndResume(WidgetTester tester) {
  tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
  tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
  tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
  tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
  tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
  tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
}

Future<void> openSettings(WidgetTester tester) async {
  await tester.tap(find.text('Account'));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const Key('account_settings')));
  await tester.pumpAndSettle();
}

void main() {
  group('notification permission UX', () {
    testWidgets('the priming prompt appears once and "Not now" is remembered', (tester) async {
      final _FakeGateway gateway = _FakeGateway(permission: PushPermission.notDetermined);
      await pumpCustomer(
        tester,
        session: signedInSession(),
        overrides: <Override>[pushPermissionGatewayProvider.overrideWithValue(gateway)],
      );

      expect(find.byKey(const Key('notifications_permission_prompt')), findsOneWidget);
      expect(find.text('Turn on notifications?'), findsOneWidget);

      await tester.tap(find.byKey(const Key('notifications_permission_not_now')));
      await tester.pumpAndSettle();

      expect(gateway.dismissed, isTrue);
      expect(gateway.requests, 0);
      expect(find.byKey(const Key('notifications_permission_prompt')), findsNothing);

      // Switching tabs does not raise the explanation again in the same run.
      await tester.tap(find.text('Orders'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('notifications_permission_prompt')), findsNothing);
    });

    testWidgets('"Turn on" asks the OS once and the state becomes granted', (tester) async {
      final _FakeGateway gateway = _FakeGateway(
        permission: PushPermission.notDetermined,
        requestResult: PushPermission.granted,
      );
      await pumpCustomer(
        tester,
        session: signedInSession(),
        overrides: <Override>[pushPermissionGatewayProvider.overrideWithValue(gateway)],
      );

      await tester.tap(find.byKey(const Key('notifications_permission_allow')));
      await tester.pumpAndSettle();

      expect(gateway.requests, 1);
      expect(gateway.permission, PushPermission.granted);
      expect(find.byKey(const Key('notifications_permission_prompt')), findsNothing);
    });

    testWidgets('settings explains a blocked permission and can ask again', (tester) async {
      final _FakeGateway gateway = _FakeGateway(
        permission: PushPermission.denied,
        requestResult: PushPermission.granted,
      );
      await pumpCustomer(
        tester,
        session: signedInSession(),
        overrides: <Override>[pushPermissionGatewayProvider.overrideWithValue(gateway)],
      );
      expect(find.byKey(const Key('notifications_permission_prompt')), findsNothing);

      await openSettings(tester);
      await tester.scrollUntilVisible(
        find.byKey(const Key('settings_notifications')),
        250,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.pumpAndSettle();

      expect(find.text('Notifications'), findsOneWidget);
      expect(find.textContaining('Notifications are blocked'), findsOneWidget);

      await tester.tap(find.byKey(const Key('settings_notifications_enable')));
      await tester.pumpAndSettle();

      expect(gateway.requests, 1);
      expect(find.text('Notifications are on for this device.'), findsOneWidget);
      expect(find.byKey(const Key('settings_notifications_enable')), findsNothing);
    });

    testWidgets('resuming re-reads permission, updates Settings and resyncs registration', (
      tester,
    ) async {
      final _FakeGateway gateway = _FakeGateway(permission: PushPermission.denied);
      int tokenReads = 0;
      final PushRegistration registration = PushRegistration(
        requestToken: () async {
          tokenReads++;
          return null;
        },
        tokenRefreshes: const Stream<String>.empty(),
        register: (String token, String locale) async => throw StateError('not used'),
        remove: (String deviceId) async {},
        preferences: () async => throw StateError('not used'),
        storageKey: 'bkdash.push.device.test',
        logger: const NoopLogger(),
      );
      await pumpCustomer(
        tester,
        session: signedInSession(),
        overrides: <Override>[
          pushPermissionGatewayProvider.overrideWithValue(gateway),
          pushRegistrationProvider.overrideWithValue(registration),
        ],
      );
      await openSettings(tester);
      await tester.scrollUntilVisible(
        find.byKey(const Key('settings_notifications')),
        250,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('Notifications are blocked'), findsOneWidget);
      final int readsBefore = tokenReads;

      // The user allows notifications in phone settings and returns to the app.
      gateway.permission = PushPermission.granted;
      backgroundAndResume(tester);
      await tester.pumpAndSettle();

      expect(find.text('Notifications are on for this device.'), findsOneWidget);
      expect(find.byKey(const Key('settings_notifications_enable')), findsNothing);
      expect(tokenReads, greaterThan(readsBefore));
    });
  });

  group('notification tap routing', () {
    testWidgets('a launch tap opens the order it names', (tester) async {
      await pumpCustomer(
        tester,
        session: signedInSession(),
        overrides: <Override>[
          notificationTapSourceProvider.overrideWithValue(
            _FakeTapSource(
              initial: const <String, Object?>{
                'type': 'ORDER_STATUS_CHANGED',
                'orderId': 'order-1',
              },
            ),
          ),
        ],
      );

      final ProviderContainer container = ProviderScope.containerOf(
        tester.element(find.byType(MaterialApp)),
      );
      expect(container.read(routerProvider).state.uri.path, '/order/order-1');
    });

    testWidgets('a running tap carries a pending customer to Orders after approval', (
      tester,
    ) async {
      final FakeMeBackend backend = FakeMeBackend(status: 'PENDING_APPROVAL');
      final StreamController<Map<String, Object?>> taps =
          StreamController<Map<String, Object?>>.broadcast();
      addTearDown(taps.close);

      await pumpCustomer(
        tester,
        session: signedInSession(),
        backend: backend,
        overrides: <Override>[
          notificationTapSourceProvider.overrideWithValue(_FakeTapSource(opened: taps.stream)),
        ],
      );
      expect(find.text('Your account is under review'), findsOneWidget);
      final int meCalls = backend.calls;

      backend.status = 'ACTIVE';
      taps.add(const <String, Object?>{'type': 'CUSTOMER_APPROVED'});
      await tester.pumpAndSettle();

      final ProviderContainer container = ProviderScope.containerOf(
        tester.element(find.byType(MaterialApp)),
      );
      expect(container.read(routerProvider).state.uri.path, '/orders');
      expect(backend.calls, greaterThan(meCalls));
    });

    testWidgets('an unknown tap payload leaves the shell where it is', (tester) async {
      await pumpCustomer(
        tester,
        session: signedInSession(),
        overrides: <Override>[
          notificationTapSourceProvider.overrideWithValue(
            _FakeTapSource(
              initial: const <String, Object?>{'type': 'SOMETHING_ELSE', 'orderId': 'o-1'},
            ),
          ),
        ],
      );

      final ProviderContainer container = ProviderScope.containerOf(
        tester.element(find.byType(MaterialApp)),
      );
      expect(container.read(routerProvider).state.uri.path, '/catalogue');
    });
  });
}
