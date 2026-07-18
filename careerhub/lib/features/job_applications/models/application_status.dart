// lib/features/job_applications/models/application_status.dart
//
// Mirrors CareerHub_API.Models.ApplicationStatus exactly (backend enum,
// see Program.cs — serialized as string via JsonStringEnumConverter).

enum ApplicationStatus {
  submitted,
  underReview,
  shortlisted,
  offered,
  rejected,
  withdrawn;

  String get displayLabel => switch (this) {
        ApplicationStatus.submitted => 'Submitted',
        ApplicationStatus.underReview => 'Under Review',
        ApplicationStatus.shortlisted => 'Shortlisted',
        ApplicationStatus.offered => 'Offered',
        ApplicationStatus.rejected => 'Rejected',
        ApplicationStatus.withdrawn => 'Withdrawn',
      };
}