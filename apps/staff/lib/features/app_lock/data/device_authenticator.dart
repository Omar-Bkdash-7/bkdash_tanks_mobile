import 'package:local_auth/local_auth.dart';

/// What one device-credential prompt produced.
enum DeviceAuthResult {
  /// The device verified the user.
  success,

  /// The prompt was shown and the credential was refused.
  failed,

  /// The user or the system dismissed the prompt; nothing was verified and
  /// this is not a wrong-credential attempt.
  canceled,

  /// The device cannot authenticate right now: no secure lock screen, no
  /// enrolled biometric and no fallback credential.
  unavailable,
}

/// The device gate behind the app lock.
///
/// It is an interface so widget tests never reach a platform channel. The
/// production implementation delegates to `local_auth` with device
/// credentials allowed, because a phone without enrolled biometrics may still
/// have the PIN or pattern design 04 calls a credential.
abstract interface class DeviceAuthenticator {
  /// Whether the device can verify the user at all.
  Future<bool> isAvailable();

  /// Shows the system prompt, returning what happened.
  Future<DeviceAuthResult> authenticate({required String reason});
}

/// The `local_auth` implementation used by a real build.
final class LocalDeviceAuthenticator implements DeviceAuthenticator {
  LocalDeviceAuthenticator({LocalAuthentication? authentication})
    : _authentication = authentication ?? LocalAuthentication();

  final LocalAuthentication _authentication;

  @override
  Future<bool> isAvailable() async {
    try {
      return await _authentication.isDeviceSupported();
    } on LocalAuthException {
      return false;
    } on Object {
      // A missing plugin (an unsupported host) is not a reason to trap the
      // user behind a lock that can never open.
      return false;
    }
  }

  @override
  Future<DeviceAuthResult> authenticate({required String reason}) async {
    try {
      final bool verified = await _authentication.authenticate(
        localizedReason: reason,
        biometricOnly: false,
        // The OS may pause the app while its credential sheet is up; the
        // plugin resumes the same prompt instead of reporting a failure.
        persistAcrossBackgrounding: true,
      );
      return verified ? DeviceAuthResult.success : DeviceAuthResult.failed;
    } on LocalAuthException catch (error) {
      return switch (error.code) {
        // An unset lock screen or missing hardware cannot ever be satisfied;
        // locking again would be a loop the user cannot leave.
        LocalAuthExceptionCode.noCredentialsSet ||
        LocalAuthExceptionCode.noBiometricHardware ||
        LocalAuthExceptionCode.biometricHardwareTemporarilyUnavailable ||
        LocalAuthExceptionCode.deviceError => DeviceAuthResult.unavailable,
        LocalAuthExceptionCode.userCanceled ||
        LocalAuthExceptionCode.systemCanceled ||
        LocalAuthExceptionCode.timeout ||
        LocalAuthExceptionCode.uiUnavailable => DeviceAuthResult.canceled,
        // `noBiometricsEnrolled` is not unavailable: the same prompt accepts
        // the device PIN or pattern when biometrics are absent.
        _ => DeviceAuthResult.failed,
      };
    } on Object {
      // A channel error is a failed attempt, not a permanent lockout.
      return DeviceAuthResult.failed;
    }
  }
}
