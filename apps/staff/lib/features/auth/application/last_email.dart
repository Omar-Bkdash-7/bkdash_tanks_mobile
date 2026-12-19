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
    try {
      return await _store.read();
    } on Object catch (error, stackTrace) {
      _logger.log(
        LogLevel.warning,
        'the last email could not be read',
        error: error,
        stackTrace: stackTrace,
      );
      return null;
    }
  }

  Future<void> remember(String email) async {
    try {
      await _store.write(email);
    } on Object catch (error, stackTrace) {
      _logger.log(
        LogLevel.warning,
        'the last email could not be stored',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  Future<void> clear() async {
    try {
      await _store.clear();
    } on Object catch (error, stackTrace) {
      _logger.log(
        LogLevel.warning,
        'the last email could not be cleared on sign-out',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }
}

final lastEmailProvider = Provider<LastEmail>((ref) {
  return LastEmail(ref.watch(lastEmailStoreProvider), ref.watch(loggerProvider));
});
