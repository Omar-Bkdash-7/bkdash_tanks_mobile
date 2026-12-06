import 'dart:convert';
import 'dart:developer' as developer;

import 'package:bkdash_core/bkdash_core.dart';
import 'package:flutter/foundation.dart';

/// Writes records to the developer console, and only in a debug build.
///
/// `print` is banned in this repository (it ends up in release logs without a
/// correlation id), so the sink uses `dart:developer`, which keeps the level,
/// the name and the stack trace. It redacts on the way in, like every sink.
final class ConsoleLogSink implements BkdashLogger {
  ConsoleLogSink({
    this.threshold = LogLevel.debug,
    bool? enabled,
    this.redactor = const LogRedactor(),
  }) : _enabled = enabled ?? kDebugMode;

  /// Records quieter than this are dropped.
  final LogLevel threshold;

  final bool _enabled;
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
    if (!_enabled || !threshold.allows(level)) return;

    final String suffix = correlationId == null ? '' : ' [correlation: $correlationId]';
    final Map<String, Object?>? redacted = redactor.redactFields(fields);
    final String context = redacted == null || redacted.isEmpty ? '' : ' ${jsonEncode(redacted)}';
    developer.log(
      '${redactor.redact(message)}$context$suffix',
      name: 'bkdash',
      level: level.severity * 100,
      error: error == null ? null : redactor.redactValue(error),
      stackTrace: stackTrace,
    );
  }
}
