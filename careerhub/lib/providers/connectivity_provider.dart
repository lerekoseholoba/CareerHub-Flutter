import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// A single, module-level [Connectivity] instance shared by every provider
/// in this file. There's no need for more than one — it's a thin wrapper
/// over platform connectivity APIs, not something that holds per-listener
/// state — so it's created once here rather than inside the provider body.
final Connectivity _connectivity = Connectivity();

/// Streams the device's connectivity status every time it changes.
///
/// The type parameter is `List<ConnectivityResult>`, not
/// `ConnectivityResult`, because connectivity_plus v5+ can report multiple
/// simultaneously active interfaces (e.g. WiFi and mobile data both up at
/// once). Typing this as a single `ConnectivityResult` compiles fine but
/// throws a cast exception at runtime the first time a real device reports
/// more than one active connection.
///
/// This provider is written by hand (no `@riverpod` codegen) because a raw
/// stream-to-provider mapping like this doesn't need any generated
/// boilerplate — `StreamProvider` already does the `AsyncValue` wrapping.
final connectivityStreamProvider = StreamProvider<List<ConnectivityResult>>((ref) {
  return _connectivity.onConnectivityChanged;
});

/// True only when the device has no active connection on any interface.
///
/// - Data arm: offline only if *every* reported interface is `.none`. If
///   even one interface is active (WiFi down but mobile data up, say),
///   the device is still online.
/// - Loading arm: while the very first connectivity reading hasn't arrived
///   yet, we assume online rather than flashing an "offline" state.
/// - Error arm: if the platform channel itself fails, we again assume
///   online rather than incorrectly blocking network-dependent UI.
final isOfflineProvider = Provider<bool>((ref) {
  final connectivity = ref.watch(connectivityStreamProvider);

  return connectivity.when(
    data: (results) => results.every((r) => r == ConnectivityResult.none),
    loading: () => false,
    error: (error, stackTrace) => false,
  );
});