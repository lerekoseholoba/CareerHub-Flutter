enum ApplicationStatus {
  submitted,
  underReview,
  shortlisted,
  offered,
  rejected,
  withdrawn;

  String get label {
    return switch (this) {
      submitted => 'Submitted',
      underReview => 'Under Review',
      shortlisted => 'Shortlisted',
      offered => 'Offered',
      rejected => 'Rejected',
      withdrawn => 'Withdrawn',
    };
  }

  static ApplicationStatus fromApiValue(String value) {
    return switch (value) {
      'Submitted' => submitted,
      'UnderReview' => underReview,
      'Shortlisted' => shortlisted,
      'Offered' => offered,
      'Rejected' => rejected,
      'Withdrawn' => withdrawn,
      _ => submitted,
    };
  }
}