import 'package:bkdash_auth/bkdash_auth.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import 'last_email.dart';
import 'otp_service.dart';

/// Signs out of the staff app and clears the sign-in conveniences.
///
/// The server revoke is best effort and the local session wipe is not (design
/// 04); the last email and the OTP cooldown are removed too, so the next person
/// on the device starts from a clean form.
///
/// It lives behind a provider so the app-lock fallback, which has no
/// `WidgetRef`, ends the session exactly the way the sign-out button does.
final staffSignOutProvider = Provider<Future<void> Function()>((ref) {
  return () async {
    final BkdashLogger logger = ref.read(loggerProvider);

    try {
      await ref.read(lastEmailStoreProvider).clear();
    } on Object catch (error, stackTrace) {
      logger.log(
        LogLevel.warning,
        'the last email could not be cleared on sign-out',
        error: error,
        stackTrace: stackTrace,
      );
    }

    try {
      await ref.read(otpCooldownStoreProvider).write(null);
    } on Object catch (error, stackTrace) {
      logger.log(
        LogLevel.warning,
        'the OTP cooldown could not be cleared on sign-out',
        error: error,
        stackTrace: stackTrace,
      );
    }

    await ref.read(authModuleProvider).signOut();
  };
});

/// The widget-facing name kept by every sign-out button.
Future<void> signOutStaff(WidgetRef ref) => ref.read(staffSignOutProvider)();
