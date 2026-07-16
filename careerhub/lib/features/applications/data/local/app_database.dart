import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

part 'app_database.g.dart';

/// Cached job applications.
///
/// This replaces the Isar collection required by the assignment.
/// Every column required to reconstruct a JobApplication is stored locally.
class CachedApplications extends Table {
  /// Auto-incrementing primary key.
  IntColumn get id => integer().autoIncrement()();

  TextColumn get applicantId => text()();

  TextColumn get jobListingId => text()();

  TextColumn get applicantName => text()();

  TextColumn get jobTitle => text()();

  /// Stored as a String exactly as required by the assignment.
  TextColumn get status => text()();

  DateTimeColumn get submittedAt => dateTime()();
}

@DriftDatabase(
  tables: [
    CachedApplications,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 1;
}

/// Opens the SQLite database used by Drift.
LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final directory = await getApplicationDocumentsDirectory();

    final file = File(
      p.join(directory.path, 'careerhub.sqlite'),
    );

    return NativeDatabase(file);
  });
}