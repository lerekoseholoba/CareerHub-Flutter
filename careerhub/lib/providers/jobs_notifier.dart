import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../data/jobs_repository.dart';
import '../models/job.dart';

part 'jobs_notifier.g.dart';

@riverpod
class JobsNotifier extends _$JobsNotifier {
  @override
  Future<List<Job>> build() async {
    final repository = ref.read(jobsRepositoryProvider);
    return repository.getJobs();
  }

  /// Invalidates this provider and waits for the resulting rebuild to
  /// complete, so callers (e.g. a pull-to-refresh handler) can await
  /// the new data instead of firing-and-forgetting the reload.
  Future<void> refresh() async {
    ref.invalidateSelf();
    await future;
  }
}