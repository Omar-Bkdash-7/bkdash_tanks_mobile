import 'package:bkdash_core/bkdash_core.dart';

/// One record a [RecordingLogger] kept.
final class LogEntry {
  const LogEntry({
    required this.level,
    required this.message,
    this.fields,
    this.error,
    this.stackTrace,
    this.correlationId,
  });

  final LogLevel level;
  final String message;
  final Map<String, Object?>? fields;
  final Object? error;
  final StackTrace? stackTrace;
  final String? correlationId;

  @override
  String toString() => '${level.name}: $message ${fields ?? ''}';
}

/// A logger that keeps what it was given, so a test can assert that a failure
/// was logged once, at the right level, with the support code — and, wrapped in
/// `RedactingLogger`, that no secret reached it.
final class RecordingLogger implements BkdashLogger {
  final List<LogEntry> records = [];

  /// The messages only, in order — the common assertion.
  List<String> get messages => [for (final entry in records) entry.message];

  /// Every record at [level].
  List<LogEntry> at(LogLevel level) => [
    for (final entry in records)
      if (entry.level == level) entry,
  ];

  /// Whether anything was logged at [level].
  bool has(LogLevel level) => at(level).isNotEmpty;

  /// The single record a test expects; fails the test when it is not exactly one.
  LogEntry get single => records.single;

  void clear() => records.clear();

  @override
  void log(
    LogLevel level,
    String message, {
    Map<String, Object?>? fields,
    Object? error,
    StackTrace? stackTrace,
    String? correlationId,
  }) {
    records.add(
      LogEntry(
        level: level,
        message: message,
        fields: fields,
        error: error,
        stackTrace: stackTrace,
        correlationId: correlationId,
      ),
    );
  }
}
