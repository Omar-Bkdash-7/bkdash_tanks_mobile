import 'dart:convert';

import 'package:bkdash_core/bkdash_core.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../domain/attendance.dart';

/// The roll-call drafts on this device, one map per work date.
///
/// The record is keyed by the signed-in user, so a second clerk sharing a
/// tablet never inherits the first one's marks.
final class AttendanceDraftRecord {
  const AttendanceDraftRecord({this.days = const <String, Map<String, AttendanceDraftEntry>>{}});

  factory AttendanceDraftRecord.fromJson(Map<String, Object?> json) {
    final Object? rawDays = json['days'];
    if (rawDays is! Map<String, Object?>) {
      throw const FormatException('an attendance draft needs a days object');
    }
    final Map<String, Map<String, AttendanceDraftEntry>> days =
        <String, Map<String, AttendanceDraftEntry>>{};
    for (final day in rawDays.entries) {
      final Object? rawEntries = day.value;
      if (rawEntries is! Map<String, Object?>) {
        throw const FormatException('an attendance draft day must be an object');
      }
      final Map<String, AttendanceDraftEntry> entries = <String, AttendanceDraftEntry>{};
      for (final entry in rawEntries.entries) {
        final Object? raw = entry.value;
        if (raw is! Map<String, Object?>) {
          throw const FormatException('an attendance draft entry must be an object');
        }
        entries[entry.key] = AttendanceDraftEntry.fromJson(raw);
      }
      if (entries.isNotEmpty) days[day.key] = entries;
    }
    return AttendanceDraftRecord(days: days);
  }

  /// The newest work dates kept on the device; a draft older than this many
  /// distinct days is dropped so abandoned roll-calls cannot grow the stored
  /// record without bound.
  static const int maxDays = 31;

  /// Work-date ISO string → worker id → entry.
  final Map<String, Map<String, AttendanceDraftEntry>> days;

  bool get isEmpty => days.isEmpty;

  Map<String, AttendanceDraftEntry> forDate(BusinessDate date) =>
      days[date.iso8601] ?? const <String, AttendanceDraftEntry>{};

  /// A copy with [date]'s entries replaced; an empty map removes the date.
  AttendanceDraftRecord withDate(BusinessDate date, Map<String, AttendanceDraftEntry> entries) {
    final Map<String, Map<String, AttendanceDraftEntry>> next =
        <String, Map<String, AttendanceDraftEntry>>{...days};
    if (entries.isEmpty) {
      next.remove(date.iso8601);
    } else {
      next[date.iso8601] = Map<String, AttendanceDraftEntry>.unmodifiable(entries);
    }
    if (next.length > maxDays) {
      final List<String> keys = next.keys.toList()..sort();
      for (final String key in keys.take(next.length - maxDays)) {
        next.remove(key);
      }
    }
    return AttendanceDraftRecord(days: next);
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'days': <String, Object?>{
      for (final day in days.entries)
        day.key: <String, Object?>{
          for (final entry in day.value.entries) entry.key: entry.value.toJson(),
        },
    },
  };
}

/// Where the roll-call drafts live between launches.
abstract interface class AttendanceDraftStore {
  /// The stored drafts, or null when there are none — or when the record cannot
  /// be read, which is treated as "no draft" rather than a crash loop.
  Future<AttendanceDraftRecord?> read(String userId);

  Future<void> write(String userId, AttendanceDraftRecord record);

  Future<void> clear(String userId);
}

/// One JSON object per user under one key, so a crash mid-write cannot leave a
/// half-updated draft.
final class SharedPreferencesAttendanceDraftStore implements AttendanceDraftStore {
  SharedPreferencesAttendanceDraftStore({Future<SharedPreferences> Function()? preferences})
    : _preferences = preferences ?? SharedPreferences.getInstance;

  static const String prefix = 'bkdash.attendance.draft.';

  static String keyFor(String userId) => '$prefix$userId';

  final Future<SharedPreferences> Function() _preferences;

  @override
  Future<AttendanceDraftRecord?> read(String userId) async {
    final SharedPreferences prefs = await _preferences();
    final String? raw = prefs.getString(keyFor(userId));
    if (raw == null) return null;
    try {
      final Object? decoded = jsonDecode(raw);
      if (decoded is! Map<String, Object?>) {
        throw const FormatException('a stored attendance draft must be an object');
      }
      return AttendanceDraftRecord.fromJson(decoded);
    } on FormatException {
      await prefs.remove(keyFor(userId));
      return null;
    }
  }

  @override
  Future<void> write(String userId, AttendanceDraftRecord record) async {
    final SharedPreferences prefs = await _preferences();
    if (record.isEmpty) {
      await prefs.remove(keyFor(userId));
      return;
    }
    await prefs.setString(keyFor(userId), jsonEncode(record.toJson()));
  }

  @override
  Future<void> clear(String userId) async {
    final SharedPreferences prefs = await _preferences();
    await prefs.remove(keyFor(userId));
  }
}
