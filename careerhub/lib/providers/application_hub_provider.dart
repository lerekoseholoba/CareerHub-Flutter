import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/job_applications/data/applications_notifier.dart';
import '../services/application_hub_service.dart';

/// Deliberately a plain [Provider], not a generated `@riverpod` one: this
/// must connect exactly once for as long as something is watching it (the
/// /applications screen) and disconnect via [Ref.onDispose] when nothing
/// is, rather than being torn down and rebuilt on every autoDispose cycle
/// a generated provider would default to.
final applicationHubProvider = Provider<ApplicationHubService>((ref) {
  final service = ApplicationHubService();

  // Fire-and-forget: the provider itself returns the service immediately;
  // the hub connection attempt (and its own internal try/catch) happens
  // in the background.
  service.connect(() => ref.invalidate(applicationsProvider));

  ref.onDispose(service.disconnect);

  return service;
});
