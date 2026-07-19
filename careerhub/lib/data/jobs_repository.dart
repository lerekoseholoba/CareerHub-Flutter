import 'package:dio/dio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'api_result.dart';
import 'job_dto.dart';
import '../models/job.dart';

part 'jobs_repository.g.dart';

@riverpod
Dio dio(Ref ref) {
  final dio = Dio(
    BaseOptions(
      // 10.0.2.2 is the Android emulator's alias for the host machine's
      // localhost. Override at build/run time, e.g.:
      // flutter run --dart-define=API_BASE_URL=http://10.0.2.2:5000
      baseUrl: const String.fromEnvironment(
        'API_BASE_URL',
        defaultValue: 'http://10.0.2.2:5000',
      ),
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
    ),
  );

  // TEMPORARY — manual test token, no login flow exists yet. Expires
  // ~1hr after generation (see /api/v1/auth/login response). Remove
  // before any real submission; replace with a proper auth interceptor
  // once a login flow is built.
  const testToken = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJzdWIiOiI3YzM1ZmZmNy05ZTY3LTRmM2UtYjMyNy1jNTI4YmFhNGJlY2EiLCJuYW1laWQiOiI3YzM1ZmZmNy05ZTY3LTRmM2UtYjMyNy1jNTI4YmFhNGJlY2EiLCJyb2xlIjpbIkFwcGxpY2FudCIsIkFwcGxpY2FudCJdLCJuYmYiOjE3ODQ0NjY3NDksImV4cCI6MTc4NDQ3MDM0OSwiaWF0IjoxNzg0NDY2NzQ5fQ.0VnHlZ8tzh5yRvpUnh2SGD6d4ftqQMYsK83V6HH2ZuY';

  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) {
        options.headers['Authorization'] = 'Bearer $testToken';
        handler.next(options);
      },
    ),
  );

  dio.interceptors.add(
    LogInterceptor(requestBody: true, responseBody: true),
  );

  return dio;
}

@riverpod
JobsRepository jobsRepository(Ref ref) {
  return JobsRepository(ref.watch(dioProvider));
}

/// Talks to CareerHub API's jobs endpoint. Deliberately has no Riverpod
/// imports — it receives its Dio instance through the constructor, so it
/// can be constructed and tested without Riverpod at all.
class JobsRepository {
  final Dio _dio;

  JobsRepository(this._dio);

  Future<ApiResult<List<Job>>> getJobs() async {
    try {
      final response = await _dio.get('/api/v1/jobs');

      final data = response.data['data'] as List<dynamic>;

      final jobs = data
          .map((json) => JobDto.fromJson(json as Map<String, dynamic>))
          .map(Job.fromDto)
          .toList();

      return Success(jobs);
    } on DioException catch (e) {
      return Failure(
        _messageForDioException(e),
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      return Failure('Something went wrong while loading jobs: $e');
    }
  }

  /// Converts a [DioException] into a human-readable message, based on
  /// the kind of failure that occurred (timeout, bad response, no
  /// connection, etc.), rather than surfacing Dio's raw exception text.
  String _messageForDioException(DioException e) {
    return switch (e.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout =>
        'The connection to the server timed out. Please try again.',
      DioExceptionType.badResponse =>
        'The server returned an error (status ${e.response?.statusCode}).',
      DioExceptionType.cancel => 'The request was cancelled.',
      DioExceptionType.connectionError =>
        'Could not connect to the server. Check your internet connection.',
      DioExceptionType.badCertificate =>
        'There was a problem with the server\'s security certificate.',
      DioExceptionType.unknown =>
        'An unexpected network error occurred: ${e.message}',
      _ => 'An unexpected error occurred while contacting the server.',
    };
  }
}