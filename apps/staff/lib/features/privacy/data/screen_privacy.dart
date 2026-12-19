import 'package:flutter/services.dart';

import '../domain/screen_privacy.dart';

/// The production implementation: one method on the staff activity's channel.
final class PlatformScreenPrivacy implements ScreenPrivacy {
  const PlatformScreenPrivacy();

  static const MethodChannel channel = MethodChannel('com.bkdash.tanks.staff/privacy');

  @override
  Future<void> setSecure(bool secure) async {
    try {
      await channel.invokeMethod<void>('setSecure', <String, Object?>{'secure': secure});
    } on MissingPluginException {
      // A host without the staff activity (a widget test, a desktop build)
      // simply has no window to secure.
    } on PlatformException {
      // Losing the flag must not take a financial screen down; the next
      // sensitive screen asks again.
    }
  }
}
