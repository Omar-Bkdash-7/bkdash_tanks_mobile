import 'package:bkdash_core/bkdash_core.dart';

/// A clock a test moves by hand, with the two helpers a screen test keeps
/// writing by hand.
///
/// `bkdash_core` already ships `FixedClock` for production code under test; this
/// one adds a named default instant (so a suite does not repeat a literal date),
/// and [before]/[after] for the "what happened five minutes ago" fixtures.
final class FakeClock implements Clock {
  /// Starts at [at], or at 2026-01-01T00:00Z — a fixed, unremarkable instant.
  FakeClock([DateTime? at]) : _now = (at ?? defaultInstant).toUtc();

  /// The default "now" of the kit: midnight UTC on the first of the year.
  static final DateTime defaultInstant = DateTime.utc(2026, 1, 1);

  DateTime _now;

  @override
  DateTime now() => _now;

  /// Moves the clock forward.
  void advance(Duration duration) => _now = _now.add(duration);

  /// Jumps to [instant], for crossing a boundary in one step.
  void setTo(DateTime instant) => _now = instant.toUtc();

  /// The instant [duration] before now — a timestamp a screen would show.
  DateTime before(Duration duration) => _now.subtract(duration);

  /// The instant [duration] after now — an expiry, a due date.
  DateTime after(Duration duration) => _now.add(duration);
}
