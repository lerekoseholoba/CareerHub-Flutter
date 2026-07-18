// lib/features/job_applications/data/applications_providers.dart
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../main.dart' show appDatabaseProvider;
import '../../../data/jobs_repository.dart' show dioProvider;
import 'applications_repository.dart';

part 'applications_provider.g.dart';

@riverpod
ApplicationsRepository applicationsRepository(Ref ref) {
  return ApplicationsRepository(
    ref.watch(dioProvider),
    ref.watch(appDatabaseProvider),
  );
}