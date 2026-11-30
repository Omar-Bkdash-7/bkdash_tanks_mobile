import 'log_level.dart';
import 'log_redactor.dart';

/// The app's only logging entry point.
///
/// `core` defines the contract and the redaction; the sinks (console, file,
/// crash reporter) live in `observability`, so a feature never imports a vendor.
abstract interface class BkdashLogger {
  /// Writes one record.
  ///
  /// [fields] are structured context (ids, counts, flags), [error] and
  /// [stackTrace] the failure, and [correlationId] the server's support code so
  /// a report can be matched to a request.
  void log(
    LogLevel level,
    String message, {
    Map<String, Object?>? fields,
    Object? error,
    StackTrace? stackTrace,
    String? correlationId,
  });
}

/// Swallows everything — the default in tests and in a build with logging off.
final class NoopLogger implements BkdashLogger {
  const NoopLogger();

  @override
  void log(
    LogLevel level,
    String message, {
    Map<String, Object?>? fields,
    Object? error,
    StackTrace? stackTrace,
    String? correlationId,
  }) {}
}

/// Wraps a sink and redacts on the way in, so no sink can leak what it is
/// given: the redaction is part of the logging path, not a habit of the caller.
final class RedactingLogger implements BkdashLogger {
  RedactingLogger({required this.inner, this.redactor = const LogRedactor()});

  final BkdashLogger inner;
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
    inner.log(
      level,
      redactor.redact(message),
      fields: redactor.redactFields(fields),
      error: error == null ? null : redactor.redactValue(error),
      stackTrace: stackTrace,
      correlationId: correlationId,
    );
  }
}
