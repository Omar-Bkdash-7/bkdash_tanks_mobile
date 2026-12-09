import 'package:bkdash_staff/features/app_lock/data/device_authenticator.dart';

/// A device gate a test controls: always available, or deliberately not, and
/// one result at a time.
final class FakeDeviceAuthenticator implements DeviceAuthenticator {
  FakeDeviceAuthenticator({this.available = true, this.result = DeviceAuthResult.success});

  /// Whether the fake device has a credential.
  bool available;

  /// What the next prompt answers.
  DeviceAuthResult result;

  /// How many prompts have been shown.
  int calls = 0;

  /// The reasons the app passed to the system prompt.
  final List<String> reasons = <String>[];

  @override
  Future<bool> isAvailable() async => available;

  @override
  Future<DeviceAuthResult> authenticate({required String reason}) async {
    calls++;
    reasons.add(reason);
    return result;
  }
}
