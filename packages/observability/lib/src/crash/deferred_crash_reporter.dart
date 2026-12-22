import 'dart:async';

import 'crash_reporter.dart';

/// A [CrashReporter] that holds calls until a real reporter attaches.
///
/// `main` renders the first frame before Firebase finishes initialising
/// (audit 2.2). The global error handlers and logger are installed before that
/// wait ends, so this wrapper queues every call and forwards it once [attach]
/// receives the Firebase reporter. [discard] drops the queue when the build has
/// no Firebase (a widget test or a debug build), so nothing leaks.
final class DeferredCrashReporter implements CrashReporter {
  CrashReporter? _inner;
  bool _discarded = false;
  final List<Future<void> Function(CrashReporter)> _pending = [];

  /// Whether a real reporter is already attached.
  bool get isAttached => _inner != null;

  /// Starts forwarding to [inner]; queued calls run in order.
  void attach(CrashReporter inner) {
    if (_discarded || _inner != null) return;
    _inner = inner;
    final pending = List<Future<void> Function(CrashReporter)>.of(_pending);
    _pending.clear();
    for (final call in pending) {
      unawaited(call(inner).catchError((Object _) {}));
    }
  }

  /// Drops every queued call and refuses later ones.
  void discard() {
    _discarded = true;
    _inner = null;
    _pending.clear();
  }

  @override
  Future<void> recordError(
    Object error,
    StackTrace? stackTrace, {
    bool fatal = false,
    String? correlationId,
    Map<String, Object?>? context,
  }) {
    return _forward(
      (reporter) => reporter.recordError(
        error,
        stackTrace,
        fatal: fatal,
        correlationId: correlationId,
        context: context,
      ),
    );
  }

  @override
  Future<void> log(String message, {Map<String, Object?>? fields}) {
    return _forward((reporter) => reporter.log(message, fields: fields));
  }

  @override
  Future<void> setUser(String? hashedUserId) {
    return _forward((reporter) => reporter.setUser(hashedUserId));
  }

  @override
  Future<void> setEnabled(bool enabled) {
    return _forward((reporter) => reporter.setEnabled(enabled));
  }

  Future<void> _forward(Future<void> Function(CrashReporter) call) {
    final inner = _inner;
    if (inner != null) return call(inner);
    if (_discarded) return Future<void>.value();
    _pending.add(call);
    return Future<void>.value();
  }
}
