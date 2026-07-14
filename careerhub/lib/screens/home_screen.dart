import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../models/job.dart';
import '../providers/job_providers.dart';
import '../widgets/job_card.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  // Visual source of truth for which chips exist. The *selected* one now
  // lives in selectedFilterProvider, not here.
  static const List<String> _filters = ['All', 'Remote', 'Full-time'];

  // Shared by both the ListView.builder and GridView.builder below, so the
  // logic that turns an index into a JobCard exists in exactly one place
  // regardless of which layout is currently active.
  //
  // Wrapped in InkWell so every card is tappable, and navigation always
  // goes by job.id — never by `index`, which is just this card's position
  // in whatever list happens to be currently filtered/displayed.
  Widget _buildCard(BuildContext context, List<Job> jobs, int index) {
    final job = jobs[index];
    return InkWell(
      onTap: () => context.go('/jobs/${job.id}'),
      child: JobCard(job: job),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // ref.watch here — not ref.read — because build() must re-run every
    // time either the jobs finish loading or the filter changes. See
    // README, Assignment-1.3, Question 1.
    final filteredJobsAsync = ref.watch(filteredJobsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('CareerHub Jobs')),
      body: Column(
        children: [
          const _FilterChipRow(filters: _filters),
          Expanded(
            child: filteredJobsAsync.when(
              // Loading — an honest signal that work is in progress,
              // rather than an empty list that could be mistaken for
              // "there are no jobs." See README, Assignment-1.3,
              // Question 3.
              loading: () =>
                  const Center(child: CircularProgressIndicator()),

              // Error — tell the user plainly rather than leaving them
              // staring at a blank screen, and give them a way out.
              // Also logged via debugPrint so the real cause (network
              // failure, JSON parse error, etc.) shows up in the console
              // instead of only the generic UI message.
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
                        // ref.invalidate here, not ref.watch — this is a
                        // one-time action triggered by a tap, exactly like
                        // the filter chip's onSelected. Invalidating
                        // jobsProvider throws away its current (errored)
                        // value and re-runs it from scratch, which
                        // filteredJobsProvider then automatically reflects.
                        onPressed: () => ref.invalidate(jobsProvider),
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                );
              },

              // Data — the fourth condition (empty result set) is
              // checked here before rendering the list. See README,
              // Assignment-1.3, Question 3.
              data: (jobs) {
                if (jobs.isEmpty) {
                  return const Center(
                    child: Text('No jobs match this filter.'),
                  );
                }

                return LayoutBuilder(
                  builder: (context, constraints) {
                    if (constraints.maxWidth < 600) {
                      return ListView.builder(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        itemCount: jobs.length,
                        itemBuilder: (context, index) =>
                            _buildCard(context, jobs, index),
                      );
                    }

                    return GridView.builder(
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
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// The pinned, horizontally-scrolling row of filter chips above the job
/// list. Now a ConsumerWidget: it reads the selected filter to decide
/// which chip is highlighted, and writes to it when a chip is tapped.
class _FilterChipRow extends ConsumerWidget {
  final List<String> filters;

  const _FilterChipRow({required this.filters});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // ref.watch here because this widget's own build() needs to know the
    // current selection to decide which chip renders as selected.
    final selectedFilter = ref.watch(selectedFilterProvider);

    return SizedBox(
      height: 48,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        child: Row(
          children: [
            for (int i = 0; i < filters.length; i++) ...[
              if (i > 0) const SizedBox(width: 8),
              FilterChip(
                label: Text(filters[i]),
                selected: filters[i] == selectedFilter,
                onSelected: (_) {
                  // ref.read here, not ref.watch — this callback runs
                  // once per tap to trigger a state change; it doesn't
                  // need a subscription. See README, Assignment-1.3,
                  // Question 1.
                  ref.read(selectedFilterProvider.notifier).state =
                      filters[i];
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}