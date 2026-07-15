// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'job_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_JobDto _$JobDtoFromJson(Map<String, dynamic> json) => _JobDto(
      id: json['id'] as String,
      companyId: json['companyId'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      company: json['company'] as String,
      location: json['location'] as String,
      postedAt: DateTime.parse(json['postedAt'] as String),
      employmentType: json['employmentType'] as String,
      salaryMin: (json['salaryMin'] as num).toDouble(),
      salaryMax: (json['salaryMax'] as num).toDouble(),
      isOpen: json['isOpen'] as bool,
      applicationCount: (json['applicationCount'] as num).toInt(),
    );

Map<String, dynamic> _$JobDtoToJson(_JobDto instance) => <String, dynamic>{
      'id': instance.id,
      'companyId': instance.companyId,
      'title': instance.title,
      'description': instance.description,
      'company': instance.company,
      'location': instance.location,
      'postedAt': instance.postedAt.toIso8601String(),
      'employmentType': instance.employmentType,
      'salaryMin': instance.salaryMin,
      'salaryMax': instance.salaryMax,
      'isOpen': instance.isOpen,
      'applicationCount': instance.applicationCount,
    };
