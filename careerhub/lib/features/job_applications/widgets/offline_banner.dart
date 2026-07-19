// lib/features/job_applications/widgets/offline_banner.dart
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'offline_banner.g.dart';

// Emits true whenever the device has no active network connection.
// Riverpod's stream provider keeps this reactive without any manual
// StreamSubscription management in the widget itself.
@riverpod
Stream<bool> isOffline(Ref ref) {
  return Connectivity()
      .onConnectivityChanged
      .map((results) => results.every((r) => r == ConnectivityResult.none));
}

/// Appears automatically when the device reports no connectivity and
/// disappears when it's restored — no user interaction required, per
/// Part 6.6. Renders nothing (SizedBox.shrink) while online or loading,
/// rather than reserving layout space.
class OfflineBanner extends ConsumerWidget {
  const OfflineBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncOffline = ref.watch(isOfflineProvider);
    final offline = switch (asyncOffline) {
      AsyncData(:final value) => value,
      _ => false,
    };

    if (!offline) return const SizedBox.shrink();

    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      width: double.infinity,
      color: colorScheme.errorContainer,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          Icon(Icons.wifi_off, size: 18, color: colorScheme.onErrorContainer),
          const SizedBox(width: 8),
          Text(
            "You're offline — showing saved applications",
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: colorScheme.onErrorContainer,
                ),
          ),
        ],
      ),
    );
  }
}