import 'package:freezed_annotation/freezed_annotation.dart';

part 'job_dto.freezed.dart';
part 'job_dto.g.dart';

@freezed
abstract class JobDto with _$JobDto {
  const factory JobDto({
    required String id,
    required String companyId,
    required String title,
    required String description,
    required String company,
    required String location,
    required DateTime postedAt,
    required String employmentType,
    required double salaryMin,
    required double salaryMax,
    required bool isOpen,
    required int applicationCount,
  }) = _JobDto;

  factory JobDto.fromJson(Map<String, dynamic> json) =>
      _$JobDtoFromJson(json);
}