import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../models/job.dart';

/// The full job list, loaded once via a simulated network call.
///
/// FutureProvider is the right tool here: this is a one-shot async load,
/// not an ongoing stream, and it automatically exposes its state to the
/// UI as AsyncValue<List<Job>> (loading / data / error) — see README,
/// Assignment-1.3, Question 2.
///
/// The 1.5s delay is deliberate and visible: the assignment requires the
/// loading state to be observable for at least one second before the
/// list appears.
final jobsProvider = FutureProvider<List<Job>>((ref) async {
  await Future.delayed(const Duration(milliseconds: 1500));

  return [
    // 1. Fully populated, open job — every field set, salary present.
    Job(
      id: '1',
      title: 'Senior Flutter Developer',
      company: 'Nova Digital',
      location: 'Cape Town',
      salary: 45000,
      closingDate: DateTime(2026, 8, 15),
      description:
          "Build and maintain CareerHub's mobile app across iOS and Android.",
      employmentType: 'Full-time',
      isOpen: true,
    ),

    // 2. Open job with no salary — displaySalary must fall back to
    // "Market-related" and the card must show no blank/N/A in its place.
    Job(
      id: '2',
      title: 'Junior Data Analyst',
      company: 'Free State Insights',
      location: 'Bloemfontein',
      description:
          'Support the analytics team with reporting and dashboards.',
      employmentType: 'Contract',
      isOpen: true,
    ),

    // 3. Closed job, built via the named constructor — canApply must be
    // false and the status chip must read "Closed". Still Full-time, so
    // the "Full-time" filter has more than one match to test against.
    Job.closed(
      id: '3',
      title: 'Marketing Coordinator',
      company: 'Bloem Retail Group',
      location: 'Bloemfontein',
      salary: 22000,
      closingDate: DateTime(2026, 6, 1),
      description:
          'Coordinate seasonal marketing campaigns across store locations.',
      employmentType: 'Full-time',
    ),

    // 4. Remote job, built via the named constructor — location must read
    // "Remote", satisfying the "Remote" filter chip. Also Full-time, so
    // it satisfies both non-"All" filters at once.
    Job.remote(
      id: '4',
      title: 'Backend Engineer',
      company: 'Horizon Systems',
      description: "Design and maintain CareerHub's job-matching API.",
      employmentType: 'Full-time',
      isOpen: true,
    ),
  ];
});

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