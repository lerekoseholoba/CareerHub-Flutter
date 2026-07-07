import 'package:flutter/material.dart';

import 'models/job.dart';
import 'widgets/job_card.dart';

void main() {
  runApp(const CareerHubApp());
}

class CareerHubApp extends StatelessWidget {
  const CareerHubApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CareerHub Jobs',
      theme: ThemeData(
        useMaterial3: true,
        // Teal, not the Flutter-default blue — see README for why.
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  // Hardcoded for Week 1 — Week 2 replaces this with Job.fromJson() and a
  // live API call, without the Job class shape changing.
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('CareerHub Jobs')),
      body: ListView.builder(
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemCount: _jobs.length,
        itemBuilder: (context, index) => JobCard(job: _jobs[index]),
      ),
    );
  }
}