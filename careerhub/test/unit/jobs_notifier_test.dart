import 'package:careerhub/data/api_result.dart';
import 'package:careerhub/data/jobs_repository.dart';
import 'package:careerhub/models/job.dart';
import 'package:careerhub/providers/jobs_notifier.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockJobsRepository extends Mock implements JobsRepository {}

// Top-level test fixtures. Declared once here (rather than inside each
// test) so every test asserts against the exact same data — if the Job
// model changes, there's a single place to update instead of several
// duplicated, silently-diverging copies.
final _testJobs = <Job>[
  Job(
    id: '00000000-0000-0000-0000-000000000001',
    title: 'Backend Developer',
    company: 'TechNova',
    location: 'Cape Town',
    salary: 45000,
    closingDate: null,
    description: 'ASP.NET Core backend development role',
    employmentType: 'FullTime',
    isOpen: true,
  ),
  Job(
    id: '00000000-0000-0000-0000-000000000003',
    title: 'Data Analyst',
    company: 'FinCore',
    location: 'Pretoria',
    salary: 32500,
    closingDate: null,
    description: 'Finance data analysis role',
    employmentType: 'Contract',
    isOpen: true,
  ),
];

void main() {
  late MockJobsRepository mockRepository;

  setUp(() {
    mockRepository = MockJobsRepository();

    // build() always checks the cache first, before the network call.
    // Stubbed here (rather than per-test) so every test starts from the
    // same "nothing cached" baseline unless a test overrides it, keeping
    // the loading/error/data assertions below focused on getJobs() alone.
    when(() => mockRepository.getCachedJobs()).thenAnswer((_) async => []);
  });

  // Builds a ProviderContainer with jobsRepositoryProvider overridden to
  // return the mock, and registers its disposal. Shared here so each test
  // doesn't repeat the same override/dispose boilerplate.
  ProviderContainer buildContainer(JobsRepository repository) {
    final container = ProviderContainer(
      overrides: [
        jobsRepositoryProvider.overrideWithValue(repository),
      ],
      // Riverpod 3 automatically retries a provider's build() with
      // exponential backoff when it throws (up to 10 attempts, 200ms to
      // 6.4s apart). That's exactly what was breaking these tests: the
      // Failure/error test was silently retried past the 30s test
      // timeout, and the recovery test's *retry* — not our own
      // refresh() call — was what picked up the second stubbed value.
      // Disabling retry here makes build() fail exactly once, so these
      // tests observe the real, immediate loading -> error transition.
      retry: (retryCount, error) => null,
    );
    addTearDown(container.dispose);
    return container;
  }

  group('JobsNotifier', () {
    test(
      'transitions from loading to data when getJobsRepository returns Success',
      () async {
        when(() => mockRepository.getJobs())
            .thenAnswer((_) async => Success(_testJobs));

        final container = buildContainer(mockRepository);

        // container.listen (not container.read) on .future is what
        // Riverpod's own testing docs recommend for autoDispose
        // providers: it keeps a real, lasting subscription alive for
        // the whole async operation. A one-off container.read only
        // grabs a value and immediately lets go, leaving a gap where
        // the provider can be disposed mid-flight.
        final subscription = container.listen(jobsProvider.future, (_, __) {});

        expect(
          container.read(jobsProvider),
          const AsyncLoading<List<Job>>(),
        );

        await subscription.read();

        expect(container.read(jobsProvider).value, equals(_testJobs));
        verify(() => mockRepository.getJobs()).called(1);
      },
    );

    test(
      'transitions from loading to error when getJobsRepository returns Failure',
      () async {
        when(() => mockRepository.getJobs())
            .thenAnswer((_) async => const Failure('Could not load jobs'));

        final container = buildContainer(mockRepository);

        final subscription = container.listen(jobsProvider.future, (_, __) {});

        expect(
          container.read(jobsProvider),
          const AsyncLoading<List<Job>>(),
        );

        await expectLater(subscription.read(), throwsA(isA<Exception>()));

        expect(container.read(jobsProvider), isA<AsyncError<List<Job>>>());
        verify(() => mockRepository.getJobs()).called(1);
      },
    );

    test('recovers to data after refresh() following an error', () async {
      var callCount = 0;
      when(() => mockRepository.getJobs()).thenAnswer((_) async {
        callCount++;
        if (callCount == 1) {
          return const Failure('Could not load jobs');
        }
        return Success(_testJobs);
      });

      final container = buildContainer(mockRepository);

      final subscription = container.listen(jobsProvider.future, (_, __) {});

      await expectLater(subscription.read(), throwsA(isA<Exception>()));
      expect(container.read(jobsProvider), isA<AsyncError<List<Job>>>());

      await container.read(jobsProvider.notifier).refresh();

      expect(container.read(jobsProvider).value, equals(_testJobs));
      verify(() => mockRepository.getJobs()).called(2);
    });
  });
}