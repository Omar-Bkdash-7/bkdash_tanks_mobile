/// A calendar date without a time or a zone — the unit the business counts in.
///
/// Orders, statements and payroll periods are dated by the factory's day, not
/// by an instant: "2026-11-30" stays 2026-11-30 whichever device writes it.
/// Converting an instant to the factory day is the caller's job (P1.6 owns the
/// time zone); this type only holds a valid Gregorian date and does date maths.
final class BusinessDate implements Comparable<BusinessDate> {
  /// Throws an [ArgumentError] when the fields are not a real date
  /// (`2026-02-30`, month 13, day 0).
  BusinessDate(int year, int month, int day) : this._validated(year, month, day);

  BusinessDate._validated(int year, int month, int day)
    : year = _checkYear(year),
      month = _checkMonth(month),
      day = _checkDay(year, month, day);

  /// Parses the contract's `YYYY-MM-DD`, and only that shape.
  factory BusinessDate.parse(String value) {
    final match = _pattern.firstMatch(value.trim());
    if (match == null) {
      throw FormatException('not a YYYY-MM-DD date: "$value"');
    }
    return BusinessDate(
      int.parse(match.group(1)!),
      int.parse(match.group(2)!),
      int.parse(match.group(3)!),
    );
  }

  /// The date of [instant]'s own fields.
  ///
  /// If [instant] is a timestamp, convert it to the factory time zone first —
  /// this constructor cannot know the zone and must not guess.
  factory BusinessDate.fromDateTime(DateTime instant) =>
      BusinessDate(instant.year, instant.month, instant.day);

  static final RegExp _pattern = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$');

  final int year;
  final int month;
  final int day;

  /// `YYYY-MM-DD`, exactly what the API accepts and returns.
  String get iso8601 =>
      '${year.toString().padLeft(4, '0')}-'
      '${month.toString().padLeft(2, '0')}-'
      '${day.toString().padLeft(2, '0')}';

  /// The UTC midnight of this date, for arithmetic and comparisons only.
  DateTime get asUtcInstant => DateTime.utc(year, month, day);

  BusinessDate addDays(int days) =>
      BusinessDate.fromDateTime(asUtcInstant.add(Duration(days: days)));

  /// Whole days from [other] to this date; negative when this one is earlier.
  int differenceInDays(BusinessDate other) => asUtcInstant.difference(other.asUtcInstant).inDays;

  bool isBefore(BusinessDate other) => compareTo(other) < 0;

  bool isAfter(BusinessDate other) => compareTo(other) > 0;

  @override
  int compareTo(BusinessDate other) => asUtcInstant.compareTo(other.asUtcInstant);

  @override
  bool operator ==(Object other) =>
      other is BusinessDate && other.year == year && other.month == month && other.day == day;

  @override
  int get hashCode => Object.hash(year, month, day);

  @override
  String toString() => iso8601;

  static int _checkYear(int year) {
    if (year < 1900 || year > 2999) {
      throw ArgumentError.value(year, 'year', 'must be between 1900 and 2999');
    }
    return year;
  }

  static int _checkMonth(int month) {
    if (month < 1 || month > 12) {
      throw ArgumentError.value(month, 'month', 'must be between 1 and 12');
    }
    return month;
  }

  static int _checkDay(int year, int month, int day) {
    if (day < 1 || day > 31) {
      throw ArgumentError.value(day, 'day', 'must be between 1 and 31');
    }
    // DateTime normalises an overflowing day (2026-02-30 → 2026-03-02), so a
    // round trip is the cheapest correct validation.
    final probe = DateTime.utc(year, month, day);
    if (probe.year != year || probe.month != month || probe.day != day) {
      throw ArgumentError('$year-$month-$day is not a real date');
    }
    return day;
  }
}
