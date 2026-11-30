/// The only way the app reads the current time.
///
/// Nothing in the app calls `DateTime.now()` directly: a test that needs a
/// stable instant overrides the [Clock] provider instead, and a screen that
/// shows "5 minutes ago" stays deterministic.
abstract interface class Clock {
  /// Now, in UTC. Anything shown to a user is converted to the factory time
  /// zone at the edge (P1.6), never here.
  DateTime now();
}

/// The real clock.
final class SystemClock implements Clock {
  const SystemClock();

  @override
  DateTime now() => DateTime.now().toUtc();
}

/// A clock a test can move by hand.
final class FixedClock implements Clock {
  FixedClock(DateTime at) : _at = at.toUtc();

  DateTime _at;

  @override
  DateTime now() => _at;

  /// Moves the clock forward, as if [duration] had passed.
  void advance(Duration duration) => _at = _at.add(duration);

  /// Jumps to [instant], so a test can cross a boundary (midnight, a token
  /// expiry) in one step.
  void set(DateTime instant) => _at = instant.toUtc();
}
