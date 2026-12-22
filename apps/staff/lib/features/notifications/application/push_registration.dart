import 'dart:async';

import 'package:bkdash_api_client/bkdash_api_client.dart';
import 'package:bkdash_auth/bkdash_auth.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../app/providers.dart';
import '../../preferences/application/preferences_controller.dart';

/// Registers this device's FCM token for the signed-in account and removes it
/// on the way out (P0.7).
///
/// It keeps the device id in plain preferences, keyed by environment. That id
/// is not a secret: it names a device row the server already scopes to the
/// caller, and it is what lets a later sign-out remove the row after a restart.
/// The FCM token itself never leaves this class except in the register call.
final class PushRegistration {
  PushRegistration({
    required this.requestToken,
    required this.tokenRefreshes,
    required this.register,
    required this.remove,
    required this.preferences,
    required this.storageKey,
    required this.logger,
  });

  final Future<String?> Function() requestToken;
  final Stream<String> tokenRefreshes;
  final Future<String> Function(String token, String locale) register;
  final Future<void> Function(String deviceId) remove;
  final Future<SharedPreferences> Function() preferences;
  final String storageKey;
  final BkdashLogger logger;

  // Cancelled by stop() when the session ends.
  // ignore: cancel_subscriptions
  StreamSubscription<String>? _refreshes;
  String? _userId;
  String? _deviceId;
  String? _lastToken;
  String _locale = 'en';
  int _generation = 0;

  /// Registers the token of [userId] when the session starts or resumes.
  ///
  /// A second call for the same user is a no-op, so a rebuild or a resume does
  /// not create another device row. A different user stops the old row first.
  Future<void> sync({required String userId, required String locale}) async {
    if (_userId == userId && _refreshes != null) return;
    if (_userId != null && _userId != userId) {
      await stop();
    }
    _userId = userId;
    _locale = locale;
    final int generation = ++_generation;

    final String? token;
    try {
      token = await requestToken();
    } on Object catch (error, stackTrace) {
      _logFailure('the FCM token could not be read', error, stackTrace);
      return;
    }
    if (token == null || token.isEmpty) {
      logger.log(
        LogLevel.info,
        'push registration skipped: the device has no FCM token or permission',
      );
      return;
    }
    await _register(token, locale, generation);

    _refreshes ??= tokenRefreshes.listen((String refreshed) {
      if (_userId == null || refreshed.isEmpty || refreshed == _lastToken) {
        return;
      }
      unawaited(_register(refreshed, _locale, _generation));
    });
  }

  /// Removes the stored device row and stops listening to token refreshes.
  ///
  /// Best effort: the local record is cleared even when the server call fails,
  /// so the next account does not inherit a device id.
  Future<void> stop() async {
    _userId = null;
    _generation++;
    final StreamSubscription<String>? refreshes = _refreshes;
    _refreshes = null;
    await refreshes?.cancel();

    String? deviceId = _deviceId;
    _deviceId = null;
    try {
      final SharedPreferences prefs = await preferences();
      deviceId ??= prefs.getString(storageKey);
      await prefs.remove(storageKey);
    } on Object catch (error, stackTrace) {
      _logFailure('the stored push device could not be read', error, stackTrace);
    }
    if (deviceId == null) return;

    try {
      await remove(deviceId);
      logger.log(LogLevel.info, 'push device removed on sign-out');
    } on Object catch (error, stackTrace) {
      _logFailure('the push device could not be removed', error, stackTrace);
    }
  }

  Future<void> _register(String token, String locale, int generation) async {
    try {
      final String deviceId = await register(token, locale);
      if (generation != _generation) {
        // The session ended while the request was in flight: do not keep the
        // row that just appeared for the next account.
        await remove(deviceId);
        return;
      }
      final SharedPreferences prefs = await preferences();
      final String? previousId = prefs.getString(storageKey);
      await prefs.setString(storageKey, deviceId);
      _deviceId = deviceId;
      _lastToken = token;
      if (previousId != null && previousId != deviceId) {
        await remove(previousId);
      }
      logger.log(LogLevel.info, 'push device registered');
    } on Object catch (error, stackTrace) {
      _logFailure('the push device could not be registered', error, stackTrace);
    }
  }

  void _logFailure(String message, Object error, StackTrace stackTrace) {
    logger.log(LogLevel.warning, message, error: error, stackTrace: stackTrace);
  }
}

/// The FCM-backed registration of this app, or null when Firebase is not
/// initialised (a widget test or a build without `google-services.json`).
final pushRegistrationProvider = Provider<PushRegistration?>((ref) {
  // Firebase initialises after the first frame (audit 2.2); watching the ready
  // flag rebuilds this provider as soon as the SDK is available.
  if (!ref.watch(firebaseReadyProvider) || Firebase.apps.isEmpty) return null;
  final AuthModule auth = ref.watch(authStackProvider);
  final AppConfig config = ref.watch(appConfigProvider);
  final FirebaseMessaging messaging = FirebaseMessaging.instance;
  return PushRegistration(
    requestToken: () async {
      // Registration never prompts on its own: the priming dialog and the
      // settings action own the OS request. Without permission the token read
      // is skipped and a later grant resyncs this session.
      final NotificationSettings settings = await messaging.getNotificationSettings();
      if (settings.authorizationStatus != AuthorizationStatus.authorized &&
          settings.authorizationStatus != AuthorizationStatus.provisional) {
        return null;
      }
      // Subscribe before register(), so the first token is not missed.
      final Completer<String?> first = Completer<String?>();
      late final StreamSubscription<String> subscription;
      subscription = messaging.onRegistered.listen((String token) {
        if (!first.isCompleted) first.complete(token);
      });
      try {
        await messaging.register();
        return await first.future.timeout(const Duration(seconds: 10), onTimeout: () => null);
      } finally {
        await subscription.cancel();
      }
    },
    tokenRefreshes: messaging.onRegistered,
    register: (String token, String locale) =>
        auth.registerDevice(token: token, platform: _devicePlatform(), locale: locale),
    remove: auth.removeDevice,
    preferences: SharedPreferences.getInstance,
    storageKey: 'bkdash.push.device.${config.environment.name}',
    logger: ref.watch(loggerProvider),
  );
});

/// Keeps the device row in step with the session: register when it opens,
/// remove it when it ends.
final pushSessionSyncProvider = Provider<void>((ref) {
  final PushRegistration? registration = ref.watch(pushRegistrationProvider);
  if (registration == null) return;

  void apply(SessionState state) {
    switch (state) {
      case SessionSignedIn(:final Session session) || SessionExpired(:final Session session):
        unawaited(
          registration.sync(
            userId: session.userId,
            locale: ref.read(preferencesProvider).language.name,
          ),
        );
      case SessionUnknown() || SessionSignedOut():
        unawaited(registration.stop());
    }
  }

  ref.listen<SessionState>(sessionStateProvider, (_, SessionState next) => apply(next));
  apply(ref.read(sessionStateProvider));
});

RegisterDeviceBodyPlatform _devicePlatform() => switch (defaultTargetPlatform) {
  TargetPlatform.android => RegisterDeviceBodyPlatform.android,
  TargetPlatform.iOS => RegisterDeviceBodyPlatform.ios,
  _ => RegisterDeviceBodyPlatform.web,
};
