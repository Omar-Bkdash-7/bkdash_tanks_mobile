import 'package:bkdash_core/bkdash_core.dart';

import '../l10n/app_localizations.dart';
import 'bidi.dart';
import 'factory_zone.dart';

/// Dates and times as the screens show them: factory zone, 24-hour clock,
/// Latin digits, relative only under 24 hours (`design/05`).
final class DateFormatter {
  const DateFormatter({
    this.dateSeparator = '/',
    this.timeSeparator = ':',
    this.isolateNumbers = true,
  });

  final String dateSeparator;
  final String timeSeparator;
  final bool isolateNumbers;

  /// `dd/MM/yyyy` for a business date — the shape the contract uses, with `/`
  /// because that is what the paper documents look like.
  String businessDate(BusinessDate date) {
    final text = '${_two(date.day)}$dateSeparator${_two(date.month)}$dateSeparator${date.year}';
    return _wrap(text);
  }

  /// `dd/MM/yyyy HH:mm` of an instant already converted with
  /// [FactoryZone.toFactory].
  String dateTime(DateTime factoryWallClock) {
    final text =
        '${_two(factoryWallClock.day)}$dateSeparator'
        '${_two(factoryWallClock.month)}$dateSeparator'
        '${factoryWallClock.year} '
        '${_two(factoryWallClock.hour)}$timeSeparator'
        '${_two(factoryWallClock.minute)}';
    return _wrap(text);
  }

  /// `hh:mm` — for a stamp that says when data was fetched, where the date is
  /// either today or carried by a separate caption.
  String hourMinute(DateTime factoryWallClock) {
    final text =
        '${_two(factoryWallClock.hour)}$timeSeparator'
        '${_two(factoryWallClock.minute)}';
    return _wrap(text);
  }

  /// `hh:mm:ss` — for logs and audit rows, where the date is already known.
  String time(DateTime factoryWallClock) {
    final text =
        '${_two(factoryWallClock.hour)}$timeSeparator'
        '${_two(factoryWallClock.minute)}$timeSeparator'
        '${_two(factoryWallClock.second)}';
    return _wrap(text);
  }

  /// Relative time for anything under 24 hours, the business date after that.
  ///
  /// [strings] is passed in rather than looked up, so this stays a pure
  /// function: the same instant formats the same way in a widget test and in a
  /// pure Dart test.
  String relative(
    DateTime instant, {
    required DateTime now,
    required AppLocalizations strings,
    required FactoryZone zone,
  }) {
    final difference = now.toUtc().difference(instant.toUtc());
    if (difference.isNegative || difference < const Duration(minutes: 1)) {
      return strings.time_justNow;
    }
    if (difference < const Duration(hours: 1)) {
      return strings.time_minutesAgo(difference.inMinutes);
    }
    if (difference < const Duration(hours: 24)) {
      return strings.time_hoursAgo(difference.inHours);
    }
    final day = zone.businessDate(instant);
    if (day == zone.businessDate(now).addDays(-1)) {
      return strings.time_yesterday;
    }
    return businessDate(day);
  }

  String _wrap(String text) => isolateNumbers ? isolateLtr(text) : text;

  static String _two(int value) => value.toString().padLeft(2, '0');
}
