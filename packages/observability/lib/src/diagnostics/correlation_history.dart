import 'dart:collection';

import 'package:bkdash_core/bkdash_core.dart';

/// Keeps the most recent server support codes for the diagnostics screen.
///
/// It wraps a logger instead of replacing it: the app installs one
/// `CorrelationHistoryLogger` around its logger chain, and every record that
/// carries a correlation id contributes the code the user may need to quote.
/// A bounded, duplicate-free list is deliberate — ten codes answer "what
/// happened just before the problem", a thousand would be noise and memory.
final class CorrelationHistory {
  CorrelationHistory({this.capacity = 10});

  /// The most codes kept; the oldest is dropped first.
  final int capacity;

  final ListQueue<String> _codes = ListQueue<String>();

  /// The codes, newest first.
  List<String> get codes => List<String>.unmodifiable(_codes.toList().reversed);

  /// Adds [correlationId] unless it is blank or already somewhere in the list.
  void add(String? correlationId) {
    final String? id = correlationId?.trim();
    if (id == null || id.isEmpty) return;
    _codes.remove(id);
    _codes.addLast(id);
    while (_codes.length > capacity) {
      _codes.removeFirst();
    }
  }

  void clear() => _codes.clear();
}

/// Records the correlation id of every record and forwards the record.
final class CorrelationHistoryLogger implements BkdashLogger {
  CorrelationHistoryLogger({required this.inner, required this.history});

  final BkdashLogger inner;
  final CorrelationHistory history;

  @override
  void log(
    LogLevel level,
    String message, {
    Map<String, Object?>? fields,
    Object? error,
    StackTrace? stackTrace,
    String? correlationId,
  }) {
    history.add(correlationId);
    inner.log(
      level,
      message,
      fields: fields,
      error: error,
      stackTrace: stackTrace,
      correlationId: correlationId,
    );
  }
}
