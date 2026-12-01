// lib/features/job_applications/data/applications_notifier.dart
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../models/application.dart';
import '../../../data/api_result.dart';
import '../../../data/auth_repository.dart';
import '../../../providers/auth_provider.dart';
import 'applications_provider.dart'; // applicationsRepositoryProvider

part 'applications_notifier.g.dart';

@riverpod
class ApplicationsNotifier extends _$ApplicationsNotifier {
  @override
  Future<List<Application>> build() async {
    // Captured before the first await, per the 401-handling pattern:
    // ref.read must run synchronously against the current container,
    // not after this method has already suspended once.
    final repo = ref.read(applicationsRepositoryProvider);
    final authRepository = ref.read(authRepositoryProvider);

    // Cache-then-network: read local data first so the UI has
    // something to show immediately, before the network call resolves.
    final cached = await repo.getCachedApplications();
    if (cached.isNotEmpty) {
      state = AsyncData(cached);
    }

    final result = await repo.fetchAndCacheApplications();

    // A 401 here means the session itself is no longer valid — checked
    // ahead of the cache fallback below, since silently keeping the user
    // on stale cached applications would hide that they've been logged
    // out until they next tried to do something that needed a fresh token.
    if (result case Failure(statusCode: 401)) {
      await authRepository.logout();
      ref.read(onUnauthenticatedProvider)();
      throw Exception('Your session has expired. Please log in again.');
    }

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