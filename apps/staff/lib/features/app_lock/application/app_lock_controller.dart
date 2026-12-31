import 'dart:async';

import 'package:bkdash_auth/bkdash_auth.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../auth/application/sign_out.dart';
import '../../preferences/application/preferences_controller.dart';
import '../../preferences/domain/app_lock_preferences.dart';
import '../../preferences/domain/app_preferences.dart';
import '../data/device_authenticator.dart';
import '../domain/app_lock_state.dart';

/// The device gate the lock prompts through; a widget test overrides it.
final deviceAuthenticatorProvider = Provider<DeviceAuthenticator>((ref) {
  return LocalDeviceAuthenticator();
});

/// The app lock of design 04 and ADR S03.
///
/// It turns three events into one full-screen cover: a cold start with a
/// restored session, a resume after the configured background time and the
/// configured foreground inactivity. A successful device prompt uncovers the
/// app; repeated refusals end the session, so a person who cannot pass the
/// device gate cannot keep trying forever. A device that has no credential at
/// all is let through rather than trapped in a lock that can never open.
final appLockProvider = NotifierProvider<AppLockController, AppLockState>(AppLockController.new);

final class AppLockController extends Notifier<AppLockState> {
  /// How many refused prompts end the session (design 04: fall back to
  /// re-login rather than an endless prompt).
  static const int maxFailedAttempts = 3;

  bool _coldStart = true;
  bool _foreground = true;
  bool _disposed = false;
  bool _checkingAvailability = false;
  DateTime? _backgroundedAt;
  Timer? _inactivity;

  @override
  AppLockState build() {
    ref.onDispose(() {
      _disposed = true;
      _inactivity?.cancel();
    });
    ref.listen<SessionState>(sessionStateProvider, _sessionChanged);
    ref.listen<AppPreferences>(preferencesProvider, _preferencesChanged);
    // The provider can be created after a stored session was already restored
    // (for example while startup localisations are still loading), so the
    // cold-start lock cannot rely on observing the initial transition alone.
    // Replay the current state once when it has already moved past Unknown.
    final SessionState current = ref.read(sessionStateProvider);
    if (current is! SessionUnknown) {
      // Deferred: _sessionChanged may update this notifier's state, which is
      // not allowed while it is still being built.
      Future<void>.microtask(() {
        if (_disposed) return;
        final SessionState latest = ref.read(sessionStateProvider);
        if (latest is! SessionUnknown) _sessionChanged(null, latest);
      });
    }
    return AppLockState.unlocked;
  }

  /// Records that the app left the foreground; the next [resumed] decides
  /// whether that was long enough to lock.
  void paused() {
    if (_disposed || state.authenticating) return;
    _foreground = false;
    _inactivity?.cancel();
    _backgroundedAt ??= ref.read(clockProvider).now();
  }

  /// Returns to the foreground: locks when the background stay crossed the
  /// configured delay, otherwise simply restarts the idle clock.
  void resumed() {
    if (_disposed || state.authenticating) return;
    _foreground = true;

    final DateTime? leftAt = _backgroundedAt;
    _backgroundedAt = null;
    if (state.locked) return;

    if (leftAt != null && _staffSession(ref.read(sessionStateProvider))) {
      final AppLockPreferences lock = ref.read(preferencesProvider).appLock;
      final Duration away = ref.read(clockProvider).now().difference(leftAt);
      if (lock.enabled && away >= lock.background.duration) {
        unawaited(_lockIfEnabled());
        return;
      }
    }
    _restartInactivity();
  }

  /// A tap, key press or scroll keeps the idle clock alive.
  void noteInteraction() {
    if (_disposed || !_foreground || state.locked) return;
    _restartInactivity();
  }

  /// Locks now, if the policy and the device allow it.
  Future<void> lockNow() => _lockIfEnabled();

  /// Shows the device prompt. [reason] is localised by the cover, because the
  /// controller has no build context.
  Future<void> unlock(String reason) async {
    if (_disposed || !state.locked || state.authenticating) return;
    state = state.copyWith(authenticating: true, attemptFailed: false);

    final DeviceAuthResult result = await ref
        .read(deviceAuthenticatorProvider)
        .authenticate(reason: reason);
    if (_disposed) return;

    switch (result) {
      case DeviceAuthResult.success:
        _dismissLock();
        _restartInactivity();
      case DeviceAuthResult.canceled:
        state = state.copyWith(authenticating: false);
      case DeviceAuthResult.unavailable:
        // No credential exists on this device: keeping the cover up would be a
        // loop the user could never leave (S0.3 verify).
        _dismissLock();
        _restartInactivity();
      case DeviceAuthResult.failed:
        final int attempts = state.failedAttempts + 1;
        if (attempts >= maxFailedAttempts) {
          await _endSession();
        } else {
          state = state.copyWith(
            authenticating: false,
            failedAttempts: attempts,
            attemptFailed: true,
          );
        }
    }
  }

  /// The cover's explicit way out: end the session now, without waiting for a
  /// device prompt.
  Future<void> signOut() => _endSession();

  void _sessionChanged(SessionState? previous, SessionState next) {
    if (_disposed) return;

    final Session? session = switch (next) {
      SessionSignedIn(:final session) || SessionExpired(:final session) => session,
      _ => null,
    };
    final bool staff = session != null && session.role.usesStaffApp;

    if (!staff) {
      // A signed-out app must not keep the cover over the login screen, and a
      // customer account in the wrong app is not a staff session to protect.
      if (next is SessionSignedOut || session != null) _coldStart = false;
      if (state.locked || state.authenticating) _dismissLock();
      _inactivity?.cancel();
      return;
    }

    if (_coldStart) {
      // The first staff session of the process came from the keystore, not
      // from the OTP form: this is the cold-start lock.
      _coldStart = false;
      unawaited(_lockIfEnabled());
      return;
    }

    // An interactive sign-in (OTP) is already a fresh authentication; it must
    // not immediately ask for the device credential too.
    if (previous is SessionSignedOut || previous is SessionUnknown) {
      _restartInactivity();
    }
  }

  void _preferencesChanged(AppPreferences? previous, AppPreferences next) {
    if (_disposed) return;
    if (!next.appLock.enabled) {
      _dismissLock();
      return;
    }
    if (!state.locked) _restartInactivity();
  }

  Future<void> _lockIfEnabled() async {
    if (_disposed || state.locked || _checkingAvailability) return;

    final AppLockPreferences lock = ref.read(preferencesProvider).appLock;
    if (!lock.enabled || !_staffSession(ref.read(sessionStateProvider))) return;

    _checkingAvailability = true;
    bool available;
    try {
      available = await ref.read(deviceAuthenticatorProvider).isAvailable();
    } on Object {
      available = false;
    } finally {
      _checkingAvailability = false;
    }
    if (_disposed || state.locked) return;
    if (!ref.read(preferencesProvider).appLock.enabled ||
        !_staffSession(ref.read(sessionStateProvider))) {
      return;
    }

    if (!available) {
      // No lock screen means no device credential to ask for. Log it and let
      // the session through; the alternative is a cover that can never open.
      ref
          .read(loggerProvider)
          .log(LogLevel.warning, 'the app lock was skipped: the device has no credential');
      _restartInactivity();
      return;
    }

    _inactivity?.cancel();
    state = const AppLockState(locked: true);
  }

  Future<void> _endSession() async {
    // Keep the cover up until the session is gone: dismissing it before the
    // local wipe would flash the shell the person just failed to unlock.
    _inactivity?.cancel();
    state = state.copyWith(authenticating: true);
    try {
      await ref.read(staffSignOutProvider)();
    } on Object catch (error, stackTrace) {
      ref
          .read(loggerProvider)
          .log(
            LogLevel.error,
            'the session could not be ended from the app lock',
            error: error,
            stackTrace: stackTrace,
          );
    }
    if (_disposed) return;
    // The session listener normally removes the cover; this is the fallback
    // for a store that refused even the local wipe.
    if (state.locked) _dismissLock();
  }

  void _dismissLock() {
    _inactivity?.cancel();
    if (state.locked || state.authenticating || state.attemptFailed) {
      state = AppLockState.unlocked;
    }
  }

  void _restartInactivity() {
    _inactivity?.cancel();
    if (_disposed || !_foreground || state.locked) return;

    final AppLockPreferences lock = ref.read(preferencesProvider).appLock;
    if (!lock.enabled || !_staffSession(ref.read(sessionStateProvider))) return;

    _inactivity = Timer(lock.inactivity.duration, () {
      _inactivity = null;
      if (_disposed || !_foreground || state.locked) return;
      unawaited(_lockIfEnabled());
    });
  }

  bool _staffSession(SessionState state) => switch (state) {
    SessionSignedIn(:final session) || SessionExpired(:final session) => session.role.usesStaffApp,
    _ => false,
  };
}
