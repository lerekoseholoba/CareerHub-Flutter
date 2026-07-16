import 'package:freezed_annotation/freezed_annotation.dart';

part 'job_application_dto.freezed.dart';
part 'job_application_dto.g.dart';

/// Mirrors the exact JSON returned by:
/// GET /api/v1/applications/mine
///
/// This class belongs to the data layer and represents the API response.
/// Conversion into the domain model happens in JobApplication.fromDto().
@freezed
abstract class JobApplicationDto with _$JobApplicationDto {
  const factory JobApplicationDto({
    required String applicantId,
    required String jobListingId,
    required String applicantName,
    required String jobTitle,
    required String status,
    required DateTime submittedAt,
  }) = _JobApplicationDto;

  factory JobApplicationDto.fromJson(
    Map<String, dynamic> json,
  ) =>
      _$JobApplicationDtoFromJson(json);
}