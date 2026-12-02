import 'package:drift/drift.dart';

import 'reference_records.dart';

part 'bkd_cache_database.g.dart';

/// The offline cache of reference data.
///
/// Reference data is the half of the app that may be read while offline:
/// items, categories, units, accounts, price lists, the staff customer list and
/// the public catalog. Documents are never stored here — they are network-first
/// and always show when they were fetched (design/07).
@DriftDatabase(tables: [ReferenceRecords])
class BkdCacheDatabase extends _$BkdCacheDatabase {
  BkdCacheDatabase(super.executor);

  /// Ships at 2. Version 1 is the same table without the two columns the size
  /// cap needs ([ReferenceRecords.byteSize], [ReferenceRecords.lastUsedAt]);
  /// keeping it as the migration's source is what makes the upgrade path real
  /// rather than hypothetical, and `test/migration_test.dart` opens a file
  /// written in that older shape.
  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: (m, from, to) async {
      if (from == 1 && to >= 2) {
        // A rebuild rather than two ALTERs: the new columns are NOT NULL, and
        // SQLite cannot add one without a default. `TableMigration` creates the
        // v2 table, copies the old columns and lets the transform fill the new
        // ones, so no row is lost and no placeholder value survives.
        await m.alterTable(
          TableMigration(
            referenceRecords,
            columnTransformer: {
              // `length()` on TEXT counts characters; the cap counts bytes, and
              // an Arabic payload is two bytes per letter. The cast makes the
              // difference visible in the migration test rather than after a
              // year of under-counted rows.
              referenceRecords.byteSize: const CustomExpression<int>(
                'length(CAST(payload AS BLOB))',
              ),
              referenceRecords.lastUsedAt: referenceRecords.fetchedAt,
            },
          ),
        );
        return;
      }
      if (from > to) {
        // A downgrade means the app was rolled back under a newer database.
        // Failing loudly is the only safe answer: guessing which columns to drop
        // is how a cache silently loses the data a screen still expects.
        throw StateError(
          'the cache is at schema $from and this build only understands $to; '
          'clear the app data instead of opening it',
        );
      }
    },
    beforeOpen: (details) async {
      // Rows are only ever read by owner, kind and id; the composite primary key
      // covers that. No foreign keys are declared, so nothing to enable — the
      // cache is a flat store by design.
    },
  );
}
