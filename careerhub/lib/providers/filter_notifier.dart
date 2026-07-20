import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../core/prefs_provider.dart'; // exposes `prefsProvider` // exposes `prefsProvider`

part 'filter_notifier.g.dart';

/// Holds which job filter chip is currently selected ("All", "FullTime",
/// "PartTime", etc.), backed by SharedPreferences so the choice survives
/// an app restart.
@riverpod
class FilterNotifier extends _$FilterNotifier {
  @override
  String build() {
    // `prefsProvider` is overridden at startup with an already-loaded
    // SharedPreferences instance (same pattern as `isarProvider`), so
    // this read is synchronous — no async/await needed here.
    final prefs = ref.watch(prefsProvider);
    return prefs.getString('selected_filter') ?? 'All';
  }

  /// Persists [value] as the new selected filter and updates state so
  /// every watcher (the filter chips, the derived jobs list) rebuilds.
  void select(String value) {
    // `ref.read`, not `ref.watch` — this is a one-off action inside a
    // mutation method, not something this method needs to react to if
    // it changes again later.
    final prefs = ref.read(prefsProvider);

    // Intentionally not awaited: the in-memory `state` update below is
    // what the UI reacts to immediately; the write to disk can finish
    // in the background without blocking the filter from feeling instant.
    prefs.setString('selected_filter', value);

    state = value;
  }
}