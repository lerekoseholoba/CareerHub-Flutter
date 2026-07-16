import 'package:freezed_annotation/freezed_annotation.dart';

import '../../data/dto/job_application_dto.dart';
import 'application_status.dart';

part 'job_application.freezed.dart';

/// Represents a single job application submitted by the current user.
///
/// This is the application's domain model. It is immutable and contains
/// only business data. It has no knowledge of networking, Dio, or local
/// persistence.
@freezed
abstract class JobApplication with _$JobApplication {
  const factory JobApplication({
    required String applicantId,
    required String jobListingId,
    required String applicantName,
    required String jobTitle,
    required DateTime submittedAt,
    required ApplicationStatus status,
  }) = _JobApplication;

  /// Converts the API DTO into the domain model.
  static JobApplication fromDto(JobApplicationDto dto) {
    return JobApplication(
      applicantId: dto.applicantId,
      jobListingId: dto.jobListingId,
      applicantName: dto.applicantName,
      jobTitle: dto.jobTitle,
      submittedAt: dto.submittedAt,
      status: ApplicationStatus.values.firstWhere(
        (status) =>
            status.name.toLowerCase() ==
            _toCamelCase(dto.status).toLowerCase(),
        orElse: () => ApplicationStatus.submitted,
      ),
    );
  }

  /// Converts API enum strings like "UnderReview" into
  /// Dart enum names like "underReview".
  static String _toCamelCase(String value) {
    if (value.isEmpty) return value;
    return value[0].toLowerCase() + value.substring(1);
  }
}