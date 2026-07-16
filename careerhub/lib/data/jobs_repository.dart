import 'package:dio/dio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../core/network/dio_provider.dart';
import 'api_result.dart';
import 'job_dto.dart';
import '../models/job.dart';

part 'jobs_repository.g.dart';


@riverpod
JobsRepository jobsRepository(Ref ref) {
  return JobsRepository(
    ref.watch(dioProvider),
  );
}


/// Talks to CareerHub API's jobs endpoint.
///
/// Dio is injected through the provider graph instead of being created here,
/// which keeps this repository testable and independent of Riverpod.
class JobsRepository {
  final Dio _dio;

  JobsRepository(this._dio);


  Future<ApiResult<List<Job>>> getJobs() async {
    try {

      final response = await _dio.get(
        '/api/v1/jobs',
      );


      final data = response.data['data'] as List<dynamic>;


      final jobs = data
          .map(
            (json) => JobDto.fromJson(
              json as Map<String, dynamic>,
            ),
          )
          .map(Job.fromDto)
          .toList();


      return Success(jobs);


    } on DioException catch (e) {

      return Failure(
        _messageForDioException(e),
        statusCode: e.response?.statusCode,
      );


    } catch (e) {

      return Failure(
        'Something went wrong while loading jobs: $e',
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
        'The connection to the server timed out. Please try again.',


      DioExceptionType.badResponse =>
        'The server returned an error (status ${e.response?.statusCode}).',


      DioExceptionType.cancel =>
        'The request was cancelled.',


      DioExceptionType.connectionError =>
        'Could not connect to the server. Check your internet connection.',


      DioExceptionType.badCertificate =>
        'There was a problem with the server security certificate.',


      DioExceptionType.unknown =>
        'An unexpected network error occurred: ${e.message}',


      _ =>
        'An unexpected error occurred while contacting the server.',
    };
  }
}