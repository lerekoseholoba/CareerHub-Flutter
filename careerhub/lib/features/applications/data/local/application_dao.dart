import 'package:drift/drift.dart';

import '../../domain/models/job_application.dart';
import 'app_database.dart';

part 'application_dao.g.dart';

@DriftAccessor(tables: [CachedApplications])
class ApplicationDao extends DatabaseAccessor<AppDatabase>
    with _$ApplicationDaoMixin {

  ApplicationDao(super.db);


  /// Reads cached applications without any network call.
  Future<List<JobApplication>> getAllApplications() async {
    final rows = await select(cachedApplications).get();

    return rows
        .map(JobApplication.fromCache)
        .toList();
  }


  /// Replaces existing cache atomically.
  Future<void> cacheApplications(
    List<JobApplication> applications,
  ) async {

    await transaction(() async {

      await delete(cachedApplications).go();

      await batch((batch) {

        batch.insertAll(
          cachedApplications,
          applications
              .map((application) => application.toCache())
              .toList(),
        );

      });

    });
  }


  /// Removes all cached applications.
  Future<void> clearCache() {
    return delete(cachedApplications).go();
  }
}