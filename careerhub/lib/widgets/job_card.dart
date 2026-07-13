import 'package:flutter/material.dart';

import '../models/job.dart';
import 'job_status_badge.dart';

/// Displays a single [Job] as a card.
///
/// Every value the user sees comes from the model — `displaySalary` for pay,
/// `canApply` for whether the job accepts applications — so this widget
/// never has to duplicate business logic that already lives on [Job].
///
/// All colours and text styles come from [Theme.of(context)] rather than
/// hardcoded values, so the card adapts correctly under `ThemeMode.system`
/// (see README, Assignment-1.2, Question 3 for the role-by-role mapping).
class JobCard extends StatelessWidget {
  final Job job;

  const JobCard({super.key, required this.job});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    job.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.titleMedium,
                  ),
                ),
                const SizedBox(width: 8),
                JobStatusBadge(isOpen: job.canApply),
              ],
            ),
            const SizedBox(height: 2),
            Text(
              job.company,
              style: textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Icon(Icons.location_on_outlined,
                    size: 16, color: colorScheme.onSurfaceVariant),
                const SizedBox(width: 4),
                Text(job.location, style: textTheme.bodySmall),
                const SizedBox(width: 16),
                Icon(Icons.work_outline,
                    size: 16, color: colorScheme.onSurfaceVariant),
                const SizedBox(width: 4),
                Text(job.employmentType, style: textTheme.bodySmall),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              job.description,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: textTheme.bodyMedium,
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  job.displaySalary,
                  style: textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                // job.closingDate is the only nullable field left on the
                // model — collection-if means this Text simply doesn't
                // exist in the tree when there's no deadline, rather than
                // rendering an empty label or a placeholder.
                //
                // Wrapped in Flexible (not left as a bare Text) because
                // this Row has no width cap of its own: in the GridView
                // layout (>=600px width), the cell is much narrower than
                // in the ListView layout, and salary + closing-date text
                // together can exceed that width. Flexible lets this
                // specific piece of secondary information shrink and
                // ellipsize instead of forcing the Row to overflow.
                if (job.closingDate != null)
                  Flexible(
                    child: Text(
                      'Closes ${_formatDate(job.closingDate!)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.end,
                      style: textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }
}