// lib/features/job_applications/data/application_filter_notifier.dart
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../models/application_status.dart';
import '../../../main.dart' show sharedPreferencesProvider;

part 'application_filter_notifier.g.dart';

const _filterPrefsKey = 'application_status_filter';

@riverpod
class ApplicationFilterNotifier extends _$ApplicationFilterNotifier {
  // null represents the "All" sentinel — deliberately kept out of
  // ApplicationStatus itself, since that enum models the application
  // lifecycle (Part 1.2), not a UI filter option.
  @override
  ApplicationStatus? build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final stored = prefs.getString(_filterPrefsKey);
    if (stored == null) return null;

    for (final status in ApplicationStatus.values) {
      if (status.name == stored) return status;
    }
    return null;
  }

  void setFilter(ApplicationStatus? status) {
    final prefs = ref.read(sharedPreferencesProvider);

    // Fire-and-forget: state updates immediately below regardless of
    // when the write completes, so the UI never waits on persistence.
    if (status == null) {
      prefs.remove(_filterPrefsKey);
    } else {
      prefs.setString(_filterPrefsKey, status.name);
    }

    state = status;
  }
}