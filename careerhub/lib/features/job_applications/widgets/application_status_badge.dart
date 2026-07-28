// lib/features/job_applications/widgets/application_status_badge.dart
import 'package:flutter/material.dart';

import '../models/application_status.dart';

/// Maps every [ApplicationStatus] value to a distinct Material 3 colour
/// role via a switch expression — the compiler enforces exhaustiveness,
/// so adding a new status without updating this widget is a compile-time
/// error, not a silent runtime fallback (per Part 6.4).
class ApplicationStatusBadge extends StatelessWidget {
  final ApplicationStatus status;

  const ApplicationStatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    final (Color background, Color foreground) = switch (status) {
      ApplicationStatus.submitted => (
          colorScheme.secondaryContainer,
          colorScheme.onSecondaryContainer,
        ),
      ApplicationStatus.underReview => (
          colorScheme.primaryContainer,
          colorScheme.onPrimaryContainer,
        ),
      ApplicationStatus.shortlisted => (
          colorScheme.tertiaryContainer,
          colorScheme.onTertiaryContainer,
        ),
      ApplicationStatus.offered => (
          colorScheme.tertiary,
          colorScheme.onTertiary,
        ),
      ApplicationStatus.rejected => (
          colorScheme.errorContainer,
          colorScheme.onErrorContainer,
        ),
      ApplicationStatus.withdrawn => (
          colorScheme.surfaceContainerHighest,
          colorScheme.onSurfaceVariant,
        ),
    };

    // The badge already shows status.displayLabel as visible text, but
    // Part 8.2 requires an explicit semanticsLabel stating the status
    // name regardless — this makes the accessible name a guaranteed,
    // literal statement of the status ("Rejected", not just a colour a
    // screen-reader user can't perceive), rather than depending on the
    // inner Text's own implicit semantics being read as expected. Wrapping
    // it in ExcludeSemantics stops the inner Text from also being
    // announced, so a screen reader states the label once, not twice.
    return Semantics(
      label: status.displayLabel,
      child: ExcludeSemantics(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Text(
            status.displayLabel,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: foreground,
                  fontWeight: FontWeight.bold,
                ),
          ),
        ),
      ),
    );
  }
}