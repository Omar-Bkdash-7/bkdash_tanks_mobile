import 'dart:async';

import 'package:bkdash_auth/bkdash_auth.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../app/providers.dart';
import '../../preferences/application/preferences_controller.dart';
import '../domain/push_permission.dart';
import 'push_registration.dart';

/// The notification permission seam: the OS status, the one explicit request
/// and whether the priming prompt was declined.
///
/// Widget tests replace it with a fake so the real Firebase plugin is never
/// touched, and a build without Firebase gets null from the provider.
abstract interface class PushPermissionGateway {
  Future<PushPermission> current();
  Future<PushPermission> request();
  Future<bool> promptDismissed();
  Future<void> markPromptDismissed();
}

final class FirebasePushPermissionGateway implements PushPermissionGateway {
  FirebasePushPermissionGateway(this._messaging, {required this.promptKey});

  final FirebaseMessaging _messaging;

  /// Plain preference key, one per environment, so "Not now" survives restarts.
  final String promptKey;

  @override
  Future<PushPermission> current() async => _map(await _messaging.getNotificationSettings());

  @override
  Future<PushPermission> request() async => _map(await _messaging.requestPermission());

  @override
  Future<bool> promptDismissed() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      return prefs.getBool(promptKey) ?? false;
    } on Object {
      // Storage failure must not block the prompt or crash the shell.
      return false;
    }
  }

  @override
  Future<void> markPromptDismissed() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setBool(promptKey, true);
    } on Object {
      // Best effort: the in-memory state still stops the prompt this run.
    }
  }

  static PushPermission _map(NotificationSettings settings) {
    return switch (settings.authorizationStatus) {
      AuthorizationStatus.authorized || AuthorizationStatus.provisional => PushPermission.granted,
      AuthorizationStatus.notDetermined => PushPermission.notDetermined,
      AuthorizationStatus.denied || AuthorizationStatus.deniedPermanently => PushPermission.denied,
    };
  }
}

/// The permission gateway, or null when Firebase is not initialised.
final pushPermissionGatewayProvider = Provider<PushPermissionGateway?>((ref) {
  if (!ref.watch(firebaseReadyProvider) || Firebase.apps.isEmpty) return null;
  final AppConfig config = ref.watch(appConfigProvider);
  return FirebasePushPermissionGateway(
    FirebaseMessaging.instance,
    promptKey: 'bkdash.push.prompted.${config.environment.name}',
  );
});

/// The notification permission the shell and settings read.
final pushPermissionProvider = AsyncNotifierProvider<PushPermissionController, PushPermissionState>(
  PushPermissionController.new,
);

final class PushPermissionController extends AsyncNotifier<PushPermissionState> {
  @override
  Future<PushPermissionState> build() async {
    final PushPermissionGateway? gateway = ref.watch(pushPermissionGatewayProvider);
    if (gateway == null) {
      return const PushPermissionState(
        permission: PushPermission.unavailable,
        promptDismissed: true,
      );
    }
    try {
      final List<Object> result = await Future.wait<Object>(<Future<Object>>[
        gateway.current(),
        gateway.promptDismissed(),
      ]);
      return PushPermissionState(
        permission: result[0] as PushPermission,
        promptDismissed: result[1] as bool,
      );
    } on Object catch (error, stackTrace) {
      ref
          .read(loggerProvider)
          .log(
            LogLevel.warning,
            'notification permission could not be read',
            error: error,
            stackTrace: stackTrace,
          );
      return const PushPermissionState(
        permission: PushPermission.unavailable,
        promptDismissed: true,
      );
    }
  }

  /// Asks the OS once (from the priming prompt or the settings action).
  ///
  /// A grant re-runs push registration for the current session: the startup
  /// registration skipped it while permission was missing.
  Future<void> request() async {
    final PushPermissionGateway? gateway = ref.read(pushPermissionGatewayProvider);
    if (gateway == null) return;
    final PushPermissionState current =
        state.value ??
        const PushPermissionState(permission: PushPermission.notDetermined, promptDismissed: false);
    try {
      final PushPermission next = await gateway.request();
      state = AsyncData(
        PushPermissionState(permission: next, promptDismissed: current.promptDismissed),
      );
      if (next == PushPermission.granted) {
        await _resyncRegistration();
      }
    } on Object catch (error, stackTrace) {
      ref
          .read(loggerProvider)
          .log(
            LogLevel.warning,
            'notification permission request failed',
            error: error,
            stackTrace: stackTrace,
          );
    }
  }

  /// Re-reads the OS permission after an app resume.
  ///
  /// The user can change notifications in phone settings while the app is in
  /// the background. A new grant registers the device for the current session,
  /// and a revocation removes the device row so the server stops sending to a
  /// device that cannot show the notification.
  Future<void> refresh() async {
    final PushPermissionGateway? gateway = ref.read(pushPermissionGatewayProvider);
    if (gateway == null) return;
    final PushPermissionState? current = state.value;
    try {
      final PushPermission next = await gateway.current();
      if (current == null) {
        final bool dismissed = await gateway.promptDismissed();
        state = AsyncData(PushPermissionState(permission: next, promptDismissed: dismissed));
        if (next == PushPermission.granted) {
          await _resyncRegistration();
        }
        return;
      }
      if (next == current.permission) return;
      state = AsyncData(
        PushPermissionState(permission: next, promptDismissed: current.promptDismissed),
      );
      if (next == PushPermission.granted) {
        await _resyncRegistration();
      } else {
        await _stopRegistration();
      }
    } on Object catch (error, stackTrace) {
      ref
          .read(loggerProvider)
          .log(
            LogLevel.warning,
            'notification permission could not be re-read on resume',
            error: error,
            stackTrace: stackTrace,
          );
    }
  }

  /// Remembers "Not now" so the priming explanation is not repeated on restart.
  Future<void> dismissPrompt() async {
    final PushPermissionGateway? gateway = ref.read(pushPermissionGatewayProvider);
    final PushPermissionState? current = state.value;
    if (gateway == null || current == null) return;
    await gateway.markPromptDismissed();
    state = AsyncData(PushPermissionState(permission: current.permission, promptDismissed: true));
  }

  Future<void> _stopRegistration() async {
    final PushRegistration? registration = ref.read(pushRegistrationProvider);
    if (registration == null) return;
    await registration.stop();
  }

  Future<void> _resyncRegistration() async {
    final PushRegistration? registration = ref.read(pushRegistrationProvider);
    if (registration == null) return;
    final SessionState session = ref.read(sessionStateProvider);
    final Session? signedIn = switch (session) {
      SessionSignedIn(:final Session session) || SessionExpired(:final Session session) => session,
      SessionUnknown() || SessionSignedOut() => null,
    };
    if (signedIn == null) return;
    await registration.sync(
      userId: signedIn.userId,
      locale: ref.read(preferencesProvider).language.name,
    );
  }
}
