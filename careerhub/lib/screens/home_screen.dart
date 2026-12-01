import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../models/job.dart';
import '../providers/connectivity_provider.dart';
import '../providers/auth_notifier.dart';
import '../providers/filter_notifier.dart';
import '../providers/job_providers.dart';
import '../widgets/job_card.dart';
import '../widgets/jobs_shimmer.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('CareerHub Jobs'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            // IconButton has no bare semanticsLabel argument of its own —
            // tooltip is what actually feeds an icon-only button's
            // accessible name into the semantics tree (and doubles as a
            // visible long-press/hover hint), so an icon button performing
            // an action with no visible text must always set one.
            tooltip: 'Log out',
            onPressed: () {
              // Clear out user-specific job data before logging out so a
              // subsequent login doesn't briefly flash the previous
              // user's cached list.
              ref.invalidate(jobsProvider);
              ref.invalidate(filteredJobsProvider);
              ref.read(authProvider.notifier).logout();
            },
          ),
        ],
      ),
      body: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _FilterChips(),
          Expanded(child: _JobList()),
        ],
      ),
    );
  }
}

/// Shown above the job list whenever [isOfflineProvider] reports no active
/// connection. Purely presentational — it has no logic of its own beyond
/// rendering; [_JobList] decides *whether* to show it, this widget just
/// decides *how*.
class _OfflineBanner extends StatelessWidget {
  const _OfflineBanner();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      width: double.infinity,
      color: colorScheme.errorContainer,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          Icon(Icons.cloud_off, color: colorScheme.onErrorContainer),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              "You're offline — showing saved jobs.",
              style: TextStyle(color: colorScheme.onErrorContainer),
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterChips extends ConsumerWidget {
  const _FilterChips();

  // Each entry is (display label, actual filter value used for matching).
  // The label is what the user sees on the chip; the value is what gets
  // compared against `job.employmentType` (or 'Remote'/'All') inside
  // filteredJobsProvider — and what gets persisted via
  // FilterNotifier.select(). Keeping these separate lets the UI show a
  // friendly "Full-time" while the match logic still uses the API's
  // actual 'FullTime' string, avoiding the silent-empty-list bug from
  // a label/value mismatch.
  static const List<(String label, String value)> _filters = [
    ('All', 'All'),
    ('Remote', 'Remote'),
    ('Full-time', 'FullTime'),
    ('Contract', 'Contract'),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedFilter = ref.watch(filterProvider);

    return SizedBox(
      height: 48,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        child: Row(
          children: [
            for (int i = 0; i < _filters.length; i++) ...[
              if (i > 0) const SizedBox(width: 8),
              FilterChip(
                label: Text(_filters[i].$1),
                selected: _filters[i].$2 == selectedFilter,
                onSelected: (_) {
                  ref.read(filterProvider.notifier).select(_filters[i].$2);
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _JobList extends ConsumerWidget {
  const _JobList();

  Widget _buildCard(BuildContext context, List<Job> jobs, int index) {
    final job = jobs[index];
    return InkWell(
      onTap: () => context.go('/jobs/${job.id}'),
      child: JobCard(job: job),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filteredJobsAsync = ref.watch(filteredJobsProvider);

    // ref.watch here — this widget must rebuild the instant connectivity
    // flips either direction, so the banner appears/disappears on its
    // own with no user interaction.
    final isOffline = ref.watch(isOfflineProvider);

    return Column(
      children: [
        if (isOffline) const _OfflineBanner(),
        Expanded(
          child: filteredJobsAsync.when(
            loading: () => const JobsShimmer(),
            error: (error, stackTrace) {
              debugPrint('Jobs failed to load: $error');
              debugPrintStack(stackTrace: stackTrace);
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.error_outline,
                      size: 48,
                      color: Theme.of(context).colorScheme.error,
                    ),
                    const SizedBox(height: 12),
                    const Text('Could not load jobs.'),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: () => ref.invalidate(jobsProvider),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              );
            },
            data: (jobs) {
              if (jobs.isEmpty) {
                return const Center(
                  child: Text('No jobs match this filter.'),
                );
              }

              return LayoutBuilder(
                builder: (context, constraints) {
                  if (constraints.maxWidth < 600) {
                    return RepaintBoundary(
                      child: ListView.builder(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        itemCount: jobs.length,
                        itemBuilder: (context, index) =>
                            _buildCard(context, jobs, index),
                      ),
                    );
                  }

                  return RepaintBoundary(
                    child: GridView.builder(
                      padding: const EdgeInsets.all(8),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        childAspectRatio: 1.5,
                        crossAxisSpacing: 8,
                        mainAxisSpacing: 8,
                      ),
                      itemCount: jobs.length,
                      itemBuilder: (context, index) =>
                          _buildCard(context, jobs, index),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}