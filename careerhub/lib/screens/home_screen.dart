import 'package:flutter/material.dart';

import '../models/job.dart';
import '../widgets/job_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  // Hardcoded for Week 1 — Week 2 replaces this with Job.fromJson() and a
  // live API call, without the Job class shape changing. Declared static
  // final at the class level (not inside build()) so it is created once,
  // not recreated on every rebuild.
  static final List<Job> _jobs = [
    // 1. Fully populated, open job — every field set, salary present.
    Job(
      title: 'Senior Flutter Developer',
      company: 'Nova Digital',
      location: 'Cape Town',
      salary: 45000,
      closingDate: DateTime(2026, 8, 15),
      description:
          "Build and maintain CareerHub's mobile app across iOS and Android.",
      employmentType: 'Full-time',
      isOpen: true,
    ),

    // 2. Open job with no salary — displaySalary must fall back to
    // "Market-related" and the card must show no blank/N/A in its place.
    Job(
      title: 'Junior Data Analyst',
      company: 'Free State Insights',
      location: 'Bloemfontein',
      description:
          'Support the analytics team with reporting and dashboards.',
      employmentType: 'Contract',
      isOpen: true,
    ),

    // 3. Closed job, built via the named constructor — canApply must be
    // false and the status chip must read "Closed".
    Job.closed(
      title: 'Marketing Coordinator',
      company: 'Bloem Retail Group',
      location: 'Bloemfontein',
      salary: 22000,
      closingDate: DateTime(2026, 6, 1),
      description:
          'Coordinate seasonal marketing campaigns across store locations.',
      employmentType: 'Full-time',
    ),

    // 4. Remote job, built via the named constructor — location must read
    // "Remote", salary and closingDate are both omitted (confidential pay,
    // rolling/ongoing hire), so the card must show "Market-related" and no
    // closing-date row at all.
    Job.remote(
      title: 'Backend Engineer',
      company: 'Horizon Systems',
      description: "Design and maintain CareerHub's job-matching API.",
      employmentType: 'Full-time',
      isOpen: true,
    ),
  ];

  // Visual-only for now — no filtering logic wired up until Day 3.
  static const List<String> _filters = ['All', 'Remote', 'Full-time'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('CareerHub Jobs')),
      // Column, not just ListView.builder directly, because the filter
      // chip row needs to sit pinned above the scrolling list rather than
      // scroll away with it (see README, Assignment-1.2, Question 1).
      body: Column(
        children: [
          _FilterChipRow(filters: _filters),
          // Expanded is the fix from Question 1: Column hands its children
          // an unbounded height by default, which ListView.builder cannot
          // accept. Expanded forces Column to compute the remaining
          // bounded space (screen height minus the chip row) and pass
          // that down as a tight constraint instead.
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: _jobs.length,
              itemBuilder: (context, index) => JobCard(job: _jobs[index]),
            ),
          ),
        ],
      ),
    );
  }
}

/// The pinned, horizontally-scrolling row of filter chips above the job
/// list. Chips are display-only for now — `onSelected` is a no-op until
/// filtering logic is added later in the week.
class _FilterChipRow extends StatelessWidget {
  final List<String> filters;

  const _FilterChipRow({required this.filters});

  @override
  Widget build(BuildContext context) {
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
                selected: i == 0, // "All" selected by default, visual only
                onSelected: (_) {},
              ),
            ],
          ],
        ),
      ),
    );
  }
}