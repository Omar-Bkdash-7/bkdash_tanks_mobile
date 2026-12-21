/// Logging sinks and the crash-reporting seam.
///
/// Vendors stay behind interfaces (design/08, ADR-006): the app composes a
/// [FanoutLogger] of a console sink and a crash-reporter sink, and a test swaps
/// in [NoopCrashReporter] without a Firebase project.
library;

export 'src/crash/crash_reporter.dart';
export 'src/crash/crash_reporter_logger.dart';
export 'src/crash/deferred_crash_reporter.dart';
export 'src/crash/error_handlers.dart';
export 'src/crash/firebase_crash_reporter.dart';
export 'src/crash/hashed_user_id.dart';
export 'src/diagnostics/correlation_history.dart';
export 'src/logging/console_log_sink.dart';
export 'src/logging/fanout_logger.dart';
