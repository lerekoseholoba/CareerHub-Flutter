import 'package:freezed_annotation/freezed_annotation.dart';

import '../../data/dto/job_application_dto.dart';
import 'application_status.dart';

part 'job_application.freezed.dart';

@freezed
abstract class JobApplication with _$JobApplication {

  const JobApplication._();

  const factory JobApplication({
    required String id,
    required String applicantId,
    required String jobListingId,
    required String applicantName,
    required String jobTitle,
    required DateTime submittedAt,
    required ApplicationStatus status,
  }) = _JobApplication;


  factory JobApplication.fromDto(JobApplicationDto dto) {
    return JobApplication(
      id: dto.jobListingId,
      applicantId: dto.applicantId,
      jobListingId: dto.jobListingId,
      applicantName: dto.applicantName,
      jobTitle: dto.jobTitle,
      submittedAt: dto.submittedAt,
      status: ApplicationStatus.fromApiValue(dto.status),
    );
  }
}