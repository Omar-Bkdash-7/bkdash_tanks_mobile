import 'package:bkdash_core/bkdash_core.dart';

/// The factory's clock, as `config.timezone` states it.
///
/// `design/05`: business dates and timestamps are shown in the factory zone
/// with a 24-hour clock, and "today" is the server's day — never the device's.
/// The zone is a fixed offset here because that is what the contract sends; a
/// real `tzdata` zone is a later decision, not something to guess now.
final class FactoryZone {
  const FactoryZone(this.offset);

  /// Reads `+03:00`, `-05:30`, `+0300` or `UTC`.
  factory FactoryZone.parse(String text) {
    final value = text.trim().toUpperCase();
    if (value == 'UTC' || value == 'Z' || value == '+00:00' || value == 'GMT') {
      return const FactoryZone(Duration.zero);
    }
    final match = RegExp(r'^([+-])(\d{2}):?(\d{2})$').firstMatch(value);
    if (match == null) {
      throw FormatException('not an offset: "$text"');
    }
    final sign = match.group(1) == '-' ? -1 : 1;
    final hours = int.parse(match.group(2)!);
    final minutes = int.parse(match.group(3)!);
    if (hours > 14 || minutes > 59) {
      throw FormatException('offset out of range: "$text"');
    }
    return FactoryZone(Duration(hours: sign * hours, minutes: sign * minutes));
  }

  /// Minutes east of UTC (negative west).
  final Duration offset;

  /// The wall-clock fields of [instant] in the factory zone.
  ///
  /// The result is a UTC-flagged [DateTime] whose fields *are* the factory wall
  /// clock — the app never needs a `tzdata` database to print `14:05`, and no
  /// device locale can shift it.
  DateTime toFactory(DateTime instant) => instant.toUtc().add(offset);

  /// The factory's calendar day for [instant].
  BusinessDate businessDate(DateTime instant) => BusinessDate.fromDateTime(toFactory(instant));

  /// The factory's "today" for a server-supplied "now".
  BusinessDate today(DateTime serverNowUtc) => businessDate(serverNowUtc);

  @override
  String toString() {
    final total = offset.inMinutes;
    final sign = total < 0 ? '-' : '+';
    final absolute = total.abs();
    final hours = (absolute ~/ 60).toString().padLeft(2, '0');
    final minutes = (absolute % 60).toString().padLeft(2, '0');
    return 'UTC$sign$hours:$minutes';
  }
}
