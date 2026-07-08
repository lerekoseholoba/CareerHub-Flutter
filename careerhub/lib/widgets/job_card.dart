import 'package:flutter/material.dart';

import '../models/job.dart';

/// Displays a single [Job] as a card.
///
/// Every value the user sees comes from the model — `displaySalary` for pay,
/// `canApply` for whether the job accepts applications — so this widget
/// never has to duplicate business logic that already lives on [Job].
class JobCard extends StatelessWidget {
  final Job job;

  const JobCard({super.key, required this.job});

  @override
  Widget build(BuildContext context) {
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
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                _StatusChip(isOpen: job.canApply),
              ],
            ),
            const SizedBox(height: 2),
            Text(
              job.company,
              style: const TextStyle(fontSize: 14, color: Colors.black54),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                const Icon(Icons.location_on_outlined,
                    size: 16, color: Colors.black45),
                const SizedBox(width: 4),
                Text(job.location, style: const TextStyle(fontSize: 13)),
                const SizedBox(width: 16),
                const Icon(Icons.work_outline, size: 16, color: Colors.black45),
                const SizedBox(width: 4),
                Text(job.employmentType, style: const TextStyle(fontSize: 13)),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              job.description,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 13, color: Colors.black87),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  job.displaySalary,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                // job.closingDate is the only nullable field left on the
                // model — collection-if means this Text simply doesn't
                // exist in the tree when there's no deadline, rather than
                // rendering an empty label or a placeholder.
                if (job.closingDate != null)
                  Text(
                    'Closes ${_formatDate(job.closingDate!)}',
                    style: const TextStyle(fontSize: 12, color: Colors.black54),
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

/// Small pill that gives the open/closed status a visual signal a user can
/// scan for, rather than requiring them to read the card's text.
class _StatusChip extends StatelessWidget {
  final bool isOpen;

  const _StatusChip({required this.isOpen});

  @override
  Widget build(BuildContext context) {
    final Color color = isOpen ? Colors.green.shade700 : Colors.red.shade700;
    final String label = isOpen ? 'Open' : 'Closed';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color, width: 1),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
    );
  }
}