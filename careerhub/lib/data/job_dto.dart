/// Mirrors the exact JSON shape returned by CareerHub API's
/// `GET /api/v{version}/jobs` endpoint (see CareerHub_API.DTOs.JobResponse).
/// Captures every field the API sends — including `companyId` and
/// `applicationCount`, which the Flutter `Job` model doesn't use — so no
/// data is lost when parsing the response.
class JobDto {
  final String id;
  final String companyId;
  final String title;
  final String description;
  final String company;
  final String location;
  final DateTime postedAt;
  final String employmentType;
  final double salaryMin;
  final double salaryMax;
  final bool isOpen;
  final int applicationCount;

  JobDto({
    required this.id,
    required this.companyId,
    required this.title,
    required this.description,
    required this.company,
    required this.location,
    required this.postedAt,
    required this.employmentType,
    required this.salaryMin,
    required this.salaryMax,
    required this.isOpen,
    required this.applicationCount,
  });

  /// Reads directly from the JSON map returned by JobResponse. Field
  /// names match the API's camelCase JSON output (ASP.NET Core's default
  /// System.Text.Json naming policy). `employmentType` arrives as the
  /// JobType enum's string name (e.g. "FullTime"), not a numeric index —
  /// the API serializes enums via JsonStringEnumConverter.
  factory JobDto.fromJson(Map<String, dynamic> json) {
    return JobDto(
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
      applicationCount: json['applicationCount'] as int,
    );
  }
}