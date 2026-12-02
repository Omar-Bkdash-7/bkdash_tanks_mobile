import 'package:drift/drift.dart';

/// One cached record of reference data, as the API returned it.
///
/// The payload is the record's JSON, not a typed DTO: the generated models
/// arrive in P2.1 and the cache must not grow a second, hand-written copy of
/// them that then disagrees. Money inside it is a decimal string because the
/// contract sends strings — nothing here ever parses it into a number.
///
/// [ownerId] is the user the record belongs to, so two accounts on one device
/// never read each other's rows and a logout can delete exactly one namespace.
class ReferenceRecords extends Table {
  TextColumn get ownerId => text()();
  TextColumn get kind => text()();
  TextColumn get recordId => text()();

  /// JSON text; encrypted when [encrypted] is true.
  TextColumn get payload => text()();
  BoolColumn get encrypted => boolean().withDefault(const Constant(false))();
  TextColumn get etag => text().nullable()();

  /// UTF-8 length of [payload] as stored — the number the size cap counts.
  IntColumn get byteSize => integer()();

  /// When the server answered. Freshness is measured from here, not from the
  /// last read: a record does not become fresh again because it was read.
  DateTimeColumn get fetchedAt => dateTime()();

  /// The last read, which is what the size cap evicts by.
  DateTimeColumn get lastUsedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {ownerId, kind, recordId};
}
