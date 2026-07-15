import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:careerhub/data/job_dto.dart';

part 'job.freezed.dart';

/// Represents a single job listing on CareerHub.
///
/// Nullability on each field reflects a deliberate domain decision — see
/// README.md Question 1 for the justification behind each choice.
@freezed
abstract class Job with _$Job {
  const factory Job({
    required String id,
    required String title,
    required String company,
    required String location,
    double? salary,
    DateTime? closingDate,
    required String description,
    required String employmentType,
    required bool isOpen,
  }) = _Job;

  /// A listing that has been closed — either the employer filled the role
  /// or its closing date has passed. `isOpen` is guaranteed false so no
  /// caller can forget to set it (see README Question 4).
  static Job closed({
    required String id,
    required String title,
    required String company,
    required String location,
    double? salary,
    DateTime? closingDate,
    required String description,
    required String employmentType,
  }) {
    return Job(
      id: id,
      title: title,
      company: company,
      location: location,
      salary: salary,
      closingDate: closingDate,
      description: description,
      employmentType: employmentType,
      isOpen: false,
    );
  }

  /// A fully remote listing. `location` is guaranteed to be exactly
  /// "Remote" so location-based filtering never has to deal with
  /// inconsistent free-text variants (see README Question 4).
  static Job remote({
    required String id,
    required String title,
    required String company,
    double? salary,
    DateTime? closingDate,
    required String description,
    required String employmentType,
    required bool isOpen,
  }) {
    return Job(
      id: id,
      title: title,
      company: company,
      location: 'Remote',
      salary: salary,
      closingDate: closingDate,
      description: description,
      employmentType: employmentType,
      isOpen: isOpen,
    );
  }

  /// Translation layer between CareerHub API's JobDto and this model:
  /// - `id` is a Guid on the API, so it's a String here rather than an int
  /// - `employmentType` arrives as the JobType enum's string name (e.g.
  ///   "FullTime") and is validated against the known set here; anything
  ///   unrecognized becomes "Unknown" rather than propagating a bad value
  /// - `salaryMin`/`salaryMax` are averaged into this model's single
  ///   nullable `salary`
  /// - the API never returns a closing date on JobResponse, so
  ///   `closingDate` is always null when built from the API
  static Job fromDto(JobDto dto) {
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
}

/// Extra behavior for [Job], kept as an extension (rather than methods
/// inside the @freezed class) to avoid a code-generation bug with the
/// current freezed prerelease when a private constructor is combined
/// with custom instance methods.
extension JobX on Job {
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

  /// Human-readable debug summary of this job. Named `debugString` rather
  /// than overriding `toString` because extensions cannot override methods
  /// inherited from Object.
  String debugString() {
    final closing = closingDate == null
        ? 'none'
        : '${closingDate!.year}-${closingDate!.month.toString().padLeft(2, '0')}-${closingDate!.day.toString().padLeft(2, '0')}';
    return 'Job(id: $id, title: "$title", company: "$company", '
        'location: $location, type: $employmentType, '
        'isOpen: $isOpen, canApply: $canApply, salary: $displaySalary, '
        'closingDate: $closing)';
  }
}