// lib/features/job_applications/data/application_dto.dart
//
// Mirrors ApplicationResponse as returned by GET /applications/mine.
// Note: this DTO is shared server-side with the employer-facing
// GetApplicantsForJob endpoint, so it carries applicantName even
// though it's redundant for the caller's own applications view —
// kept here anyway so fromJson doesn't silently drop an API field.
import 'package:freezed_annotation/freezed_annotation.dart';

part 'application_dto.freezed.dart';
part 'application_dto.g.dart';

@freezed
abstract class ApplicationDto with _$ApplicationDto {
  const factory ApplicationDto({
    required String applicantId,
    required String jobListingId,
    required String applicantName,
    required String jobTitle,
    required String status,       // e.g. "Submitted", "UnderReview"
    required String submittedAt,  // raw ISO-8601 string
  }) = _ApplicationDto;

  factory ApplicationDto.fromJson(Map<String, dynamic> json) =>
      _$ApplicationDtoFromJson(json);
}