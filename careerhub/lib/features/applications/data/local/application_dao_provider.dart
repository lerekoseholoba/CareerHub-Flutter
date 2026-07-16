import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'app_database.dart';
import 'application_dao.dart';
import '../../../../providers/app_providers.dart';

part 'application_dao_provider.g.dart';


@riverpod
ApplicationDao applicationDao(Ref ref) {
  return ApplicationDao(
    ref.watch(appDatabaseProvider),
  );
}