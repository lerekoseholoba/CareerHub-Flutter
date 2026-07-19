// lib/features/job_applications/data/app_database.dart
import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'applications_table.dart';
import '../models/application.dart';

part 'app_database.g.dart';

@DriftDatabase(tables: [ApplicationsTable])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  @override
  int get schemaVersion => 1;
}

QueryExecutor openConnection() {
  return LazyDatabase(() async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File(p.join(dir.path, 'careerhub.sqlite'));
    return NativeDatabase(file);
  });
}

extension ApplicationEntryMapper on ApplicationEntry {
  Application toDomain() => Application(
        id: jobListingId,
        jobTitle: jobTitle,
        company: company,
        dateApplied: dateApplied,
        status: Application.statusFromApi(status),
      );
}