import 'package:bkdash_core/bkdash_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';

import 'crash_reporter.dart';

/// The Crashlytics implementation of [CrashReporter] (ADR-006).
///
/// Firebase is initialised by the app's composition root
/// (`Firebase.initializeApp` with `google-services.json` for Android); this
/// adapter only talks to an already-configured instance, so a test or a build
/// without Firebase can keep using [NoopCrashReporter] and never touch the
/// plugin.
///
/// Every value is redacted here as well as in `CrashReporterLogger`: the
/// adapter is a public seam, and a caller that skips the logger must still not
/// put a token in a crash report.
final class FirebaseCrashReporter implements CrashReporter {
  FirebaseCrashReporter({FirebaseCrashlytics? crashlytics, this.redactor = const LogRedactor()})
    : _crashlytics = crashlytics ?? FirebaseCrashlytics.instance;

  final FirebaseCrashlytics _crashlytics;
  final LogRedactor redactor;

  @override
  Future<void> recordError(
    Object error,
    StackTrace? stackTrace, {
    bool fatal = false,
    String? correlationId,
    Map<String, Object?>? context,
  }) async {
    if (correlationId != null && correlationId.isNotEmpty) {
      await _crashlytics.setCustomKey('correlationId', correlationId);
    }
    for (final MapEntry<String, Object?> entry
        in (redactor.redactFields(context) ?? const {}).entries) {
      final Object? value = entry.value;
      if (value == null || value is Map || value is List) continue;
      await _crashlytics.setCustomKey(entry.key, value);
    }
    await _crashlytics.recordError(
      error,
      stackTrace,
      // `reason` is the line the Crashlytics dashboard shows above the stack;
      // it must be safe to read out loud.
      reason: redactor.redact(error.toString()),
      fatal: fatal,
    );
  }

  @override
  Future<void> log(String message, {Map<String, Object?>? fields}) async {
    final Map<String, Object?> redacted =
        redactor.redactFields(fields) ?? const <String, Object?>{};
    final String suffix = redacted.isEmpty ? '' : ' $redacted';
    await _crashlytics.log(redactor.redact('$message$suffix'));
  }

  @override
  Future<void> setUser(String? hashedUserId) => _crashlytics.setUserIdentifier(hashedUserId ?? '');

  @override
  Future<void> setEnabled(bool enabled) => _crashlytics.setCrashlyticsCollectionEnabled(enabled);
}
