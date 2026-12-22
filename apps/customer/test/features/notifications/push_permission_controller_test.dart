import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_customer/app/providers.dart';
import 'package:bkdash_customer/features/notifications/application/push_permission_controller.dart';
import 'package:bkdash_customer/features/notifications/application/push_registration.dart';
import 'package:bkdash_customer/features/notifications/domain/push_permission.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

final class _FakeGateway implements PushPermissionGateway {
  _FakeGateway({required this.permission, this.requestResult});

  PushPermission permission;
  bool dismissed = false;
  PushPermission? requestResult;
  int requests = 0;
  int currentReads = 0;
  bool throwOnCurrent = false;

  @override
  Future<PushPermission> current() async {
    currentReads++;
    if (throwOnCurrent) throw StateError('plugin unavailable');
    return permission;
  }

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

ProviderContainer containerFor(PushPermissionGateway? gateway) {
  return ProviderContainer(
    overrides: <Override>[
      pushPermissionGatewayProvider.overrideWithValue(gateway),
      pushRegistrationProvider.overrideWithValue(null),
      loggerProvider.overrideWithValue(const NoopLogger()),
    ],
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('an undeclared OS permission offers the priming prompt once', () async {
    final gateway = _FakeGateway(permission: PushPermission.notDetermined);
    final ProviderContainer container = containerFor(gateway);
    addTearDown(container.dispose);

    final PushPermissionState state = await container.read(pushPermissionProvider.future);

    expect(state.permission, PushPermission.notDetermined);
    expect(state.shouldPrompt, isTrue);
  });

  test('a gateway grant updates the state and calls the OS request', () async {
    final gateway = _FakeGateway(
      permission: PushPermission.notDetermined,
      requestResult: PushPermission.granted,
    );
    final ProviderContainer container = containerFor(gateway);
    addTearDown(container.dispose);
    await container.read(pushPermissionProvider.future);

    await container.read(pushPermissionProvider.notifier).request();

    expect(gateway.requests, 1);
    expect(container.read(pushPermissionProvider).value?.permission, PushPermission.granted);
  });

  test('"Not now" is persisted and stops the prompt', () async {
    final gateway = _FakeGateway(permission: PushPermission.notDetermined);
    final ProviderContainer container = containerFor(gateway);
    addTearDown(container.dispose);
    await container.read(pushPermissionProvider.future);

    await container.read(pushPermissionProvider.notifier).dismissPrompt();

    expect(gateway.dismissed, isTrue);
    final PushPermissionState state = container.read(pushPermissionProvider).value!;
    expect(state.promptDismissed, isTrue);
    expect(state.shouldPrompt, isFalse);
    expect(gateway.requests, 0);
  });

  test('a missing Firebase gateway reports unavailable and never prompts', () async {
    final ProviderContainer container = containerFor(null);
    addTearDown(container.dispose);

    final PushPermissionState state = await container.read(pushPermissionProvider.future);

    expect(state.permission, PushPermission.unavailable);
    expect(state.shouldPrompt, isFalse);
    // The settings action is a no-op without a gateway.
    await container.read(pushPermissionProvider.notifier).request();
    expect(container.read(pushPermissionProvider).value?.permission, PushPermission.unavailable);
  });

  test('a failing permission read falls back to unavailable', () async {
    final gateway = _FakeGateway(permission: PushPermission.notDetermined)..throwOnCurrent = true;
    final ProviderContainer container = containerFor(gateway);
    addTearDown(container.dispose);

    final PushPermissionState state = await container.read(pushPermissionProvider.future);

    expect(state.permission, PushPermission.unavailable);
    expect(state.promptDismissed, isTrue);
    expect(state.shouldPrompt, isFalse);
  });

  test('refresh re-reads the OS permission and updates the state', () async {
    final gateway = _FakeGateway(permission: PushPermission.denied);
    final ProviderContainer container = containerFor(gateway);
    addTearDown(container.dispose);
    await container.read(pushPermissionProvider.future);

    gateway.permission = PushPermission.granted;
    await container.read(pushPermissionProvider.notifier).refresh();

    expect(gateway.currentReads, 2);
    final PushPermissionState state = container.read(pushPermissionProvider).value!;
    expect(state.permission, PushPermission.granted);
    expect(state.promptDismissed, isFalse);
  });

  test('refresh keeps the last state when the gateway read fails', () async {
    final gateway = _FakeGateway(permission: PushPermission.denied);
    final ProviderContainer container = containerFor(gateway);
    addTearDown(container.dispose);
    await container.read(pushPermissionProvider.future);

    gateway.throwOnCurrent = true;
    await container.read(pushPermissionProvider.notifier).refresh();

    expect(gateway.currentReads, 2);
    expect(container.read(pushPermissionProvider).value?.permission, PushPermission.denied);
  });

  test('refresh removes the push device when permission is revoked', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{'bkdash.push.device.test': 'device-1'});
    final gateway = _FakeGateway(permission: PushPermission.granted);
    final List<String> removed = <String>[];
    final PushRegistration registration = PushRegistration(
      requestToken: () async => throw StateError('not used'),
      tokenRefreshes: const Stream<String>.empty(),
      register: (String token, String locale) async => throw StateError('not used'),
      remove: (String deviceId) async => removed.add(deviceId),
      preferences: SharedPreferences.getInstance,
      storageKey: 'bkdash.push.device.test',
      logger: const NoopLogger(),
    );
    final ProviderContainer container = ProviderContainer(
      overrides: <Override>[
        pushPermissionGatewayProvider.overrideWithValue(gateway),
        pushRegistrationProvider.overrideWithValue(registration),
        loggerProvider.overrideWithValue(const NoopLogger()),
      ],
    );
    addTearDown(container.dispose);
    await container.read(pushPermissionProvider.future);

    gateway.permission = PushPermission.denied;
    await container.read(pushPermissionProvider.notifier).refresh();

    expect(removed, <String>['device-1']);
    expect(container.read(pushPermissionProvider).value?.permission, PushPermission.denied);
  });
}
