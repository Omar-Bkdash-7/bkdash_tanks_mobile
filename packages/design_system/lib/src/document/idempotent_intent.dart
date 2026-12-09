import 'package:bkdash_core/bkdash_core.dart';

/// The key of one user intent, kept across every retry of that intent.
///
/// The contract's rule (design/03, design/08) is one [Idempotency-Key] per
/// intent, not one per HTTP attempt: a timeout may hide an accepted posting, so
/// the retry has to carry the same key or the server posts twice. The intent
/// clears its key only after the action completes, and [adopt] lets the
/// pending-submission tray resume a stored key after a restart.
///
/// A widget can own one privately; a screen that stores the pending submission
/// passes the key to its callback and keeps this object alive across retries.
final class BkdIdempotentIntent {
  BkdIdempotentIntent({KeyGenerator? generator}) : _generator = generator ?? RandomKeyGenerator();

  final KeyGenerator _generator;
  String? _key;
  bool _inFlight = false;

  /// The key of the current intent, created on first use.
  String get key => _key ??= _generator.newKey();

  /// True while an action is running.
  bool get inFlight => _inFlight;

  /// Whether this intent already created or adopted a key.
  bool get hasKey => _key != null;

  /// Reuses [key] from a persisted pending submission.
  ///
  /// Throws while an action is in flight: swapping the key mid-request would
  /// make the response impossible to reconcile with the stored one.
  void adopt(String key) {
    if (_inFlight) {
      throw StateError('cannot adopt an idempotency key while an action is in flight');
    }
    _key = key;
  }

  /// Runs [action] with this intent's key.
  ///
  /// The key survives a thrown action — that is the whole point of the type —
  /// and is cleared on success so the next tap is a new intent with a new key.
  /// A second concurrent call is a programming error; the button already
  /// prevents it, and the [StateError] makes a forgotten guard loud in tests.
  Future<T> run<T>(Future<T> Function(String key) action) async {
    if (_inFlight) {
      throw StateError('an idempotent intent cannot run twice at the same time');
    }
    _inFlight = true;
    try {
      final result = await action(key);
      _key = null;
      return result;
    } finally {
      _inFlight = false;
    }
  }

  /// Forgets the key without running anything (the user discarded the posting).
  void discard() {
    if (_inFlight) {
      throw StateError('cannot discard an intent while an action is in flight');
    }
    _key = null;
  }
}
