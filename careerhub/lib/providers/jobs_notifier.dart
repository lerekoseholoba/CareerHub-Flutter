import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../data/api_result.dart';
import '../data/jobs_repository.dart';
import '../models/job.dart';

part 'jobs_notifier.g.dart';

@riverpod
class JobsNotifier extends _$JobsNotifier {
  @override
  Future<List<Job>> build() async {
    final repository = ref.read(jobsRepositoryProvider);

    // Step 1 — check the on-device cache first, no network call involved.
    final cachedJobs = await repository.getCachedJobs();

    // Step 2 — if we have something cached, surface it immediately so the
    // screen shows real data right away instead of a spinner, even before
    // the network call below has a chance to respond.
    if (cachedJobs.isNotEmpty) {
      state = AsyncData(cachedJobs);
    }

    // Step 3 — now attempt the real network fetch.
    final result = await repository.getJobs();

    // Step 4 — decide what build() ultimately resolves to.
    return switch (result) {
      // Network succeeded: the fresh server data wins and becomes the
      // new state, replacing whatever cached data we showed in step 2.
      Success(data: final data) => data,

      // Network failed: if we already had cached data on screen, quietly
      // keep showing it rather than replacing a working UI with an error.
      // Only throw — which flips state to AsyncError — if there was
      // nothing cached to fall back on, since then an error is the only
      // honest thing to show.
      Failure(message: final message) =>
        cachedJobs.isNotEmpty ? cachedJobs : throw Exception(message),
    };
  }

  /// Invalidates this provider and waits for the resulting rebuild to
  /// complete, so callers (e.g. a pull-to-refresh handler) can await
  /// the new data instead of firing-and-forgetting the reload.
  Future<void> refresh() async {
    ref.invalidateSelf();
    await future;
  }
}