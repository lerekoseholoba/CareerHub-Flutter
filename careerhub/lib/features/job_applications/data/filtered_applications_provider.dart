// lib/features/job_applications/data/filtered_applications_provider.dart
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../models/application.dart';
import 'applications_notifier.dart';
import 'application_filter_notifier.dart';

part 'filtered_applications_provider.g.dart';

@riverpod
AsyncValue<List<Application>> filteredApplications(Ref ref) {
  final asyncApplications = ref.watch(applicationsProvider);
  final filter = ref.watch(applicationFilterProvider);

  return asyncApplications.whenData((applications) {
    if (filter == null) return applications;
    return applications.where((a) => a.status == filter).toList();
  });
}