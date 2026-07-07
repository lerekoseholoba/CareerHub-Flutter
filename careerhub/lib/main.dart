import '../lib/models/job.dart';

void main() {
  // 1. Fully populated job — every field set, salary present.
  final fullyPopulatedJob = Job(
    title: 'Senior Flutter Developer',
    company: 'Nova Digital',
    location: 'Cape Town',
    salary: 45000,
    closingDate: DateTime(2026, 8, 15),
    description: 'Build and maintain CareerHub\'s mobile app.',
    employmentType: 'Full-time',
    isOpen: true,
  );

  // 2. Job with all nullable fields omitted — only required fields.
  // salary and closingDate are the only nullable fields now, so this
  // job still has location and description, just no pay or deadline.
  final minimalJob = Job(
    title: 'Junior Data Analyst',
    company: 'Free State Insights',
    location: 'Bloemfontein',
    description: 'Support the analytics team with reporting and dashboards.',
    employmentType: 'Contract',
    isOpen: true,
  );

  // 3. Closed job using the named constructor.
  final closedJob = Job.closed(
    title: 'Marketing Coordinator',
    company: 'Bloem Retail Group',
    location: 'Bloemfontein',
    salary: 22000,
    closingDate: DateTime(2026, 6, 1),
    employmentType: 'Full-time',
  );

  // 4. Remote job using the other named constructor.
  final remoteJob = Job.remote(
    title: 'Backend Engineer',
    company: 'Horizon Systems',
    salary: null, // confidential
    closingDate: DateTime(2026, 12, 1),
    employmentType: 'Full-time',
    isOpen: true,
  );

  final jobs = [fullyPopulatedJob, minimalJob, closedJob, remoteJob];

  for (final job in jobs) {
    print(job);
  }

  print('\n--- Targeted checks ---');
  print('Fully populated job displaySalary: ${fullyPopulatedJob.displaySalary}');
  print('Minimal job displaySalary: ${minimalJob.displaySalary}');
  print('Closed job canApply (expect false): ${closedJob.canApply}');
  print('Fully populated job canApply (expect true): ${fullyPopulatedJob.canApply}');
  print('Minimal job canApply (expect true): ${minimalJob.canApply}');
  print('Remote job location (expect "Remote"): ${remoteJob.location}');
  print('Remote job displaySalary (expect Market-related): ${remoteJob.displaySalary}');
}