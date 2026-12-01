// lib/features/job_applications/screens/applications_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/filtered_applications_provider.dart';
import '../data/application_filter_notifier.dart';
import '../models/application_status.dart';
import '../widgets/application_card.dart';
import '../widgets/offline_banner.dart';
import '../../../providers/application_hub_provider.dart';

class ApplicationsScreen extends ConsumerWidget {
  const ApplicationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Keeps the SignalR hub connection alive for as long as this screen
    // is watched, and invalidates filteredApplicationsProvider's upstream
    // data the instant a server-side status change arrives — must be
    // watched, not read, so the connection is torn down via ref.onDispose
    // when the user navigates away from this screen entirely.
    ref.watch(applicationHubProvider);

    // Watches the derived provider, not applicationsProvider directly —
    // per the last line of Part 4.3.
    final asyncApplications = ref.watch(filteredApplicationsProvider);
    final selectedFilter = ref.watch(applicationFilterProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Applications')),
      body: Column(
        children: [
          const OfflineBanner(),
          _FilterChipsRow(selected: selectedFilter),
          Expanded(
            child: switch (asyncApplications) {
              AsyncData(:final value) => value.isEmpty
                  ? const Center(child: Text('No applications found'))
                  : _ApplicationsList(applications: value),
              AsyncError() when asyncApplications.hasValue =>
                // hasValue true means AsyncValue is carrying stale data
                // alongside the error — shouldn't normally reach here
                // given 4.1's cache-fallback design, but handled for
                // completeness.
                _ApplicationsList(applications: asyncApplications.value!),
              AsyncError(:final error) => _ErrorState(
                  message: error.toString(),
                  onRetry: () => ref.invalidate(filteredApplicationsProvider),
                ),
              _ => const Center(child: CircularProgressIndicator()),
            },
          ),
        ],
      ),
    );
  }
}

class _FilterChipsRow extends ConsumerWidget {
  final ApplicationStatus? selected;

  const _FilterChipsRow({required this.selected});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(applicationFilterProvider.notifier);

    return SizedBox(
      height: 48,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        children: [
          _FilterChip(
            label: 'All',
            selected: selected == null,
            onTap: () => notifier.setFilter(null),
          ),
          for (final status in ApplicationStatus.values)
            _FilterChip(
              label: status.displayLabel,
              selected: selected == status,
              onTap: () => notifier.setFilter(status),
            ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onTap(),
      ),
    );
  }
}

class _ApplicationsList extends StatelessWidget {
  final List<dynamic> applications; // typed as List<Application> in practice

  const _ApplicationsList({required this.applications});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;

    if (width >= 600) {
      return GridView.builder(
        padding: const EdgeInsets.all(8),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 2.4,
        ),
        itemCount: applications.length,
        itemBuilder: (context, index) {
          final app = applications[index];
          return ApplicationCard(
            jobTitle: app.jobTitle,
            company: app.company,
            dateApplied: app.dateApplied,
            status: app.status,
          );
        },
      );
    }

    return ListView.builder(
      itemCount: applications.length,
      itemBuilder: (context, index) {
        final app = applications[index];
        return ApplicationCard(
          jobTitle: app.jobTitle,
          company: app.company,
          dateApplied: app.dateApplied,
          status: app.status,
        );
      },
    );
  }
}

class _ErrorState extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorState({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline,
                size: 40, color: Theme.of(context).colorScheme.error),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton(onPressed: onRetry, child: const Text('Retry')),
          ],
        ),
      ),
    );
  }
}