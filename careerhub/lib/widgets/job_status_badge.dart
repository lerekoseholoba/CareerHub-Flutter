import 'package:flutter/material.dart';

/// A small pill that shows whether a job is open or closed — a visual
/// signal a user can scan for across a list of cards, rather than having
/// to read every card's text.
///
/// Promoted out of `job_card.dart` into its own file per the extraction
/// criteria worked through in the README (Assignment-1.2, Question 4):
/// single responsibility, reused wherever job status needs to appear
/// (search results, employer dashboards, etc.), and testable on its own
/// since it depends only on this one `bool`, not on a [Job] or any parent
/// widget state.
///
/// Every colour here comes from [ColorScheme] — see Question 3 for why
/// each specific role was chosen:
/// - `tertiary` / `tertiaryContainer` for "open": Material 3 has no
///   dedicated "success" role, and `tertiary` is the accent role meant
///   for a positive/affirmative signal that isn't the primary brand
///   colour or an error.
/// - `error` / `errorContainer` for "closed": this one is exact, not
///   approximate — `error` exists specifically for a blocked/negative
///   state the user needs to notice.
class JobStatusBadge extends StatelessWidget {
  final bool isOpen;

  const JobStatusBadge({super.key, required this.isOpen});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    final Color background =
        isOpen ? colorScheme.tertiaryContainer : colorScheme.errorContainer;
    final Color foreground =
        isOpen ? colorScheme.onTertiaryContainer : colorScheme.onErrorContainer;
    final String label = isOpen ? 'Open' : 'Closed';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: foreground,
              fontWeight: FontWeight.bold,
            ),
      ),
    );
  }
}