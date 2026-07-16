// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'job_application_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_JobApplicationDto _$JobApplicationDtoFromJson(Map<String, dynamic> json) =>
    _JobApplicationDto(
      applicantId: json['applicantId'] as String,
      jobListingId: json['jobListingId'] as String,
      applicantName: json['applicantName'] as String,
      jobTitle: json['jobTitle'] as String,
      status: json['status'] as String,
      submittedAt: DateTime.parse(json['submittedAt'] as String),
    );

Map<String, dynamic> _$JobApplicationDtoToJson(_JobApplicationDto instance) =>
    <String, dynamic>{
      'applicantId': instance.applicantId,
      'jobListingId': instance.jobListingId,
      'applicantName': instance.applicantName,
      'jobTitle': instance.jobTitle,
      'status': instance.status,
      'submittedAt': instance.submittedAt.toIso8601String(),
    };
