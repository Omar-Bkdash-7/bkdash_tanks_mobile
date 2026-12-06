import 'package:bkdash_core/bkdash_core.dart';

/// Sends every record to several sinks.
///
/// The app composes `FanoutLogger([ConsoleLogSink(), CrashReporterLogger(...)])`
/// so one call reaches the console and the report without any caller knowing
/// which sinks exist. A sink that throws cannot silence the others: each is
/// isolated, and the failure is dropped rather than turned into a log loop.
final class FanoutLogger implements BkdashLogger {
  FanoutLogger(this.sinks);

  final List<BkdashLogger> sinks;

  @override
  void log(
    LogLevel level,
    String message, {
    Map<String, Object?>? fields,
    Object? error,
    StackTrace? stackTrace,
    String? correlationId,
  }) {
    for (final BkdashLogger sink in sinks) {
      try {
        sink.log(
          level,
          message,
          fields: fields,
          error: error,
          stackTrace: stackTrace,
          correlationId: correlationId,
        );
      } on Object {
        // A broken sink is a bug in that sink; it must not take the app down
        // while it is trying to report why the app is in trouble.
      }
    }
  }
}
