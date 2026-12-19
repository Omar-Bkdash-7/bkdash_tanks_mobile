import 'package:bkdash_core/bkdash_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../data/last_email_store.dart';

/// The address the login form pre-fills after a session ends.
///
/// The screen and the sign-out purger read it through [lastEmailProvider], so
/// a test swaps the platform store for an in-memory one without touching a
/// screen.
final lastEmailStoreProvider = Provider<LastEmailStore>((ref) {
  return SharedPreferencesLastEmailStore();
});

/// The remembered sign-in address as screens and sign-out use it.
///
/// A device-store failure is logged and swallowed: remembering the address is
/// a convenience and must never block sign-in, pre-fill or sign-out.
final class LastEmail {
  LastEmail(this._store, this._logger);

  final LastEmailStore _store;
  final BkdashLogger _logger;

  Future<String?> read() async {
    String? email;
    await _guard(() async {
      email = await _store.read();
    }, 'the last email could not be read');
    return email;
  }

  Future<void> remember(String email) {
    return _guard(() => _store.write(email), 'the last email could not be stored');
  }

  Future<void> clear() {
    return _guard(_store.clear, 'the last email could not be cleared on sign-out');
  }

  Future<void> _guard(Future<void> Function() action, String message) async {
    try {
      await action();
    } on Object catch (error, stackTrace) {
      _logger.log(LogLevel.warning, message, error: error, stackTrace: stackTrace);
    }
  }
}

final lastEmailProvider = Provider<LastEmail>((ref) {
  return LastEmail(ref.watch(lastEmailStoreProvider), ref.watch(loggerProvider));
});
