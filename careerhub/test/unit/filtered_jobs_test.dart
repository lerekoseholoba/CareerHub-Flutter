import 'package:careerhub/models/job.dart';
import 'package:careerhub/providers/filter_notifier.dart';
import 'package:careerhub/providers/job_providers.dart';
import 'package:careerhub/providers/jobs_notifier.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

// Fixed, synchronous fixture data. Two distinct employmentType values
// ('FullTime' vs 'Contract') plus one Remote listing let these tests
// exercise every real filter chip from Assignment 3.1: 'All', 'Remote',
// 'FullTime', 'Contract'.
final _fakeJobs = <Job>[
  Job(
    id: '1',
    title: 'Backend Developer',
    company: 'TechNova',
    location: 'Cape Town',
    salary: 45000,
    closingDate: null,
    description: 'Backend role',
    employmentType: 'FullTime',
    isOpen: true,
  ),
  Job(
    id: '2',
    title: 'Frontend Developer',
    company: 'TechNova',
    location: 'Johannesburg',
    salary: 40000,
    closingDate: null,
    description: 'Frontend role',
    employmentType: 'FullTime',
    isOpen: true,
  ),
  Job(
    id: '3',
    title: 'Data Analyst',
    company: 'FinCore',
    location: 'Pretoria',
    salary: 32000,
    closingDate: null,
    description: 'Finance data role',
    employmentType: 'Contract',
    isOpen: true,
  ),
  Job(
    id: '4',
    title: 'DevOps Engineer',
    company: 'CloudCo',
    location: 'Remote',
    salary: 50000,
    closingDate: null,
    description: 'Infra role',
    employmentType: 'Contract',
    isOpen: true,
  ),
];

/// Overrides JobsNotifier.build() to return [_fakeJobs] directly, with
/// no repository, Dio, or Isar involved at all. Since filteredJobsProvider
/// is a pure function of jobsProvider + filterProvider, this is enough
/// to test its filtering logic in total isolation.
class _FakeJobsNotifier extends JobsNotifier {
  @override
  Future<List<Job>> build() async => _fakeJobs;
}

/// Overrides FilterNotifier so tests can change the selected filter
/// without touching SharedPreferences. The real FilterNotifier reads/
/// writes prefs in build()/select(); this fake keeps only the in-memory
/// state behavior that filteredJobsProvider actually depends on.
class _FakeFilterNotifier extends FilterNotifier {
  @override
  String build() => 'All';

  @override
  void select(String value) {
    state = value;
  }
}

void main() {
  ProviderContainer buildContainer() {
    final container = ProviderContainer(
      overrides: [
        jobsProvider.overrideWith(() => _FakeJobsNotifier()),
        filterProvider.overrideWith(() => _FakeFilterNotifier()),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  group('filteredJobsProvider', () {
    test("'All' filter returns the full job list", () async {
      final container = buildContainer();
      await container.read(jobsProvider.future);

      final result = container.read(filteredJobsProvider);

      expect(result.value, hasLength(_fakeJobs.length));
    });

    test("'FullTime' filter returns only matching jobs", () async {
      final container = buildContainer();
      await container.read(jobsProvider.future);

      // Establish the baseline full list under 'All' first, as the
      // assignment specifies, before changing the filter.
      container.read(filteredJobsProvider);

      container.read(filterProvider.notifier).select('FullTime');

      final filtered = container.read(filteredJobsProvider).value!;

      expect(filtered, hasLength(2));
      expect(
        filtered.every((job) => job.employmentType == 'FullTime'),
        isTrue,
      );
      expect(
        filtered.any((job) => job.employmentType == 'Contract'),
        isFalse,
      );
    });

    test('changing the filter changes the result', () async {
      final container = buildContainer();
      await container.read(jobsProvider.future);

      container.read(filterProvider.notifier).select('FullTime');
      final fullTimeResult = container.read(filteredJobsProvider).value!;

      container.read(filterProvider.notifier).select('Contract');
      final contractResult = container.read(filteredJobsProvider).value!;

      expect(fullTimeResult, isNot(equals(contractResult)));
      expect(
        fullTimeResult.every((job) => job.employmentType == 'FullTime'),
        isTrue,
      );
      expect(
        contractResult.every((job) => job.employmentType == 'Contract'),
        isTrue,
      );
    });
  });
}