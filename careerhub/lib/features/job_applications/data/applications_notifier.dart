// lib/features/job_applications/data/applications_notifier.dart
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../models/application.dart';
import '../../../data/api_result.dart';
import 'applications_provider.dart'; // applicationsRepositoryProvider

part 'applications_notifier.g.dart';

@riverpod
class ApplicationsNotifier extends _$ApplicationsNotifier {
  @override
  Future<List<Application>> build() async {
    final repo = ref.watch(applicationsRepositoryProvider);

    // Cache-then-network: read local data first so the UI has
    // something to show immediately, before the network call resolves.
    final cached = await repo.getCachedApplications();
    if (cached.isNotEmpty) {
      state = AsyncData(cached);
    }

    final result = await repo.fetchAndCacheApplications();

    return switch (result) {
      Success(data: final data) => data,
      // Cache exists: degrade gracefully, don't throw — the user
      // keeps seeing their last-known applications instead of an
      // error screen.
      Failure() when cached.isNotEmpty => cached,
      // No cache and the network failed: nothing to show, so this
      // is a genuine error state.
      Failure(message: final message) => throw Exception(message),
    };
  }
}