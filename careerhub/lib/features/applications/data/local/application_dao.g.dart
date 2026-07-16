// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'application_dao.dart';

// ignore_for_file: type=lint
mixin _$ApplicationDaoMixin on DatabaseAccessor<AppDatabase> {
  $CachedApplicationsTable get cachedApplications =>
      attachedDatabase.cachedApplications;
  ApplicationDaoManager get managers => ApplicationDaoManager(this);
}

class ApplicationDaoManager {
  final _$ApplicationDaoMixin _db;
  ApplicationDaoManager(this._db);
  $$CachedApplicationsTableTableManager get cachedApplications =>
      $$CachedApplicationsTableTableManager(
        _db.attachedDatabase,
        _db.cachedApplications,
      );
}
