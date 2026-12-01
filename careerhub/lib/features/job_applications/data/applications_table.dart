// lib/features/job_applications/data/applications_table.dart
import 'package:drift/drift.dart';

@DataClassName('ApplicationEntry')
class ApplicationsTable extends Table {
  IntColumn get id => integer().autoIncrement()();

  TextColumn get jobListingId => text().unique()();

  TextColumn get jobTitle => text()();

  TextColumn get company => text().nullable()();

  DateTimeColumn get dateApplied => dateTime()();

  // Raw API string, same reasoning as the Isar version: one source
  // of truth for status parsing (Application.statusFromApi), not
  // duplicated here.
  TextColumn get status => text()();
}