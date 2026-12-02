import 'dart:convert';

import 'package:bkdash_core/bkdash_core.dart';
import 'package:drift/drift.dart';

import '../database/bkd_cache_database.dart';
import '../policy/cache_policy.dart';

/// Encrypts a payload before it reaches the disk.
///
/// ADR-005 allows exactly two states for personal data: encrypted, or absent.
/// The interface lives here, the implementation belongs to whoever owns the key
/// (P2.4 wires it to the platform keystore); the cache only decides whether it
/// may write at all.
abstract interface class CacheCipher {
  /// Turns the JSON text into the text that is stored.
  String encrypt(String plainText);

  /// Reverses [encrypt]. Throws when the ciphertext is not this device's.
  String decrypt(String cipherText);
}

/// A record that was found and may be shown.
final class CachedReference {
  const CachedReference({
    required this.payload,
    required this.fetchedAt,
    required this.freshness,
    required this.etag,
  });

  /// The record as the API sent it. Money is still a decimal string here.
  final Map<String, Object?> payload;

  /// When the server answered; the screen shows this as "updated hh:mm".
  final DateTime fetchedAt;

  final CacheFreshness freshness;

  /// The validator the server sent, so the next request can be conditional.
  final String? etag;

  /// Past its TTL but still inside the window: show it and refresh behind it.
  bool get isStale => freshness == CacheFreshness.stale;
}

/// What a write did.
enum CacheWriteOutcome {
  stored,

  /// The kind carries personal data and no cipher is configured.
  skippedPersonalData,

  /// Bigger than [CachePolicy.maxBytesPerEntry].
  skippedOversized,
}

/// The reference-data cache of one user.
///
/// Every method is scoped to the [ownerId] the instance was built with; nothing
/// takes a user id as an argument, so no call site can read another account's
/// rows by passing the wrong string.
final class ReferenceCache {
  ReferenceCache({
    required this.database,
    required this.clock,
    required this.ownerId,
    this.policy = const CachePolicy(),
    this.cipher,
  });

  final BkdCacheDatabase database;
  final Clock clock;
  final String ownerId;
  final CachePolicy policy;
  final CacheCipher? cipher;

  /// The record, or null when it is absent or older than the stale window.
  ///
  /// An expired row is deleted on the way out: keeping it would only make the
  /// size cap evict a record somebody still uses.
  Future<CachedReference?> read(ReferenceKind kind, String recordId) async {
    final row =
        await (database.select(database.referenceRecords)..where(
              (t) =>
                  t.ownerId.equals(ownerId) &
                  t.kind.equals(kind.name) &
                  t.recordId.equals(recordId),
            ))
            .getSingleOrNull();
    if (row == null) return null;

    final now = clock.now().toUtc();
    final freshness = policy.freshnessOf(kind, now.difference(row.fetchedAt.toUtc()));
    if (freshness == CacheFreshness.expired) {
      await _delete(kind, recordId);
      return null;
    }

    await (database.update(database.referenceRecords)..where(
          (t) => t.ownerId.equals(ownerId) & t.kind.equals(kind.name) & t.recordId.equals(recordId),
        ))
        .write(ReferenceRecordsCompanion(lastUsedAt: Value(now)));

    return CachedReference(
      payload: _decode(row),
      // Drift stores the instant as epoch seconds and hands back a local
      // DateTime. Returning it unconverted would show "12:00" to a device in
      // UTC+3 for a record the server answered at 09:00Z; every caller reads
      // the value as UTC and converts at the edge (design/07).
      fetchedAt: row.fetchedAt.toUtc(),
      freshness: freshness,
      etag: row.etag,
    );
  }

  /// Stores [payload] as the current answer for this record.
  ///
  /// Personal data is refused without a cipher rather than written in clear:
  /// a warning in a log is not a privacy control.
  Future<CacheWriteOutcome> write(
    ReferenceKind kind,
    String recordId,
    Map<String, Object?> payload, {
    String? etag,
  }) async {
    final json = jsonEncode(payload);
    final encrypted = kind.containsPersonalData;
    final cipher = this.cipher;
    if (encrypted && cipher == null) return CacheWriteOutcome.skippedPersonalData;

    final stored = encrypted ? cipher!.encrypt(json) : json;
    if (utf8.encode(stored).length > policy.maxBytesPerEntry) {
      return CacheWriteOutcome.skippedOversized;
    }

    final now = clock.now().toUtc();
    await database
        .into(database.referenceRecords)
        .insertOnConflictUpdate(
          ReferenceRecordsCompanion.insert(
            ownerId: ownerId,
            kind: kind.name,
            recordId: recordId,
            payload: stored,
            encrypted: Value(encrypted),
            etag: Value(etag),
            byteSize: utf8.encode(stored).length,
            fetchedAt: now,
            lastUsedAt: now,
          ),
        );
    await enforceSizeCap();
    return CacheWriteOutcome.stored;
  }

  /// Drops one record, or every record of [kind] when [recordId] is null.
  ///
  /// Called after the app's own mutation succeeds: the next read must not answer
  /// with the version the server has just replaced.
  Future<int> invalidate(ReferenceKind kind, {String? recordId}) {
    final statement = database.delete(database.referenceRecords)
      ..where((t) => t.ownerId.equals(ownerId) & t.kind.equals(kind.name));
    if (recordId != null) {
      statement.where((t) => t.recordId.equals(recordId));
    }
    return statement.go();
  }

  /// Evicts the least recently read rows until this user is under the cap.
  ///
  /// Returns how many rows went. It runs after every write, so the cap holds at
  /// the moment it matters instead of after a background sweep that may never
  /// happen.
  Future<int> enforceSizeCap() async {
    final rows =
        await (database.select(database.referenceRecords)
              ..where((t) => t.ownerId.equals(ownerId))
              ..orderBy([(t) => OrderingTerm(expression: t.lastUsedAt)]))
            .get();
    if (rows.isEmpty) return 0;

    var total = rows.fold<int>(0, (sum, row) => sum + row.byteSize);
    var evicted = 0;
    for (final row in rows) {
      if (total <= policy.maxBytesPerOwner) break;
      await _delete(ReferenceKind(row.kind), row.recordId);
      total -= row.byteSize;
      evicted++;
    }
    return evicted;
  }

  Future<void> _delete(ReferenceKind kind, String recordId) =>
      (database.delete(database.referenceRecords)..where(
            (t) =>
                t.ownerId.equals(ownerId) & t.kind.equals(kind.name) & t.recordId.equals(recordId),
          ))
          .go();

  Map<String, Object?> _decode(ReferenceRecord row) {
    final text = row.encrypted ? _requireCipher().decrypt(row.payload) : row.payload;
    final decoded = jsonDecode(text);
    if (decoded is! Map<String, Object?>) {
      throw FormatException('the cached ${row.kind}/${row.recordId} is not a JSON object');
    }
    return decoded;
  }

  CacheCipher _requireCipher() {
    final cipher = this.cipher;
    if (cipher == null) {
      throw StateError(
        'cached personal data was found but no cipher is configured; '
        'the same build that wrote it must open it',
      );
    }
    return cipher;
  }
}

/// Deletes every cached record of [ownerId], for logout.
///
/// Logout wipes even when the server call fails (design/04): a device that kept
/// the previous user's reference data after a failed logout would hand it to the
/// next person who signs in.
Future<int> purgeCachedReferences(BkdCacheDatabase database, {required String ownerId}) =>
    (database.delete(database.referenceRecords)..where((t) => t.ownerId.equals(ownerId))).go();
