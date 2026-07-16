enum ApplicationStatus {
  submitted,
  underReview,
  shortlisted,
  offered,
  rejected,
  withdrawn;

  String get displayLabel {
    return switch (this) {
      ApplicationStatus.submitted => 'Submitted',
      ApplicationStatus.underReview => 'Under Review',
      ApplicationStatus.shortlisted => 'Shortlisted',
      ApplicationStatus.offered => 'Offered',
      ApplicationStatus.rejected => 'Rejected',
      ApplicationStatus.withdrawn => 'Withdrawn',
    };
  }
}