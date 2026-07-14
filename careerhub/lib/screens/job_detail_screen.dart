import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/job_providers.dart';

/// Full detail screen for a single job, reached via /jobs/:jobId.
///
/// Receives the id already parsed out of the URL by the router (see
/// app_router.dart) and looks the job up itself — it never trusts a
/// position in any list.
class JobDetailScreen extends ConsumerWidget {
  final String jobId;

  const JobDetailScreen({super.key, required this.jobId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watching jobsProvider (the raw, unfiltered list) rather than
    // filteredJobsProvider: a job the user is currently viewing must stay
    // visible on this screen even if the Jobs tab's filter chip selection
    // would exclude it from the list — the detail screen's job identity
    // should never depend on which filter happens to be active elsewhere.
    final jobsAsync = ref.watch(jobsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Job Details')),
      body: jobsAsync.when(
        // Loading state — same honest "work in progress" signal as the
        // jobs list, rather than a blank screen.
        loading: () => const Center(child: CircularProgressIndicator()),

        // Error state — tell the user plainly and give them a way out,
        // consistent with how HomeScreen handles jobsProvider errors.
        error: (error, stackTrace) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.error_outline,
                size: 48,
                color: Theme.of(context).colorScheme.error,
              ),
              const SizedBox(height: 12),
              const Text('Could not load this job.'),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () => ref.invalidate(jobsProvider),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),

        // Data state — the id might still not match anything (bad URL,
        // stale link, job removed from the data set), so that has to be
        // checked explicitly rather than assuming firstWhere succeeds.
        data: (jobs) {
          final job = jobs.where((j) => j.id == jobId).firstOrNull;

          if (job == null) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.search_off,
                    size: 48,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(height: 12),
                  Text('No job found with id $jobId.'),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: () => Navigator.of(context).maybePop(),
                    child: const Text('Go back'),
                  ),
                ],
              ),
            );
          }

          final textTheme = Theme.of(context).textTheme;
          final colorScheme = Theme.of(context).colorScheme;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(job.title, style: textTheme.headlineSmall),
                const SizedBox(height: 4),
                Text(
                  job.company,
                  style: textTheme.titleMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 16),

                _DetailRow(icon: Icons.location_on_outlined, label: job.location),
                _DetailRow(icon: Icons.work_outline, label: job.employmentType),
                _DetailRow(
                  icon: Icons.payments_outlined,
                  label: job.displaySalary,
                ),
                _DetailRow(
                  icon: job.isOpen ? Icons.check_circle_outline : Icons.cancel_outlined,
                  label: job.isOpen ? 'Open' : 'Closed',
                ),
                if (job.closingDate != null)
                  _DetailRow(
                    icon: Icons.event_outlined,
                    label: 'Closes ${_formatDate(job.closingDate!)}',
                  ),
                _DetailRow(
                  icon: job.canApply ? Icons.how_to_reg_outlined : Icons.block_outlined,
                  label: job.canApply
                      ? 'Accepting applications'
                      : 'Not currently accepting applications',
                ),

                const SizedBox(height: 20),
                Text('Description', style: textTheme.titleMedium),
                const SizedBox(height: 8),
                Text(job.description, style: textTheme.bodyMedium),
              ],
            ),
          );
        },
      ),
    );
  }

  String _formatDate(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;

  const _DetailRow({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 20, color: colorScheme.onSurfaceVariant),
          const SizedBox(width: 8),
          Expanded(child: Text(label, style: Theme.of(context).textTheme.bodyMedium)),
        ],
      ),
    );
  }
}