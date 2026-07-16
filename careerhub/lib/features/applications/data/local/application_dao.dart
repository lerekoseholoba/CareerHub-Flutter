import 'package:drift/drift.dart';

import 'app_database.dart';

part 'application_dao.g.dart';

@DriftAccessor(tables: [CachedApplications])
class ApplicationDao extends DatabaseAccessor<AppDatabase>
    with _$ApplicationDaoMixin {
  ApplicationDao(super.db);

  /// Returns every cached application.
  Future<List<CachedApplication>> getAllApplications() {
    return select(cachedApplications).get();
  }

  /// Replaces the cache with a fresh list from the API.
  Future<void> cacheApplications(
    List<CachedApplicationsCompanion> applications,
  ) async {
    await transaction(() async {
      await delete(cachedApplications).go();
      await batch((batch) {
        batch.insertAll(cachedApplications, applications);
      });
    });
  }

  /// Clears every cached application.
  Future<void> clearCache() {
    return delete(cachedApplications).go();
  }
}