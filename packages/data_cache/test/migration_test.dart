import 'dart:convert';
import 'dart:io';

import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_data_cache/bkdash_data_cache.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

/// Writes a database in the shape version 1 shipped with: the same table, but
/// without the two columns the size cap needs.
///
/// The raw driver is used on purpose — a test that built the old file with the
/// code under test would only prove that the code agrees with itself.
void writeVersion1(File file) {
  final database = sqlite3.open(file.path);
  database
    ..execute('''
      CREATE TABLE reference_records (
        owner_id TEXT NOT NULL,
        kind TEXT NOT NULL,
        record_id TEXT NOT NULL,
        payload TEXT NOT NULL,
        encrypted INTEGER NOT NULL DEFAULT 0,
        etag TEXT NULL,
        fetched_at INTEGER NOT NULL,
        PRIMARY KEY (owner_id, kind, record_id)
      )
    ''')
    ..execute(
      'INSERT INTO reference_records '
      '(owner_id, kind, record_id, payload, encrypted, etag, fetched_at) '
      'VALUES (?, ?, ?, ?, 0, ?, ?)',
      [
        'user-1',
        'items',
        'i-1',
        jsonEncode({'id': 'i-1', 'price': '12500.00', 'name': 'إسمنت 50 كغ'}),
        'W/"4"',
        DateTime.utc(2026, 12, 2, 9).millisecondsSinceEpoch ~/ 1000,
      ],
    )
    ..execute('PRAGMA user_version = 1');
  database.close();
}

void main() {
  late Directory directory;
  late File file;

  setUp(() {
    directory = Directory.systemTemp.createTempSync('bkd_cache_migration');
    file = File('${directory.path}/cache.sqlite3');
  });

  tearDown(() => directory.deleteSync(recursive: true));

  ReferenceCache cacheOn(BkdCacheDatabase database) => ReferenceCache(
    database: database,
    clock: FixedClock(DateTime.utc(2026, 12, 2, 9, 1)),
    ownerId: 'user-1',
  );

  test('a version 1 file keeps its rows and gains the two new columns', () async {
    writeVersion1(file);

    final database = openBkdCacheFile(file);
    addTearDown(database.close);

    // Inspected before any read through the cache: a read bumps the use stamp
    // on purpose, so the backfilled value is only visible right after the
    // migration.
    final row = await database
        .customSelect('SELECT byte_size, last_used_at, fetched_at FROM reference_records')
        .getSingle();
    final payloadLength = utf8
        .encode(jsonEncode({'id': 'i-1', 'price': '12500.00', 'name': 'إسمنت 50 كغ'}))
        .length;
    expect(row.read<int>('byte_size'), payloadLength);
    expect(row.read<int>('last_used_at'), row.read<int>('fetched_at'));
    expect(
      await database
          .customSelect('SELECT user_version FROM pragma_user_version')
          .getSingle()
          .then((row) => row.read<int>('user_version')),
      2,
    );

    final hit = await cacheOn(database).read(ReferenceKind.items, 'i-1');

    expect(hit, isNotNull);
    expect(hit!.payload, {'id': 'i-1', 'price': '12500.00', 'name': 'إسمنت 50 كغ'});
    expect(hit.etag, 'W/"4"');
    expect(hit.fetchedAt, DateTime.utc(2026, 12, 2, 9));

    final columns = await database.customSelect('PRAGMA table_info(reference_records)').get();
    expect(
      columns.map((column) => column.read<String>('name')),
      containsAll(['byte_size', 'last_used_at']),
    );
  });

  test('opening an upgraded file again does not migrate twice', () async {
    writeVersion1(file);

    final first = openBkdCacheFile(file);
    await first.customSelect('SELECT 1').get();
    await first.close();

    final second = openBkdCacheFile(file);
    addTearDown(second.close);

    expect(
      await second
          .customSelect('SELECT user_version FROM pragma_user_version')
          .getSingle()
          .then((row) => row.read<int>('user_version')),
      2,
    );
    expect((await cacheOn(second).read(ReferenceKind.items, 'i-1'))!.payload['price'], '12500.00');
  });

  test('a newer database than this build understands is refused', () async {
    writeVersion1(file);
    final raw = sqlite3.open(file.path);
    raw
      ..execute('PRAGMA user_version = 3')
      ..close();

    final database = openBkdCacheFile(file);
    addTearDown(database.close);

    await expectLater(
      database.customSelect('SELECT 1').get(),
      throwsA(
        isA<StateError>().having(
          (error) => error.message,
          'message',
          contains('only understands 2'),
        ),
      ),
    );
  });

  test('an empty path becomes a version 2 database with the current table', () async {
    final database = openBkdCacheFile(file);
    addTearDown(database.close);

    expect(database.schemaVersion, 2);
    expect(
      await database
          .customSelect('SELECT user_version FROM pragma_user_version')
          .getSingle()
          .then((row) => row.read<int>('user_version')),
      2,
    );
    expect(
      await database
          .customSelect('PRAGMA table_info(reference_records)')
          .get()
          .then((rows) => rows.length),
      9,
    );
  });
}
