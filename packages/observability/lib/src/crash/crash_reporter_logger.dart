import 'dart:async';

import 'package:bkdash_core/bkdash_core.dart';

import 'crash_reporter.dart';

/// Sends the app's log records to the crash reporter as breadcrumbs.
///
/// Two rules decide what a report contains:
/// * everything is redacted on the way in, through the same [LogRedactor] the
///   logger uses, so a token or an OTP cannot become a breadcrumb;
/// * an `error` record becomes a non-fatal error (with its stack trace), not a
///   line of text — Crashlytics groups on it, and a string would hide it.
///
/// The calls are fire-and-forget: a crash reporter that is slow, offline or
/// disabled must never hold up a screen. The interface still returns a Future
/// so a test can await the record it asserts.
final class CrashReporterLogger implements BkdashLogger {
  CrashReporterLogger({
    required this.reporter,
    this.threshold = LogLevel.info,
    this.redactor = const LogRedactor(),
  });

  final CrashReporter reporter;

  /// Records quieter than this are kept out of the report.
  ///
  /// `info` by default: debug lines are for the developer console and would
  /// bury the useful trail in production.
  final LogLevel threshold;

  final LogRedactor redactor;

  @override
  void log(
    LogLevel level,
    String message, {
    Map<String, Object?>? fields,
    Object? error,
    StackTrace? stackTrace,
    String? correlationId,
  }) {
    if (!threshold.allows(level)) return;

    final String redacted = redactor.redact(message);
    final Map<String, Object?>? redactedFields = redactor.redactFields(fields);

    if (level == LogLevel.error) {
      unawaited(
        reporter.recordError(
          error ?? redacted,
          stackTrace,
          correlationId: correlationId,
          context: redactedFields,
        ),
      );
      return;
    }
    unawaited(reporter.log(redacted, fields: redactedFields));
  }
}
