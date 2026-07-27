import 'package:isar_community/isar.dart';

part 'job_cache.g.dart';

/// On-device Isar representation of a job listing.
///
/// This is neither the domain [Job] model nor the API [JobDto] — it exists
/// solely so a [Job] can be fully reconstructed from local storage without
/// a network call. Isar requires plain, non-final, non-const fields so its
/// generated code can assign them directly during (de)serialization.
@collection
class JobCache {
  Id id = Isar.autoIncrement;

  late String jobId;
  late String title;
  late String company;
  late String location;
  late double? salary;
  late DateTime? closingDate;
  late String description;
  late String employmentType;
  late bool isOpen;
}