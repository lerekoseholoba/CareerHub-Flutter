// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $ApplicationsTableTable extends ApplicationsTable
    with TableInfo<$ApplicationsTableTable, ApplicationEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ApplicationsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _jobListingIdMeta = const VerificationMeta(
    'jobListingId',
  );
  @override
  late final GeneratedColumn<String> jobListingId = GeneratedColumn<String>(
    'job_listing_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _jobTitleMeta = const VerificationMeta(
    'jobTitle',
  );
  @override
  late final GeneratedColumn<String> jobTitle = GeneratedColumn<String>(
    'job_title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _companyMeta = const VerificationMeta(
    'company',
  );
  @override
  late final GeneratedColumn<String> company = GeneratedColumn<String>(
    'company',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dateAppliedMeta = const VerificationMeta(
    'dateApplied',
  );
  @override
  late final GeneratedColumn<DateTime> dateApplied = GeneratedColumn<DateTime>(
    'date_applied',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    jobListingId,
    jobTitle,
    company,
    dateApplied,
    status,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'applications_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<ApplicationEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('job_listing_id')) {
      context.handle(
        _jobListingIdMeta,
        jobListingId.isAcceptableOrUnknown(
          data['job_listing_id']!,
          _jobListingIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_jobListingIdMeta);
    }
    if (data.containsKey('job_title')) {
      context.handle(
        _jobTitleMeta,
        jobTitle.isAcceptableOrUnknown(data['job_title']!, _jobTitleMeta),
      );
    } else if (isInserting) {
      context.missing(_jobTitleMeta);
    }
    if (data.containsKey('company')) {
      context.handle(
        _companyMeta,
        company.isAcceptableOrUnknown(data['company']!, _companyMeta),
      );
    }
    if (data.containsKey('date_applied')) {
      context.handle(
        _dateAppliedMeta,
        dateApplied.isAcceptableOrUnknown(
          data['date_applied']!,
          _dateAppliedMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_dateAppliedMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ApplicationEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ApplicationEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      jobListingId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}job_listing_id'],
      )!,
      jobTitle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}job_title'],
      )!,
      company: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}company'],
      ),
      dateApplied: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date_applied'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
    );
  }

  @override
  $ApplicationsTableTable createAlias(String alias) {
    return $ApplicationsTableTable(attachedDatabase, alias);
  }
}

class ApplicationEntry extends DataClass
    implements Insertable<ApplicationEntry> {
  final int id;
  final String jobListingId;
  final String jobTitle;
  final String? company;
  final DateTime dateApplied;
  final String status;
  const ApplicationEntry({
    required this.id,
    required this.jobListingId,
    required this.jobTitle,
    this.company,
    required this.dateApplied,
    required this.status,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['job_listing_id'] = Variable<String>(jobListingId);
    map['job_title'] = Variable<String>(jobTitle);
    if (!nullToAbsent || company != null) {
      map['company'] = Variable<String>(company);
    }
    map['date_applied'] = Variable<DateTime>(dateApplied);
    map['status'] = Variable<String>(status);
    return map;
  }

  ApplicationsTableCompanion toCompanion(bool nullToAbsent) {
    return ApplicationsTableCompanion(
      id: Value(id),
      jobListingId: Value(jobListingId),
      jobTitle: Value(jobTitle),
      company: company == null && nullToAbsent
          ? const Value.absent()
          : Value(company),
      dateApplied: Value(dateApplied),
      status: Value(status),
    );
  }

  factory ApplicationEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ApplicationEntry(
      id: serializer.fromJson<int>(json['id']),
      jobListingId: serializer.fromJson<String>(json['jobListingId']),
      jobTitle: serializer.fromJson<String>(json['jobTitle']),
      company: serializer.fromJson<String?>(json['company']),
      dateApplied: serializer.fromJson<DateTime>(json['dateApplied']),
      status: serializer.fromJson<String>(json['status']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'jobListingId': serializer.toJson<String>(jobListingId),
      'jobTitle': serializer.toJson<String>(jobTitle),
      'company': serializer.toJson<String?>(company),
      'dateApplied': serializer.toJson<DateTime>(dateApplied),
      'status': serializer.toJson<String>(status),
    };
  }

  ApplicationEntry copyWith({
    int? id,
    String? jobListingId,
    String? jobTitle,
    Value<String?> company = const Value.absent(),
    DateTime? dateApplied,
    String? status,
  }) => ApplicationEntry(
    id: id ?? this.id,
    jobListingId: jobListingId ?? this.jobListingId,
    jobTitle: jobTitle ?? this.jobTitle,
    company: company.present ? company.value : this.company,
    dateApplied: dateApplied ?? this.dateApplied,
    status: status ?? this.status,
  );
  ApplicationEntry copyWithCompanion(ApplicationsTableCompanion data) {
    return ApplicationEntry(
      id: data.id.present ? data.id.value : this.id,
      jobListingId: data.jobListingId.present
          ? data.jobListingId.value
          : this.jobListingId,
      jobTitle: data.jobTitle.present ? data.jobTitle.value : this.jobTitle,
      company: data.company.present ? data.company.value : this.company,
      dateApplied: data.dateApplied.present
          ? data.dateApplied.value
          : this.dateApplied,
      status: data.status.present ? data.status.value : this.status,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ApplicationEntry(')
          ..write('id: $id, ')
          ..write('jobListingId: $jobListingId, ')
          ..write('jobTitle: $jobTitle, ')
          ..write('company: $company, ')
          ..write('dateApplied: $dateApplied, ')
          ..write('status: $status')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, jobListingId, jobTitle, company, dateApplied, status);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ApplicationEntry &&
          other.id == this.id &&
          other.jobListingId == this.jobListingId &&
          other.jobTitle == this.jobTitle &&
          other.company == this.company &&
          other.dateApplied == this.dateApplied &&
          other.status == this.status);
}

class ApplicationsTableCompanion extends UpdateCompanion<ApplicationEntry> {
  final Value<int> id;
  final Value<String> jobListingId;
  final Value<String> jobTitle;
  final Value<String?> company;
  final Value<DateTime> dateApplied;
  final Value<String> status;
  const ApplicationsTableCompanion({
    this.id = const Value.absent(),
    this.jobListingId = const Value.absent(),
    this.jobTitle = const Value.absent(),
    this.company = const Value.absent(),
    this.dateApplied = const Value.absent(),
    this.status = const Value.absent(),
  });
  ApplicationsTableCompanion.insert({
    this.id = const Value.absent(),
    required String jobListingId,
    required String jobTitle,
    this.company = const Value.absent(),
    required DateTime dateApplied,
    required String status,
  }) : jobListingId = Value(jobListingId),
       jobTitle = Value(jobTitle),
       dateApplied = Value(dateApplied),
       status = Value(status);
  static Insertable<ApplicationEntry> custom({
    Expression<int>? id,
    Expression<String>? jobListingId,
    Expression<String>? jobTitle,
    Expression<String>? company,
    Expression<DateTime>? dateApplied,
    Expression<String>? status,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (jobListingId != null) 'job_listing_id': jobListingId,
      if (jobTitle != null) 'job_title': jobTitle,
      if (company != null) 'company': company,
      if (dateApplied != null) 'date_applied': dateApplied,
      if (status != null) 'status': status,
    });
  }

  ApplicationsTableCompanion copyWith({
    Value<int>? id,
    Value<String>? jobListingId,
    Value<String>? jobTitle,
    Value<String?>? company,
    Value<DateTime>? dateApplied,
    Value<String>? status,
  }) {
    return ApplicationsTableCompanion(
      id: id ?? this.id,
      jobListingId: jobListingId ?? this.jobListingId,
      jobTitle: jobTitle ?? this.jobTitle,
      company: company ?? this.company,
      dateApplied: dateApplied ?? this.dateApplied,
      status: status ?? this.status,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (jobListingId.present) {
      map['job_listing_id'] = Variable<String>(jobListingId.value);
    }
    if (jobTitle.present) {
      map['job_title'] = Variable<String>(jobTitle.value);
    }
    if (company.present) {
      map['company'] = Variable<String>(company.value);
    }
    if (dateApplied.present) {
      map['date_applied'] = Variable<DateTime>(dateApplied.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ApplicationsTableCompanion(')
          ..write('id: $id, ')
          ..write('jobListingId: $jobListingId, ')
          ..write('jobTitle: $jobTitle, ')
          ..write('company: $company, ')
          ..write('dateApplied: $dateApplied, ')
          ..write('status: $status')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $ApplicationsTableTable applicationsTable =
      $ApplicationsTableTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [applicationsTable];
}

typedef $$ApplicationsTableTableCreateCompanionBuilder =
    ApplicationsTableCompanion Function({
      Value<int> id,
      required String jobListingId,
      required String jobTitle,
      Value<String?> company,
      required DateTime dateApplied,
      required String status,
    });
typedef $$ApplicationsTableTableUpdateCompanionBuilder =
    ApplicationsTableCompanion Function({
      Value<int> id,
      Value<String> jobListingId,
      Value<String> jobTitle,
      Value<String?> company,
      Value<DateTime> dateApplied,
      Value<String> status,
    });

class $$ApplicationsTableTableFilterComposer
    extends Composer<_$AppDatabase, $ApplicationsTableTable> {
  $$ApplicationsTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get jobListingId => $composableBuilder(
    column: $table.jobListingId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get jobTitle => $composableBuilder(
    column: $table.jobTitle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get company => $composableBuilder(
    column: $table.company,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get dateApplied => $composableBuilder(
    column: $table.dateApplied,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ApplicationsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $ApplicationsTableTable> {
  $$ApplicationsTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get jobListingId => $composableBuilder(
    column: $table.jobListingId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get jobTitle => $composableBuilder(
    column: $table.jobTitle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get company => $composableBuilder(
    column: $table.company,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get dateApplied => $composableBuilder(
    column: $table.dateApplied,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ApplicationsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $ApplicationsTableTable> {
  $$ApplicationsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get jobListingId => $composableBuilder(
    column: $table.jobListingId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get jobTitle =>
      $composableBuilder(column: $table.jobTitle, builder: (column) => column);

  GeneratedColumn<String> get company =>
      $composableBuilder(column: $table.company, builder: (column) => column);

  GeneratedColumn<DateTime> get dateApplied => $composableBuilder(
    column: $table.dateApplied,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);
}

class $$ApplicationsTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ApplicationsTableTable,
          ApplicationEntry,
          $$ApplicationsTableTableFilterComposer,
          $$ApplicationsTableTableOrderingComposer,
          $$ApplicationsTableTableAnnotationComposer,
          $$ApplicationsTableTableCreateCompanionBuilder,
          $$ApplicationsTableTableUpdateCompanionBuilder,
          (
            ApplicationEntry,
            BaseReferences<
              _$AppDatabase,
              $ApplicationsTableTable,
              ApplicationEntry
            >,
          ),
          ApplicationEntry,
          PrefetchHooks Function()
        > {
  $$ApplicationsTableTableTableManager(
    _$AppDatabase db,
    $ApplicationsTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ApplicationsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ApplicationsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ApplicationsTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> jobListingId = const Value.absent(),
                Value<String> jobTitle = const Value.absent(),
                Value<String?> company = const Value.absent(),
                Value<DateTime> dateApplied = const Value.absent(),
                Value<String> status = const Value.absent(),
              }) => ApplicationsTableCompanion(
                id: id,
                jobListingId: jobListingId,
                jobTitle: jobTitle,
                company: company,
                dateApplied: dateApplied,
                status: status,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String jobListingId,
                required String jobTitle,
                Value<String?> company = const Value.absent(),
                required DateTime dateApplied,
                required String status,
              }) => ApplicationsTableCompanion.insert(
                id: id,
                jobListingId: jobListingId,
                jobTitle: jobTitle,
                company: company,
                dateApplied: dateApplied,
                status: status,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ApplicationsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ApplicationsTableTable,
      ApplicationEntry,
      $$ApplicationsTableTableFilterComposer,
      $$ApplicationsTableTableOrderingComposer,
      $$ApplicationsTableTableAnnotationComposer,
      $$ApplicationsTableTableCreateCompanionBuilder,
      $$ApplicationsTableTableUpdateCompanionBuilder,
      (
        ApplicationEntry,
        BaseReferences<
          _$AppDatabase,
          $ApplicationsTableTable,
          ApplicationEntry
        >,
      ),
      ApplicationEntry,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$ApplicationsTableTableTableManager get applicationsTable =>
      $$ApplicationsTableTableTableManager(_db, _db.applicationsTable);
}
