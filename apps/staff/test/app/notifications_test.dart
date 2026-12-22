import 'dart:async';

import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_staff/app/router.dart';
import 'package:bkdash_staff/features/notifications/application/notification_tap_sync.dart';
import 'package:bkdash_staff/features/notifications/application/push_permission_controller.dart';
import 'package:bkdash_staff/features/notifications/application/push_registration.dart';
import 'package:bkdash_staff/features/notifications/domain/push_permission.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/staff_harness.dart';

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
  await tester.tap(find.byIcon(Icons.tune));
  await tester.pumpAndSettle();
}

Future<void> scrollTo(WidgetTester tester, Key key) async {
  await tester.scrollUntilVisible(find.byKey(key), 250, scrollable: find.byType(Scrollable).last);
  await tester.pumpAndSettle();
}

void main() {
  group('notification permission UX', () {
    testWidgets('the priming prompt appears before the OS dialog and "Turn on" requests it', (
      tester,
    ) async {
      final _FakeGateway gateway = _FakeGateway(
        permission: PushPermission.notDetermined,
        requestResult: PushPermission.granted,
      );
      await pumpStaff(
        tester,
        session: staffSession(),
        overrides: <Override>[pushPermissionGatewayProvider.overrideWithValue(gateway)],
      );

      expect(find.byKey(const Key('notifications_permission_prompt')), findsOneWidget);
      expect(find.text('Turn on notifications?'), findsOneWidget);

      await tester.tap(find.byKey(const Key('notifications_permission_allow')));
      await tester.pumpAndSettle();

      expect(gateway.requests, 1);
      expect(gateway.permission, PushPermission.granted);
      expect(find.byKey(const Key('notifications_permission_prompt')), findsNothing);
    });

    testWidgets('"Not now" is remembered and does not trigger the OS request', (tester) async {
      final _FakeGateway gateway = _FakeGateway(permission: PushPermission.notDetermined);
      await pumpStaff(
        tester,
        session: staffSession(),
        overrides: <Override>[pushPermissionGatewayProvider.overrideWithValue(gateway)],
      );

      await tester.tap(find.byKey(const Key('notifications_permission_not_now')));
      await tester.pumpAndSettle();

      expect(gateway.dismissed, isTrue);
      expect(gateway.requests, 0);
      expect(find.byKey(const Key('notifications_permission_prompt')), findsNothing);

      await tester.tap(
        find.descendant(of: find.byType(NavigationBar), matching: find.text('More')),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('notifications_permission_prompt')), findsNothing);
    });

    testWidgets('settings explains a blocked permission and can ask again', (tester) async {
      final _FakeGateway gateway = _FakeGateway(
        permission: PushPermission.denied,
        requestResult: PushPermission.granted,
      );
      await pumpStaff(
        tester,
        session: staffSession(permissions: const <String>['sales:read']),
        overrides: <Override>[pushPermissionGatewayProvider.overrideWithValue(gateway)],
      );
      expect(find.byKey(const Key('notifications_permission_prompt')), findsNothing);

      await openSettings(tester);
      await scrollTo(tester, const Key('settings_notifications'));

      expect(find.byKey(const Key('settings_notifications')), findsOneWidget);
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
      await pumpStaff(
        tester,
        session: staffSession(permissions: const <String>['sales:read']),
        overrides: <Override>[
          pushPermissionGatewayProvider.overrideWithValue(gateway),
          pushRegistrationProvider.overrideWithValue(registration),
        ],
      );
      await openSettings(tester);
      await scrollTo(tester, const Key('settings_notifications'));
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
    testWidgets('a launch tap opens the invoice it names', (tester) async {
      await pumpStaff(
        tester,
        session: staffSession(),
        overrides: <Override>[
          notificationTapSourceProvider.overrideWithValue(
            _FakeTapSource(
              initial: const <String, Object?>{
                'type': 'INVOICE_REJECTED',
                'invoiceId': 'invoice-1',
              },
            ),
          ),
        ],
      );

      final ProviderContainer container = ProviderScope.containerOf(
        tester.element(find.byType(MaterialApp)),
      );
      expect(container.read(routerProvider).state.uri.path, '/sales/invoices/invoice-1');
    });

    testWidgets('a tap still respects module permissions', (tester) async {
      final StreamController<Map<String, Object?>> taps =
          StreamController<Map<String, Object?>>.broadcast();
      addTearDown(taps.close);

      await pumpStaff(
        tester,
        session: staffSession(permissions: const <String>['inventory:read']),
        overrides: <Override>[
          notificationTapSourceProvider.overrideWithValue(_FakeTapSource(opened: taps.stream)),
        ],
      );

      taps.add(const <String, Object?>{'type': 'ORDER_REQUESTED', 'orderId': 'order-1'});
      await tester.pumpAndSettle();

      final ProviderContainer container = ProviderScope.containerOf(
        tester.element(find.byType(MaterialApp)),
      );
      expect(container.read(routerProvider).state.uri.path, '/not-allowed');
    });

    testWidgets('an unknown tap payload leaves the shell on Home', (tester) async {
      await pumpStaff(
        tester,
        session: staffSession(),
        overrides: <Override>[
          notificationTapSourceProvider.overrideWithValue(
            _FakeTapSource(initial: const <String, Object?>{'type': 'UNKNOWN', 'orderId': 'o-1'}),
          ),
        ],
      );

      final ProviderContainer container = ProviderScope.containerOf(
        tester.element(find.byType(MaterialApp)),
      );
      expect(container.read(routerProvider).state.uri.path, '/home');
    });
  });
}
