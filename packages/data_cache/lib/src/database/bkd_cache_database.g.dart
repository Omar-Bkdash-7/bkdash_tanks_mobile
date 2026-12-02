// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'bkd_cache_database.dart';

// ignore_for_file: type=lint
class $ReferenceRecordsTable extends ReferenceRecords
    with TableInfo<$ReferenceRecordsTable, ReferenceRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReferenceRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _ownerIdMeta = const VerificationMeta('ownerId');
  @override
  late final GeneratedColumn<String> ownerId = GeneratedColumn<String>(
    'owner_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _recordIdMeta = const VerificationMeta('recordId');
  @override
  late final GeneratedColumn<String> recordId = GeneratedColumn<String>(
    'record_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payloadMeta = const VerificationMeta('payload');
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
    'payload',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _encryptedMeta = const VerificationMeta('encrypted');
  @override
  late final GeneratedColumn<bool> encrypted = GeneratedColumn<bool>(
    'encrypted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("encrypted" IN (0, 1))'),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _etagMeta = const VerificationMeta('etag');
  @override
  late final GeneratedColumn<String> etag = GeneratedColumn<String>(
    'etag',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _byteSizeMeta = const VerificationMeta('byteSize');
  @override
  late final GeneratedColumn<int> byteSize = GeneratedColumn<int>(
    'byte_size',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fetchedAtMeta = const VerificationMeta('fetchedAt');
  @override
  late final GeneratedColumn<DateTime> fetchedAt = GeneratedColumn<DateTime>(
    'fetched_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastUsedAtMeta = const VerificationMeta('lastUsedAt');
  @override
  late final GeneratedColumn<DateTime> lastUsedAt = GeneratedColumn<DateTime>(
    'last_used_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    ownerId,
    kind,
    recordId,
    payload,
    encrypted,
    etag,
    byteSize,
    fetchedAt,
    lastUsedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'reference_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReferenceRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('owner_id')) {
      context.handle(_ownerIdMeta, ownerId.isAcceptableOrUnknown(data['owner_id']!, _ownerIdMeta));
    } else if (isInserting) {
      context.missing(_ownerIdMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(_kindMeta, kind.isAcceptableOrUnknown(data['kind']!, _kindMeta));
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('record_id')) {
      context.handle(
        _recordIdMeta,
        recordId.isAcceptableOrUnknown(data['record_id']!, _recordIdMeta),
      );
    } else if (isInserting) {
      context.missing(_recordIdMeta);
    }
    if (data.containsKey('payload')) {
      context.handle(_payloadMeta, payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta));
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    if (data.containsKey('encrypted')) {
      context.handle(
        _encryptedMeta,
        encrypted.isAcceptableOrUnknown(data['encrypted']!, _encryptedMeta),
      );
    }
    if (data.containsKey('etag')) {
      context.handle(_etagMeta, etag.isAcceptableOrUnknown(data['etag']!, _etagMeta));
    }
    if (data.containsKey('byte_size')) {
      context.handle(
        _byteSizeMeta,
        byteSize.isAcceptableOrUnknown(data['byte_size']!, _byteSizeMeta),
      );
    } else if (isInserting) {
      context.missing(_byteSizeMeta);
    }
    if (data.containsKey('fetched_at')) {
      context.handle(
        _fetchedAtMeta,
        fetchedAt.isAcceptableOrUnknown(data['fetched_at']!, _fetchedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_fetchedAtMeta);
    }
    if (data.containsKey('last_used_at')) {
      context.handle(
        _lastUsedAtMeta,
        lastUsedAt.isAcceptableOrUnknown(data['last_used_at']!, _lastUsedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_lastUsedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {ownerId, kind, recordId};
  @override
  ReferenceRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReferenceRecord(
      ownerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_id'],
      )!,
      kind: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}kind'])!,
      recordId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}record_id'],
      )!,
      payload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload'],
      )!,
      encrypted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}encrypted'],
      )!,
      etag: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}etag']),
      byteSize: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}byte_size'],
      )!,
      fetchedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}fetched_at'],
      )!,
      lastUsedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_used_at'],
      )!,
    );
  }

  @override
  $ReferenceRecordsTable createAlias(String alias) {
    return $ReferenceRecordsTable(attachedDatabase, alias);
  }
}

class ReferenceRecord extends DataClass implements Insertable<ReferenceRecord> {
  final String ownerId;
  final String kind;
  final String recordId;

  /// JSON text; encrypted when [encrypted] is true.
  final String payload;
  final bool encrypted;
  final String? etag;

  /// UTF-8 length of [payload] as stored — the number the size cap counts.
  final int byteSize;

  /// When the server answered. Freshness is measured from here, not from the
  /// last read: a record does not become fresh again because it was read.
  final DateTime fetchedAt;

  /// The last read, which is what the size cap evicts by.
  final DateTime lastUsedAt;
  const ReferenceRecord({
    required this.ownerId,
    required this.kind,
    required this.recordId,
    required this.payload,
    required this.encrypted,
    this.etag,
    required this.byteSize,
    required this.fetchedAt,
    required this.lastUsedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['owner_id'] = Variable<String>(ownerId);
    map['kind'] = Variable<String>(kind);
    map['record_id'] = Variable<String>(recordId);
    map['payload'] = Variable<String>(payload);
    map['encrypted'] = Variable<bool>(encrypted);
    if (!nullToAbsent || etag != null) {
      map['etag'] = Variable<String>(etag);
    }
    map['byte_size'] = Variable<int>(byteSize);
    map['fetched_at'] = Variable<DateTime>(fetchedAt);
    map['last_used_at'] = Variable<DateTime>(lastUsedAt);
    return map;
  }

  ReferenceRecordsCompanion toCompanion(bool nullToAbsent) {
    return ReferenceRecordsCompanion(
      ownerId: Value(ownerId),
      kind: Value(kind),
      recordId: Value(recordId),
      payload: Value(payload),
      encrypted: Value(encrypted),
      etag: etag == null && nullToAbsent ? const Value.absent() : Value(etag),
      byteSize: Value(byteSize),
      fetchedAt: Value(fetchedAt),
      lastUsedAt: Value(lastUsedAt),
    );
  }

  factory ReferenceRecord.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReferenceRecord(
      ownerId: serializer.fromJson<String>(json['ownerId']),
      kind: serializer.fromJson<String>(json['kind']),
      recordId: serializer.fromJson<String>(json['recordId']),
      payload: serializer.fromJson<String>(json['payload']),
      encrypted: serializer.fromJson<bool>(json['encrypted']),
      etag: serializer.fromJson<String?>(json['etag']),
      byteSize: serializer.fromJson<int>(json['byteSize']),
      fetchedAt: serializer.fromJson<DateTime>(json['fetchedAt']),
      lastUsedAt: serializer.fromJson<DateTime>(json['lastUsedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'ownerId': serializer.toJson<String>(ownerId),
      'kind': serializer.toJson<String>(kind),
      'recordId': serializer.toJson<String>(recordId),
      'payload': serializer.toJson<String>(payload),
      'encrypted': serializer.toJson<bool>(encrypted),
      'etag': serializer.toJson<String?>(etag),
      'byteSize': serializer.toJson<int>(byteSize),
      'fetchedAt': serializer.toJson<DateTime>(fetchedAt),
      'lastUsedAt': serializer.toJson<DateTime>(lastUsedAt),
    };
  }

  ReferenceRecord copyWith({
    String? ownerId,
    String? kind,
    String? recordId,
    String? payload,
    bool? encrypted,
    Value<String?> etag = const Value.absent(),
    int? byteSize,
    DateTime? fetchedAt,
    DateTime? lastUsedAt,
  }) => ReferenceRecord(
    ownerId: ownerId ?? this.ownerId,
    kind: kind ?? this.kind,
    recordId: recordId ?? this.recordId,
    payload: payload ?? this.payload,
    encrypted: encrypted ?? this.encrypted,
    etag: etag.present ? etag.value : this.etag,
    byteSize: byteSize ?? this.byteSize,
    fetchedAt: fetchedAt ?? this.fetchedAt,
    lastUsedAt: lastUsedAt ?? this.lastUsedAt,
  );
  ReferenceRecord copyWithCompanion(ReferenceRecordsCompanion data) {
    return ReferenceRecord(
      ownerId: data.ownerId.present ? data.ownerId.value : this.ownerId,
      kind: data.kind.present ? data.kind.value : this.kind,
      recordId: data.recordId.present ? data.recordId.value : this.recordId,
      payload: data.payload.present ? data.payload.value : this.payload,
      encrypted: data.encrypted.present ? data.encrypted.value : this.encrypted,
      etag: data.etag.present ? data.etag.value : this.etag,
      byteSize: data.byteSize.present ? data.byteSize.value : this.byteSize,
      fetchedAt: data.fetchedAt.present ? data.fetchedAt.value : this.fetchedAt,
      lastUsedAt: data.lastUsedAt.present ? data.lastUsedAt.value : this.lastUsedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReferenceRecord(')
          ..write('ownerId: $ownerId, ')
          ..write('kind: $kind, ')
          ..write('recordId: $recordId, ')
          ..write('payload: $payload, ')
          ..write('encrypted: $encrypted, ')
          ..write('etag: $etag, ')
          ..write('byteSize: $byteSize, ')
          ..write('fetchedAt: $fetchedAt, ')
          ..write('lastUsedAt: $lastUsedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    ownerId,
    kind,
    recordId,
    payload,
    encrypted,
    etag,
    byteSize,
    fetchedAt,
    lastUsedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReferenceRecord &&
          other.ownerId == this.ownerId &&
          other.kind == this.kind &&
          other.recordId == this.recordId &&
          other.payload == this.payload &&
          other.encrypted == this.encrypted &&
          other.etag == this.etag &&
          other.byteSize == this.byteSize &&
          other.fetchedAt == this.fetchedAt &&
          other.lastUsedAt == this.lastUsedAt);
}

class ReferenceRecordsCompanion extends UpdateCompanion<ReferenceRecord> {
  final Value<String> ownerId;
  final Value<String> kind;
  final Value<String> recordId;
  final Value<String> payload;
  final Value<bool> encrypted;
  final Value<String?> etag;
  final Value<int> byteSize;
  final Value<DateTime> fetchedAt;
  final Value<DateTime> lastUsedAt;
  final Value<int> rowid;
  const ReferenceRecordsCompanion({
    this.ownerId = const Value.absent(),
    this.kind = const Value.absent(),
    this.recordId = const Value.absent(),
    this.payload = const Value.absent(),
    this.encrypted = const Value.absent(),
    this.etag = const Value.absent(),
    this.byteSize = const Value.absent(),
    this.fetchedAt = const Value.absent(),
    this.lastUsedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ReferenceRecordsCompanion.insert({
    required String ownerId,
    required String kind,
    required String recordId,
    required String payload,
    this.encrypted = const Value.absent(),
    this.etag = const Value.absent(),
    required int byteSize,
    required DateTime fetchedAt,
    required DateTime lastUsedAt,
    this.rowid = const Value.absent(),
  }) : ownerId = Value(ownerId),
       kind = Value(kind),
       recordId = Value(recordId),
       payload = Value(payload),
       byteSize = Value(byteSize),
       fetchedAt = Value(fetchedAt),
       lastUsedAt = Value(lastUsedAt);
  static Insertable<ReferenceRecord> custom({
    Expression<String>? ownerId,
    Expression<String>? kind,
    Expression<String>? recordId,
    Expression<String>? payload,
    Expression<bool>? encrypted,
    Expression<String>? etag,
    Expression<int>? byteSize,
    Expression<DateTime>? fetchedAt,
    Expression<DateTime>? lastUsedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (ownerId != null) 'owner_id': ownerId,
      if (kind != null) 'kind': kind,
      if (recordId != null) 'record_id': recordId,
      if (payload != null) 'payload': payload,
      if (encrypted != null) 'encrypted': encrypted,
      if (etag != null) 'etag': etag,
      if (byteSize != null) 'byte_size': byteSize,
      if (fetchedAt != null) 'fetched_at': fetchedAt,
      if (lastUsedAt != null) 'last_used_at': lastUsedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ReferenceRecordsCompanion copyWith({
    Value<String>? ownerId,
    Value<String>? kind,
    Value<String>? recordId,
    Value<String>? payload,
    Value<bool>? encrypted,
    Value<String?>? etag,
    Value<int>? byteSize,
    Value<DateTime>? fetchedAt,
    Value<DateTime>? lastUsedAt,
    Value<int>? rowid,
  }) {
    return ReferenceRecordsCompanion(
      ownerId: ownerId ?? this.ownerId,
      kind: kind ?? this.kind,
      recordId: recordId ?? this.recordId,
      payload: payload ?? this.payload,
      encrypted: encrypted ?? this.encrypted,
      etag: etag ?? this.etag,
      byteSize: byteSize ?? this.byteSize,
      fetchedAt: fetchedAt ?? this.fetchedAt,
      lastUsedAt: lastUsedAt ?? this.lastUsedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (ownerId.present) {
      map['owner_id'] = Variable<String>(ownerId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (recordId.present) {
      map['record_id'] = Variable<String>(recordId.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (encrypted.present) {
      map['encrypted'] = Variable<bool>(encrypted.value);
    }
    if (etag.present) {
      map['etag'] = Variable<String>(etag.value);
    }
    if (byteSize.present) {
      map['byte_size'] = Variable<int>(byteSize.value);
    }
    if (fetchedAt.present) {
      map['fetched_at'] = Variable<DateTime>(fetchedAt.value);
    }
    if (lastUsedAt.present) {
      map['last_used_at'] = Variable<DateTime>(lastUsedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReferenceRecordsCompanion(')
          ..write('ownerId: $ownerId, ')
          ..write('kind: $kind, ')
          ..write('recordId: $recordId, ')
          ..write('payload: $payload, ')
          ..write('encrypted: $encrypted, ')
          ..write('etag: $etag, ')
          ..write('byteSize: $byteSize, ')
          ..write('fetchedAt: $fetchedAt, ')
          ..write('lastUsedAt: $lastUsedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$BkdCacheDatabase extends GeneratedDatabase {
  _$BkdCacheDatabase(QueryExecutor e) : super(e);
  $BkdCacheDatabaseManager get managers => $BkdCacheDatabaseManager(this);
  late final $ReferenceRecordsTable referenceRecords = $ReferenceRecordsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [referenceRecords];
}

typedef $$ReferenceRecordsTableCreateCompanionBuilder = ReferenceRecordsCompanion Function({
  required String ownerId,
  required String kind,
  required String recordId,
  required String payload,
  Value<bool> encrypted,
  Value<String?> etag,
  required int byteSize,
  required DateTime fetchedAt,
  required DateTime lastUsedAt,
  Value<int> rowid,
});
typedef $$ReferenceRecordsTableUpdateCompanionBuilder = ReferenceRecordsCompanion Function({
  Value<String> ownerId,
  Value<String> kind,
  Value<String> recordId,
  Value<String> payload,
  Value<bool> encrypted,
  Value<String?> etag,
  Value<int> byteSize,
  Value<DateTime> fetchedAt,
  Value<DateTime> lastUsedAt,
  Value<int> rowid,
});

class $$ReferenceRecordsTableFilterComposer
    extends Composer<_$BkdCacheDatabase, $ReferenceRecordsTable> {
  $$ReferenceRecordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get ownerId =>
      $composableBuilder(column: $table.ownerId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get recordId =>
      $composableBuilder(column: $table.recordId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get encrypted =>
      $composableBuilder(column: $table.encrypted, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get etag =>
      $composableBuilder(column: $table.etag, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get byteSize =>
      $composableBuilder(column: $table.byteSize, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get fetchedAt =>
      $composableBuilder(column: $table.fetchedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get lastUsedAt =>
      $composableBuilder(column: $table.lastUsedAt, builder: (column) => ColumnFilters(column));
}

class $$ReferenceRecordsTableOrderingComposer
    extends Composer<_$BkdCacheDatabase, $ReferenceRecordsTable> {
  $$ReferenceRecordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get ownerId =>
      $composableBuilder(column: $table.ownerId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get recordId =>
      $composableBuilder(column: $table.recordId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get encrypted =>
      $composableBuilder(column: $table.encrypted, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get etag =>
      $composableBuilder(column: $table.etag, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get byteSize =>
      $composableBuilder(column: $table.byteSize, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get fetchedAt =>
      $composableBuilder(column: $table.fetchedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get lastUsedAt =>
      $composableBuilder(column: $table.lastUsedAt, builder: (column) => ColumnOrderings(column));
}

class $$ReferenceRecordsTableAnnotationComposer
    extends Composer<_$BkdCacheDatabase, $ReferenceRecordsTable> {
  $$ReferenceRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get ownerId =>
      $composableBuilder(column: $table.ownerId, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get recordId =>
      $composableBuilder(column: $table.recordId, builder: (column) => column);

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);

  GeneratedColumn<bool> get encrypted =>
      $composableBuilder(column: $table.encrypted, builder: (column) => column);

  GeneratedColumn<String> get etag =>
      $composableBuilder(column: $table.etag, builder: (column) => column);

  GeneratedColumn<int> get byteSize =>
      $composableBuilder(column: $table.byteSize, builder: (column) => column);

  GeneratedColumn<DateTime> get fetchedAt =>
      $composableBuilder(column: $table.fetchedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get lastUsedAt =>
      $composableBuilder(column: $table.lastUsedAt, builder: (column) => column);
}

class $$ReferenceRecordsTableTableManager
    extends
        RootTableManager<
          _$BkdCacheDatabase,
          $ReferenceRecordsTable,
          ReferenceRecord,
          $$ReferenceRecordsTableFilterComposer,
          $$ReferenceRecordsTableOrderingComposer,
          $$ReferenceRecordsTableAnnotationComposer,
          $$ReferenceRecordsTableCreateCompanionBuilder,
          $$ReferenceRecordsTableUpdateCompanionBuilder,
          (
            ReferenceRecord,
            BaseReferences<_$BkdCacheDatabase, $ReferenceRecordsTable, ReferenceRecord>,
          ),
          ReferenceRecord,
          PrefetchHooks Function()
        > {
  $$ReferenceRecordsTableTableManager(_$BkdCacheDatabase db, $ReferenceRecordsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReferenceRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReferenceRecordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReferenceRecordsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> ownerId = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> recordId = const Value.absent(),
                Value<String> payload = const Value.absent(),
                Value<bool> encrypted = const Value.absent(),
                Value<String?> etag = const Value.absent(),
                Value<int> byteSize = const Value.absent(),
                Value<DateTime> fetchedAt = const Value.absent(),
                Value<DateTime> lastUsedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReferenceRecordsCompanion(
                ownerId: ownerId,
                kind: kind,
                recordId: recordId,
                payload: payload,
                encrypted: encrypted,
                etag: etag,
                byteSize: byteSize,
                fetchedAt: fetchedAt,
                lastUsedAt: lastUsedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String ownerId,
                required String kind,
                required String recordId,
                required String payload,
                Value<bool> encrypted = const Value.absent(),
                Value<String?> etag = const Value.absent(),
                required int byteSize,
                required DateTime fetchedAt,
                required DateTime lastUsedAt,
                Value<int> rowid = const Value.absent(),
              }) => ReferenceRecordsCompanion.insert(
                ownerId: ownerId,
                kind: kind,
                recordId: recordId,
                payload: payload,
                encrypted: encrypted,
                etag: etag,
                byteSize: byteSize,
                fetchedAt: fetchedAt,
                lastUsedAt: lastUsedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ReferenceRecordsTable, ReferenceRecord>(table),
                  BaseReferences<_$BkdCacheDatabase, $ReferenceRecordsTable, ReferenceRecord>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ReferenceRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$BkdCacheDatabase,
      $ReferenceRecordsTable,
      ReferenceRecord,
      $$ReferenceRecordsTableFilterComposer,
      $$ReferenceRecordsTableOrderingComposer,
      $$ReferenceRecordsTableAnnotationComposer,
      $$ReferenceRecordsTableCreateCompanionBuilder,
      $$ReferenceRecordsTableUpdateCompanionBuilder,
      (
        ReferenceRecord,
        BaseReferences<_$BkdCacheDatabase, $ReferenceRecordsTable, ReferenceRecord>,
      ),
      ReferenceRecord,
      PrefetchHooks Function()
    >;

class $BkdCacheDatabaseManager {
  final _$BkdCacheDatabase _db;
  $BkdCacheDatabaseManager(this._db);
  $$ReferenceRecordsTableTableManager get referenceRecords =>
      $$ReferenceRecordsTableTableManager(_db, _db.referenceRecords);
}
