// lib/features/job_applications/widgets/application_card.dart
import 'package:flutter/material.dart';

import '../models/application_status.dart';
import 'application_status_badge.dart';

/// Displays a single application as a card. Deliberately receives every
/// value it needs as a typed, named, required parameter rather than an
/// [Application] object or a ref — per Part 6.2, this widget must not
/// call ref.watch itself, so the parent screen owns all state access
/// and this stays a pure, easily-testable StatelessWidget.
class ApplicationCard extends StatelessWidget {
  final String jobTitle;
  final String? company;
  final DateTime dateApplied;
  final ApplicationStatus status;

  const ApplicationCard({
    super.key,
    required this.jobTitle,
    required this.company,
    required this.dateApplied,
    required this.status,
  });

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
                    jobTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.titleMedium,
                  ),
                ),
                const SizedBox(width: 8),
                ApplicationStatusBadge(status: status),
              ],
            ),
            const SizedBox(height: 2),
            Text(
              // company is nullable — see Part 1's client-side-join note
              // in models/application.dart for why it may be absent.
              company ?? 'Company unavailable',
              style: textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Icon(Icons.event_outlined,
                    size: 16, color: colorScheme.onSurfaceVariant),
                const SizedBox(width: 4),
                Text('Applied ${_formatDate(dateApplied)}',
                    style: textTheme.bodySmall),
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