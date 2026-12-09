import 'dart:convert';

import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Where the unresolved money postings live between launches.
///
/// It is an interface so a widget test never touches the platform channel.
/// Unlike the session, these records are not secrets: they hold a display
/// title, an amount label and the idempotency key.
abstract interface class PendingSubmissionStore {
  /// The stored submissions, or an empty list on a first launch — or when the
  /// record is unreadable, which is treated as empty instead of a crash.
  Future<List<BkdPendingSubmission>> read();

  Future<void> write(List<BkdPendingSubmission> submissions);
}

/// One JSON array under one key, so a crash between two writes cannot leave a
/// half-updated tray.
///
/// The key is the same string on both apps' devices and survives sign-out: the
/// posting it guards may already have been accepted by the server, so dropping
/// the key would let the next retry post the amount twice. The screen that
/// shows the tray is behind the privacy flag.
final class SharedPreferencesPendingSubmissionStore implements PendingSubmissionStore {
  SharedPreferencesPendingSubmissionStore({Future<SharedPreferences> Function()? preferences})
    : _preferences = preferences ?? SharedPreferences.getInstance;

  static const String key = 'bkdash.pendingSubmissions';

  final Future<SharedPreferences> Function() _preferences;

  @override
  Future<List<BkdPendingSubmission>> read() async {
    final prefs = await _preferences();
    final raw = prefs.getString(key);
    if (raw == null) return const <BkdPendingSubmission>[];

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List<Object?>) {
        throw const FormatException('the pending submissions record is not an array');
      }
      return List<BkdPendingSubmission>.unmodifiable(
        decoded.map((entry) {
          if (entry is! Map<String, Object?>) {
            throw const FormatException('a pending submission is not an object');
          }
          return BkdPendingSubmission.fromJson(entry);
        }),
      );
    } on FormatException {
      // A record this build cannot read must not block the launch or hide a
      // possibly accepted posting behind a crash loop: drop it and start empty.
      await prefs.remove(key);
      return const <BkdPendingSubmission>[];
    }
  }

  @override
  Future<void> write(List<BkdPendingSubmission> submissions) async {
    final prefs = await _preferences();
    await prefs.setString(
      key,
      jsonEncode(<Map<String, Object?>>[for (final submission in submissions) submission.toJson()]),
    );
  }
}
