import 'package:careerhub/data/job_dto.dart';

/// Represents a single job listing on CareerHub.
///
/// Nullability on each field reflects a deliberate domain decision — see
/// README.md Question 1 for the justification behind each choice.
class Job {
  final String id;
  final String title;
  final String company;
  final String location;
  final double? salary;
  final DateTime? closingDate;
  final String description;
  final String employmentType;
  final bool isOpen;

  Job({
    required this.id,
    required this.title,
    required this.company,
    required this.location,
    this.salary,
    this.closingDate,
    required this.description,
    required this.employmentType,
    required this.isOpen,
  });

  /// A listing that has been closed — either the employer filled the role
  /// or its closing date has passed. `isOpen` is guaranteed false so no
  /// caller can forget to set it (see README Question 4).
  Job.closed({
    required this.id,
    required this.title,
    required this.company,
    required this.location,
    this.salary,
    this.closingDate,
    required this.description,
    required this.employmentType,
  }) : isOpen = false;

  /// A fully remote listing. `location` is guaranteed to be exactly
  /// "Remote" so location-based filtering never has to deal with
  /// inconsistent free-text variants (see README Question 4).
  Job.remote({
    required this.id,
    required this.title,
    required this.company,
    this.salary,
    this.closingDate,
    required this.description,
    required this.employmentType,
    required this.isOpen,
  }) : location = 'Remote';

  /// Translation layer between CareerHub API's JobDto and this model:
  /// - `id` is a Guid on the API, so it's a String here rather than an int
  /// - `employmentType` arrives as the JobType enum's string name (e.g.
  ///   "FullTime") and is validated against the known set here; anything
  ///   unrecognized becomes "Unknown" rather than propagating a bad value
  /// - `salaryMin`/`salaryMax` are averaged into this model's single
  ///   nullable `salary`
  /// - the API never returns a closing date on JobResponse, so
  ///   `closingDate` is always null when built from the API
  factory Job.fromDto(JobDto dto) {
    return Job(
      id: dto.id,
      title: dto.title,
      company: dto.company,
      location: dto.location,
      salary: (dto.salaryMin + dto.salaryMax) / 2,
      closingDate: null,
      description: dto.description,
      employmentType: _validateEmploymentType(dto.employmentType),
      isOpen: dto.isOpen,
    );
  }

  static const _validEmploymentTypes = {
    'FullTime',
    'PartTime',
    'Contract',
    'Internship',
  };

  static String _validateEmploymentType(String value) {
    return _validEmploymentTypes.contains(value) ? value : 'Unknown';
  }

  /// True only if a JobSeeker can actually apply right now: the listing
  /// must be open, and if it has a closing date, that date must not have
  /// passed yet. This logic belongs on the model, not the widget.
  bool get canApply {
    if (!isOpen) return false;
    if (closingDate != null && closingDate!.isBefore(DateTime.now())) {
      return false;
    }
    return true;
  }

  /// The single source of truth for how salary is shown to the user.
  /// Widgets must call this instead of reading `salary` directly.
  String get displaySalary {
    if (salary == null) return 'Market-related';
    return 'R${salary!.toStringAsFixed(0)} per month';
  }

  @override
  String toString() {
    final closing = closingDate == null
        ? 'none'
        : '${closingDate!.year}-${closingDate!.month.toString().padLeft(2, '0')}-${closingDate!.day.toString().padLeft(2, '0')}';
    return 'Job(id: $id, title: "$title", company: "$company", '
        'location: $location, type: $employmentType, '
        'isOpen: $isOpen, canApply: $canApply, salary: $displaySalary, '
        'closingDate: $closing)';
  }
}