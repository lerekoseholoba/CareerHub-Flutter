import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../models/job.dart';
export 'jobs_notifier.dart';
import 'jobs_notifier.dart';

/// The label of the currently selected filter chip.
///
/// StateProvider is the right tool here: this is a single, simple,
/// synchronously-mutable piece of UI state with no derivation and no
/// async work involved — see README, Assignment-1.3, Question 2.
final selectedFilterProvider = StateProvider<String>((ref) => 'All');

/// The filtered job list, derived from [jobsProvider] and
/// [selectedFilterProvider].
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
  final filter = ref.watch(selectedFilterProvider);

  return jobsAsync.whenData((jobs) {
    switch (filter) {
      case 'All':
        return jobs;
      case 'Remote':
        // Filters against the real `location` field on Job — a job is
        // "Remote" when Job.remote() set location to exactly "Remote".
        return jobs.where((job) => job.location == 'Remote').toList();
      default:
        // Filters against the real `employmentType` field on Job.
        return jobs.where((job) => job.employmentType == filter).toList();
    }
  });
});