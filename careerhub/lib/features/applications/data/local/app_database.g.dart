// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $CachedApplicationsTable extends CachedApplications
    with TableInfo<$CachedApplicationsTable, CachedApplication> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CachedApplicationsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _applicantIdMeta = const VerificationMeta(
    'applicantId',
  );
  @override
  late final GeneratedColumn<String> applicantId = GeneratedColumn<String>(
    'applicant_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  );
  static const VerificationMeta _applicantNameMeta = const VerificationMeta(
    'applicantName',
  );
  @override
  late final GeneratedColumn<String> applicantName = GeneratedColumn<String>(
    'applicant_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _submittedAtMeta = const VerificationMeta(
    'submittedAt',
  );
  @override
  late final GeneratedColumn<DateTime> submittedAt = GeneratedColumn<DateTime>(
    'submitted_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    applicantId,
    jobListingId,
    applicantName,
    jobTitle,
    status,
    submittedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cached_applications';
  @override
  VerificationContext validateIntegrity(
    Insertable<CachedApplication> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('applicant_id')) {
      context.handle(
        _applicantIdMeta,
        applicantId.isAcceptableOrUnknown(
          data['applicant_id']!,
          _applicantIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_applicantIdMeta);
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
    if (data.containsKey('applicant_name')) {
      context.handle(
        _applicantNameMeta,
        applicantName.isAcceptableOrUnknown(
          data['applicant_name']!,
          _applicantNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_applicantNameMeta);
    }
    if (data.containsKey('job_title')) {
      context.handle(
        _jobTitleMeta,
        jobTitle.isAcceptableOrUnknown(data['job_title']!, _jobTitleMeta),
      );
    } else if (isInserting) {
      context.missing(_jobTitleMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('submitted_at')) {
      context.handle(
        _submittedAtMeta,
        submittedAt.isAcceptableOrUnknown(
          data['submitted_at']!,
          _submittedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_submittedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CachedApplication map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CachedApplication(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      applicantId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}applicant_id'],
      )!,
      jobListingId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}job_listing_id'],
      )!,
      applicantName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}applicant_name'],
      )!,
      jobTitle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}job_title'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      submittedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}submitted_at'],
      )!,
    );
  }

  @override
  $CachedApplicationsTable createAlias(String alias) {
    return $CachedApplicationsTable(attachedDatabase, alias);
  }
}

class CachedApplication extends DataClass
    implements Insertable<CachedApplication> {
  /// Auto-incrementing primary key.
  final int id;
  final String applicantId;
  final String jobListingId;
  final String applicantName;
  final String jobTitle;

  /// Stored as a String exactly as required by the assignment.
  final String status;
  final DateTime submittedAt;
  const CachedApplication({
    required this.id,
    required this.applicantId,
    required this.jobListingId,
    required this.applicantName,
    required this.jobTitle,
    required this.status,
    required this.submittedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['applicant_id'] = Variable<String>(applicantId);
    map['job_listing_id'] = Variable<String>(jobListingId);
    map['applicant_name'] = Variable<String>(applicantName);
    map['job_title'] = Variable<String>(jobTitle);
    map['status'] = Variable<String>(status);
    map['submitted_at'] = Variable<DateTime>(submittedAt);
    return map;
  }

  CachedApplicationsCompanion toCompanion(bool nullToAbsent) {
    return CachedApplicationsCompanion(
      id: Value(id),
      applicantId: Value(applicantId),
      jobListingId: Value(jobListingId),
      applicantName: Value(applicantName),
      jobTitle: Value(jobTitle),
      status: Value(status),
      submittedAt: Value(submittedAt),
    );
  }

  factory CachedApplication.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CachedApplication(
      id: serializer.fromJson<int>(json['id']),
      applicantId: serializer.fromJson<String>(json['applicantId']),
      jobListingId: serializer.fromJson<String>(json['jobListingId']),
      applicantName: serializer.fromJson<String>(json['applicantName']),
      jobTitle: serializer.fromJson<String>(json['jobTitle']),
      status: serializer.fromJson<String>(json['status']),
      submittedAt: serializer.fromJson<DateTime>(json['submittedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'applicantId': serializer.toJson<String>(applicantId),
      'jobListingId': serializer.toJson<String>(jobListingId),
      'applicantName': serializer.toJson<String>(applicantName),
      'jobTitle': serializer.toJson<String>(jobTitle),
      'status': serializer.toJson<String>(status),
      'submittedAt': serializer.toJson<DateTime>(submittedAt),
    };
  }

  CachedApplication copyWith({
    int? id,
    String? applicantId,
    String? jobListingId,
    String? applicantName,
    String? jobTitle,
    String? status,
    DateTime? submittedAt,
  }) => CachedApplication(
    id: id ?? this.id,
    applicantId: applicantId ?? this.applicantId,
    jobListingId: jobListingId ?? this.jobListingId,
    applicantName: applicantName ?? this.applicantName,
    jobTitle: jobTitle ?? this.jobTitle,
    status: status ?? this.status,
    submittedAt: submittedAt ?? this.submittedAt,
  );
  CachedApplication copyWithCompanion(CachedApplicationsCompanion data) {
    return CachedApplication(
      id: data.id.present ? data.id.value : this.id,
      applicantId: data.applicantId.present
          ? data.applicantId.value
          : this.applicantId,
      jobListingId: data.jobListingId.present
          ? data.jobListingId.value
          : this.jobListingId,
      applicantName: data.applicantName.present
          ? data.applicantName.value
          : this.applicantName,
      jobTitle: data.jobTitle.present ? data.jobTitle.value : this.jobTitle,
      status: data.status.present ? data.status.value : this.status,
      submittedAt: data.submittedAt.present
          ? data.submittedAt.value
          : this.submittedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CachedApplication(')
          ..write('id: $id, ')
          ..write('applicantId: $applicantId, ')
          ..write('jobListingId: $jobListingId, ')
          ..write('applicantName: $applicantName, ')
          ..write('jobTitle: $jobTitle, ')
          ..write('status: $status, ')
          ..write('submittedAt: $submittedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    applicantId,
    jobListingId,
    applicantName,
    jobTitle,
    status,
    submittedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CachedApplication &&
          other.id == this.id &&
          other.applicantId == this.applicantId &&
          other.jobListingId == this.jobListingId &&
          other.applicantName == this.applicantName &&
          other.jobTitle == this.jobTitle &&
          other.status == this.status &&
          other.submittedAt == this.submittedAt);
}

class CachedApplicationsCompanion extends UpdateCompanion<CachedApplication> {
  final Value<int> id;
  final Value<String> applicantId;
  final Value<String> jobListingId;
  final Value<String> applicantName;
  final Value<String> jobTitle;
  final Value<String> status;
  final Value<DateTime> submittedAt;
  const CachedApplicationsCompanion({
    this.id = const Value.absent(),
    this.applicantId = const Value.absent(),
    this.jobListingId = const Value.absent(),
    this.applicantName = const Value.absent(),
    this.jobTitle = const Value.absent(),
    this.status = const Value.absent(),
    this.submittedAt = const Value.absent(),
  });
  CachedApplicationsCompanion.insert({
    this.id = const Value.absent(),
    required String applicantId,
    required String jobListingId,
    required String applicantName,
    required String jobTitle,
    required String status,
    required DateTime submittedAt,
  }) : applicantId = Value(applicantId),
       jobListingId = Value(jobListingId),
       applicantName = Value(applicantName),
       jobTitle = Value(jobTitle),
       status = Value(status),
       submittedAt = Value(submittedAt);
  static Insertable<CachedApplication> custom({
    Expression<int>? id,
    Expression<String>? applicantId,
    Expression<String>? jobListingId,
    Expression<String>? applicantName,
    Expression<String>? jobTitle,
    Expression<String>? status,
    Expression<DateTime>? submittedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (applicantId != null) 'applicant_id': applicantId,
      if (jobListingId != null) 'job_listing_id': jobListingId,
      if (applicantName != null) 'applicant_name': applicantName,
      if (jobTitle != null) 'job_title': jobTitle,
      if (status != null) 'status': status,
      if (submittedAt != null) 'submitted_at': submittedAt,
    });
  }

  CachedApplicationsCompanion copyWith({
    Value<int>? id,
    Value<String>? applicantId,
    Value<String>? jobListingId,
    Value<String>? applicantName,
    Value<String>? jobTitle,
    Value<String>? status,
    Value<DateTime>? submittedAt,
  }) {
    return CachedApplicationsCompanion(
      id: id ?? this.id,
      applicantId: applicantId ?? this.applicantId,
      jobListingId: jobListingId ?? this.jobListingId,
      applicantName: applicantName ?? this.applicantName,
      jobTitle: jobTitle ?? this.jobTitle,
      status: status ?? this.status,
      submittedAt: submittedAt ?? this.submittedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (applicantId.present) {
      map['applicant_id'] = Variable<String>(applicantId.value);
    }
    if (jobListingId.present) {
      map['job_listing_id'] = Variable<String>(jobListingId.value);
    }
    if (applicantName.present) {
      map['applicant_name'] = Variable<String>(applicantName.value);
    }
    if (jobTitle.present) {
      map['job_title'] = Variable<String>(jobTitle.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (submittedAt.present) {
      map['submitted_at'] = Variable<DateTime>(submittedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CachedApplicationsCompanion(')
          ..write('id: $id, ')
          ..write('applicantId: $applicantId, ')
          ..write('jobListingId: $jobListingId, ')
          ..write('applicantName: $applicantName, ')
          ..write('jobTitle: $jobTitle, ')
          ..write('status: $status, ')
          ..write('submittedAt: $submittedAt')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $CachedApplicationsTable cachedApplications =
      $CachedApplicationsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [cachedApplications];
}

typedef $$CachedApplicationsTableCreateCompanionBuilder =
    CachedApplicationsCompanion Function({
      Value<int> id,
      required String applicantId,
      required String jobListingId,
      required String applicantName,
      required String jobTitle,
      required String status,
      required DateTime submittedAt,
    });
typedef $$CachedApplicationsTableUpdateCompanionBuilder =
    CachedApplicationsCompanion Function({
      Value<int> id,
      Value<String> applicantId,
      Value<String> jobListingId,
      Value<String> applicantName,
      Value<String> jobTitle,
      Value<String> status,
      Value<DateTime> submittedAt,
    });

class $$CachedApplicationsTableFilterComposer
    extends Composer<_$AppDatabase, $CachedApplicationsTable> {
  $$CachedApplicationsTableFilterComposer({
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

  ColumnFilters<String> get applicantId => $composableBuilder(
    column: $table.applicantId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get jobListingId => $composableBuilder(
    column: $table.jobListingId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get applicantName => $composableBuilder(
    column: $table.applicantName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get jobTitle => $composableBuilder(
    column: $table.jobTitle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get submittedAt => $composableBuilder(
    column: $table.submittedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CachedApplicationsTableOrderingComposer
    extends Composer<_$AppDatabase, $CachedApplicationsTable> {
  $$CachedApplicationsTableOrderingComposer({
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

  ColumnOrderings<String> get applicantId => $composableBuilder(
    column: $table.applicantId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get jobListingId => $composableBuilder(
    column: $table.jobListingId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get applicantName => $composableBuilder(
    column: $table.applicantName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get jobTitle => $composableBuilder(
    column: $table.jobTitle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get submittedAt => $composableBuilder(
    column: $table.submittedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CachedApplicationsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CachedApplicationsTable> {
  $$CachedApplicationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get applicantId => $composableBuilder(
    column: $table.applicantId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get jobListingId => $composableBuilder(
    column: $table.jobListingId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get applicantName => $composableBuilder(
    column: $table.applicantName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get jobTitle =>
      $composableBuilder(column: $table.jobTitle, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<DateTime> get submittedAt => $composableBuilder(
    column: $table.submittedAt,
    builder: (column) => column,
  );
}

class $$CachedApplicationsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CachedApplicationsTable,
          CachedApplication,
          $$CachedApplicationsTableFilterComposer,
          $$CachedApplicationsTableOrderingComposer,
          $$CachedApplicationsTableAnnotationComposer,
          $$CachedApplicationsTableCreateCompanionBuilder,
          $$CachedApplicationsTableUpdateCompanionBuilder,
          (
            CachedApplication,
            BaseReferences<
              _$AppDatabase,
              $CachedApplicationsTable,
              CachedApplication
            >,
          ),
          CachedApplication,
          PrefetchHooks Function()
        > {
  $$CachedApplicationsTableTableManager(
    _$AppDatabase db,
    $CachedApplicationsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CachedApplicationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CachedApplicationsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CachedApplicationsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> applicantId = const Value.absent(),
                Value<String> jobListingId = const Value.absent(),
                Value<String> applicantName = const Value.absent(),
                Value<String> jobTitle = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<DateTime> submittedAt = const Value.absent(),
              }) => CachedApplicationsCompanion(
                id: id,
                applicantId: applicantId,
                jobListingId: jobListingId,
                applicantName: applicantName,
                jobTitle: jobTitle,
                status: status,
                submittedAt: submittedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String applicantId,
                required String jobListingId,
                required String applicantName,
                required String jobTitle,
                required String status,
                required DateTime submittedAt,
              }) => CachedApplicationsCompanion.insert(
                id: id,
                applicantId: applicantId,
                jobListingId: jobListingId,
                applicantName: applicantName,
                jobTitle: jobTitle,
                status: status,
                submittedAt: submittedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CachedApplicationsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CachedApplicationsTable,
      CachedApplication,
      $$CachedApplicationsTableFilterComposer,
      $$CachedApplicationsTableOrderingComposer,
      $$CachedApplicationsTableAnnotationComposer,
      $$CachedApplicationsTableCreateCompanionBuilder,
      $$CachedApplicationsTableUpdateCompanionBuilder,
      (
        CachedApplication,
        BaseReferences<
          _$AppDatabase,
          $CachedApplicationsTable,
          CachedApplication
        >,
      ),
      CachedApplication,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$CachedApplicationsTableTableManager get cachedApplications =>
      $$CachedApplicationsTableTableManager(_db, _db.cachedApplications);
}
