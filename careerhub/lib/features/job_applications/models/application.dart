// lib/features/job_applications/models/application.dart
//
// id = jobListingId, not a dedicated application ID: the API has no
// surrogate key for "an application" — WithdrawApplication and
// UpdateApplicationStatus both key off (applicantId, jobId), and
// applicantId is constant across every row in GetMyApplications for
// a given caller, so jobListingId is the only field that's actually
// unique per row in this list.
//
// company is nullable and NOT sourced from the DTO: ApplicationResponse
// has no company field at all. It's resolved via a client-side join
// against the existing Jobs Isar cache (see JobsRepository), done in
// the applications repository layer, not here — this model just accepts
// an already-resolved value so it stays free of any Isar/Dio import.
import 'package:freezed_annotation/freezed_annotation.dart';
import 'application_status.dart';
import '../data/application_dto.dart';

part 'application.freezed.dart';

@freezed
abstract class Application with _$Application {
  const Application._();

  const factory Application({
    required String id,
    required String jobTitle,
    String? company,
    required DateTime dateApplied,
    required ApplicationStatus status,
  }) = _Application;

  factory Application.fromDto(ApplicationDto dto, {String? company}) {
    return Application(
      id: dto.jobListingId,
      jobTitle: dto.jobTitle,
      company: company,
      dateApplied: DateTime.parse(dto.submittedAt),
      status: _statusFromApi(dto.status),
    );
  }

  static ApplicationStatus _statusFromApi(String raw) => switch (raw) {
        'Submitted' => ApplicationStatus.submitted,
        'UnderReview' => ApplicationStatus.underReview,
        'Shortlisted' => ApplicationStatus.shortlisted,
        'Offered' => ApplicationStatus.offered,
        'Rejected' => ApplicationStatus.rejected,
        'Withdrawn' => ApplicationStatus.withdrawn,
        _ => ApplicationStatus.submitted,
      };
}