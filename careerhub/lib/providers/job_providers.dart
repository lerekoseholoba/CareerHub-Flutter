import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/job.dart';
import 'filter_notifier.dart';
export 'jobs_notifier.dart';
import 'jobs_notifier.dart';

/// The filtered job list, derived from [jobsProvider] and
/// [filterNotifierProvider].
///
/// Plain Provider is the right tool here: this holds no state of its
/// own and is never written to directly — it's a pure function of its
/// two dependencies that recomputes automatically whenever either one
/// changes, which is exactly what a derived value should do. Storing
/// this in its own StateProvider and updating it manually would
/// introduce a derived-state synchronization bug — see README,
/// Assignment-1.3, Question 2.
///
/// AsyncValue.whenData lets the loading/error states from jobsProvider
/// pass through untouched, so the filter only ever runs against real
/// data.
final filteredJobsProvider = Provider<AsyncValue<List<Job>>>((ref) {
  final jobsAsync = ref.watch(jobsProvider);
  final filter = ref.watch(filterNotifierProvider);

  return jobsAsync.whenData((jobs) {
    return switch (filter) {
      'All' => jobs,
      'Remote' => jobs.where((job) => job.location == 'Remote').toList(),
      _ => jobs.where((job) => job.employmentType == filter).toList(),
    };
  });
});