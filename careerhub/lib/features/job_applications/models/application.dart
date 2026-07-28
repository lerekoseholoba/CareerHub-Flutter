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
// has no company field at all. It's meant to be resolved via a
// client-side join against a Jobs cache, but no Jobs cache exists yet,
// so this stays null for now — a known, deliberate gap, not an oversight.
// This model just accepts an already-resolved value so it stays free of
// any persistence-layer import (Drift, Isar, etc.) or Dio.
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
      status: statusFromApi(dto.status),
    );
  }

  // Public — both application_isar.dart (if still present) and
  // app_database.dart's ApplicationEntryMapper call this, keeping
  // status parsing in one place instead of duplicating the mapping
  // per storage backend.
  static ApplicationStatus statusFromApi(String raw) => switch (raw) {
        'Submitted' => ApplicationStatus.submitted,
        'UnderReview' => ApplicationStatus.underReview,
        'Shortlisted' => ApplicationStatus.shortlisted,
        'Offered' => ApplicationStatus.offered,
        'Rejected' => ApplicationStatus.rejected,
        'Withdrawn' => ApplicationStatus.withdrawn,
        _ => ApplicationStatus.submitted,
      };
}