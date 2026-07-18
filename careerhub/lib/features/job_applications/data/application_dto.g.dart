// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'application_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ApplicationDto _$ApplicationDtoFromJson(Map<String, dynamic> json) =>
    _ApplicationDto(
      applicantId: json['applicantId'] as String,
      jobListingId: json['jobListingId'] as String,
      applicantName: json['applicantName'] as String,
      jobTitle: json['jobTitle'] as String,
      status: json['status'] as String,
      submittedAt: json['submittedAt'] as String,
    );

Map<String, dynamic> _$ApplicationDtoToJson(_ApplicationDto instance) =>
    <String, dynamic>{
      'applicantId': instance.applicantId,
      'jobListingId': instance.jobListingId,
      'applicantName': instance.applicantName,
      'jobTitle': instance.jobTitle,
      'status': instance.status,
      'submittedAt': instance.submittedAt,
    };
