import 'package:dio/dio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../domain/models/job_application.dart';
import '../dto/job_application_dto.dart';
import '../local/application_dao.dart';
import '../../../../data/api_result.dart';

part 'applications_repository.g.dart';


@riverpod
ApplicationsRepository applicationsRepository(
  Ref ref,
) {
  return ApplicationsRepository(
    ref.watch(dioProvider),
    ref.watch(applicationDaoProvider),
  );
}


class ApplicationsRepository {
  final Dio _dio;
  final ApplicationDao _dao;

  ApplicationsRepository(
    this._dio,
    this._dao,
  );


  /// Reads applications from local storage only.
  ///
  /// No network request is made.
  Future<List<JobApplication>> getCachedApplications() {
    return _dao.getAllApplications();
  }


  /// Fetches applications from the API,
  /// updates local cache,
  /// and returns the fresh data.
  Future<ApiResult<List<JobApplication>>> fetchApplications() async {
    try {

      final response = await _dio.get(
        '/api/v1/applications/mine',
      );


      final data = response.data as List<dynamic>;


      final applications = data
          .map(
            (json) => JobApplicationDto.fromJson(
              json as Map<String, dynamic>,
            ),
          )
          .map(JobApplication.fromDto)
          .toList();


      // Drift transaction happens inside the DAO.
      await _dao.cacheApplications(
        applications,
      );


      return Success(applications);

    } on DioException catch (e) {

      return Failure(
        _messageForDioException(e),
        statusCode: e.response?.statusCode,
      );

    } catch (e) {

      return Failure(
        'Something went wrong while loading applications: $e',
      );
    }
  }


  String _messageForDioException(
    DioException e,
  ) {

    return switch (e.type) {

      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout =>
        'The connection timed out.',


      DioExceptionType.badResponse =>
        'The server returned an error (${e.response?.statusCode}).',


      DioExceptionType.connectionError =>
        'No internet connection available.',


      DioExceptionType.cancel =>
        'The request was cancelled.',


      _ =>
        'An unexpected network error occurred.',
    };
  }
}