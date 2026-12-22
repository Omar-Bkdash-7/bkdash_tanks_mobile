import 'dart:async';

import 'package:bkdash_core/bkdash_core.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../app/router.dart';
import '../../account/application/account_controller.dart';
import '../domain/notification_tap.dart';

/// The two ways a notification tap reaches the app: the launch message from a
/// terminated state and the stream while the process is alive.
///
/// A seam so widget tests can inject taps without the Firebase plugin (which
/// is not registered in the test binding).
abstract interface class NotificationTapSource {
  Future<Map<String, Object?>?> initialTap();
  Stream<Map<String, Object?>> get opened;
}

final class FirebaseNotificationTapSource implements NotificationTapSource {
  FirebaseNotificationTapSource(this._messaging);

  final FirebaseMessaging _messaging;

  @override
  Future<Map<String, Object?>?> initialTap() async {
    final RemoteMessage? message = await _messaging.getInitialMessage();
    return message?.data;
  }

  @override
  Stream<Map<String, Object?>> get opened =>
      FirebaseMessaging.onMessageOpenedApp.map((RemoteMessage message) => message.data);
}

/// The FCM-backed tap source, or null when Firebase is unavailable.
final notificationTapSourceProvider = Provider<NotificationTapSource?>((ref) {
  if (!ref.watch(firebaseReadyProvider) || Firebase.apps.isEmpty) return null;
  return FirebaseNotificationTapSource(FirebaseMessaging.instance);
});

/// Routes notification taps to their screen for the lifetime of the app.
///
/// It consumes the launch message once when the source becomes available and
/// listens to taps received while running. Each tap goes through the router's
/// normal redirect chain, so a signed-out or pending customer carries the
/// target through login and the account gates instead of bypassing them.
final notificationTapSyncProvider = Provider<void>((ref) {
  final NotificationTapSource? source = ref.watch(notificationTapSourceProvider);
  if (source == null) return;

  final BkdashLogger logger = ref.watch(loggerProvider);
  bool disposed = false;
  ref.onDispose(() => disposed = true);

  void handle(Map<String, Object?> data) {
    if (disposed) return;
    final NotificationTapTarget? target = parseCustomerNotificationTap(data);
    if (target == null) return;

    ref.read(routerProvider).go(target.location);
    if (target.refreshAccount) {
      // The approval may have landed while the app was closed: re-read /me so
      // the gate opens and the carried orders target is applied.
      unawaited(ref.read(accountProfileProvider.notifier).refresh());
    }
    logger.log(LogLevel.info, 'notification tap handled');
  }

  final StreamSubscription<Map<String, Object?>> subscription = source.opened.listen(
    handle,
    onError: (Object error, StackTrace stackTrace) {
      logger.log(
        LogLevel.warning,
        'notification tap stream failed',
        error: error,
        stackTrace: stackTrace,
      );
    },
  );
  ref.onDispose(() => unawaited(subscription.cancel()));

  unawaited(() async {
    try {
      final Map<String, Object?>? initial = await source.initialTap();
      if (initial != null) handle(initial);
    } on Object catch (error, stackTrace) {
      logger.log(
        LogLevel.warning,
        'initial notification could not be read',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }());
});
