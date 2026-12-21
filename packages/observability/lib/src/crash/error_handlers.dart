import 'package:bkdash_core/bkdash_core.dart';
import 'package:flutter/foundation.dart';

/// Routes the framework's uncaught errors into the app's log chain.
///
/// The composition root installs this after Firebase has initialised and before
/// `runApp`: a Flutter build error and an uncaught platform error then reach the
/// same console and crash-reporter sinks as every handled failure.
void installErrorHandlers(BkdashLogger logger) {
  FlutterError.onError = (FlutterErrorDetails details) {
    // Keep the framework's own debug presentation; the logger adds the report.
    FlutterError.presentError(details);
    reportFlutterError(logger, details);
  };
  PlatformDispatcher.instance.onError = (Object error, StackTrace stackTrace) {
    return reportPlatformError(logger, error, stackTrace);
  };
}

/// Records one framework error with its stack through [logger].
void reportFlutterError(BkdashLogger logger, FlutterErrorDetails details) {
  logger.log(
    LogLevel.error,
    'Flutter error: ${details.exceptionAsString()}',
    error: details.exception,
    stackTrace: details.stack,
  );
}

/// Records one uncaught platform error and tells the platform it was handled.
bool reportPlatformError(BkdashLogger logger, Object error, StackTrace stackTrace) {
  logger.log(LogLevel.error, 'Uncaught platform error', error: error, stackTrace: stackTrace);
  return true;
}
