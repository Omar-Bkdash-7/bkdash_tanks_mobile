import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../domain/stock_adjustment.dart';

/// What the device keeps of a stocktake between launches.
///
/// It is an interface so a widget test never touches the platform channel. The
/// record holds counts and item labels, never a credential.
final class StocktakeDraftRecord {
  const StocktakeDraftRecord({
    required this.lines,
    this.reason,
    this.businessDate,
    this.adjustmentId,
    this.version,
  });

  factory StocktakeDraftRecord.fromJson(Map<String, Object?> json) {
    final Object? rows = json['lines'];
    if (rows is! List<Object?>) {
      throw const FormatException('a stored draft needs a lines list');
    }
    final Object? version = json['version'];
    if (version != null && version is! int) {
      throw const FormatException('a stored draft version must be an integer');
    }
    return StocktakeDraftRecord(
      lines: <StocktakeLine>[
        for (final row in rows)
          if (row is Map<String, Object?>)
            StocktakeLine.fromJson(row)
          else
            throw const FormatException('a stored draft line must be an object'),
      ],
      reason: json['reason'] is String ? json['reason']! as String : null,
      businessDate: json['businessDate'] is String ? json['businessDate']! as String : null,
      adjustmentId: json['adjustmentId'] is String ? json['adjustmentId']! as String : null,
      version: version as int?,
    );
  }

  /// The counted lines, in scan order.
  final List<StocktakeLine> lines;

  final String? reason;
  final String? businessDate;

  /// Set once the draft exists on the server; the app then patches it.
  final String? adjustmentId;
  final int? version;

  bool get isEmpty => lines.isEmpty;

  Map<String, Object?> toJson() => <String, Object?>{
    'lines': <Map<String, Object?>>[for (final line in lines) line.toJson()],
    'reason': ?reason,
    'businessDate': ?businessDate,
    'adjustmentId': ?adjustmentId,
    'version': ?version,
  };
}

/// Where one user's unfinished stocktake lives.
abstract interface class StocktakeDraftStore {
  /// The stored draft, or null when there is none — or when the record cannot
  /// be read, which is treated as "no draft" rather than a crash loop.
  Future<StocktakeDraftRecord?> read(String userId);

  Future<void> write(String userId, StocktakeDraftRecord record);

  Future<void> clear(String userId);
}

/// One JSON object per user under one key, so a crash mid-write cannot leave a
/// half-updated draft.
///
/// The user is part of the key: a second clerk signing in on the same tablet
/// must never inherit the first one's counts.
final class SharedPreferencesStocktakeDraftStore implements StocktakeDraftStore {
  SharedPreferencesStocktakeDraftStore({Future<SharedPreferences> Function()? preferences})
    : _preferences = preferences ?? SharedPreferences.getInstance;

  static const String prefix = 'bkdash.stocktake.draft.';

  static String keyFor(String userId) => '$prefix$userId';

  final Future<SharedPreferences> Function() _preferences;

  @override
  Future<StocktakeDraftRecord?> read(String userId) async {
    final SharedPreferences prefs = await _preferences();
    final String? raw = prefs.getString(keyFor(userId));
    if (raw == null) return null;
    try {
      final Object? decoded = jsonDecode(raw);
      if (decoded is! Map<String, Object?>) {
        throw const FormatException('a stored draft must be an object');
      }
      return StocktakeDraftRecord.fromJson(decoded);
    } on FormatException {
      await prefs.remove(keyFor(userId));
      return null;
    }
  }

  @override
  Future<void> write(String userId, StocktakeDraftRecord record) async {
    final SharedPreferences prefs = await _preferences();
    await prefs.setString(keyFor(userId), jsonEncode(record.toJson()));
  }

  @override
  Future<void> clear(String userId) async {
    final SharedPreferences prefs = await _preferences();
    await prefs.remove(keyFor(userId));
  }
}
