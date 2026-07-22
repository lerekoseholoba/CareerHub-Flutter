import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:isar_community/isar.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'api_result.dart';
import 'auth_interceptor.dart';
import '../providers/auth_provider.dart';
import '../core/isar_provider.dart';
import 'job_cache.dart';
import 'job_dto.dart';
import '../models/job.dart';

part 'jobs_repository.g.dart';

@riverpod
Dio dio(Ref ref) {
  final dio = Dio(
    BaseOptions(
      baseUrl: const String.fromEnvironment(
        'API_BASE_URL',
        defaultValue: 'http://10.0.2.2:5000',
      ),
      connectTimeout: const Duration(seconds: 120),
      receiveTimeout: const Duration(seconds: 120),
    ),
  );

  dio.interceptors.add(
    LogInterceptor(requestBody: true, responseBody: true),
  );

  // Plain client used by AuthInterceptor to retry requests after a token
  // refresh, without re-triggering the auth interceptor itself.
  final retryDio = Dio(
    BaseOptions(
      baseUrl: const String.fromEnvironment(
        'API_BASE_URL',
        defaultValue: 'http://10.0.2.2:5000',
      ),
    ),
  );

  dio.interceptors.add(
    AuthInterceptor(
      storage: const FlutterSecureStorage(),
      retryDio: retryDio,
      onUnauthenticated: ref.read(onUnauthenticatedProvider),
    ),
  );

  return dio;
}

@riverpod
JobsRepository jobsRepository(Ref ref) {
  return JobsRepository(
    dio: ref.watch(dioProvider),
    isar: ref.watch(isarProvider),
  );
}

/// Talks to CareerHub API's jobs endpoint and caches results in Isar for
/// offline-first reads. Deliberately has no Riverpod imports on the class
/// itself — it receives its Dio and Isar instances through the constructor,
/// so it can be constructed and tested without Riverpod at all.
class JobsRepository {
  final Dio _dio;
  final Isar _isar;

  const JobsRepository({required Dio dio, required Isar isar})
      : _dio = dio,
        _isar = isar;

  Future<ApiResult<List<Job>>> getJobs() async {
    try {
      final response = await _dio.get('/api/v1/jobs');

      final data = response.data['data'] as List<dynamic>;

      final jobs = data
          .map((json) => JobDto.fromJson(json as Map<String, dynamic>))
          .map(Job.fromDto)
          .toList();

      await _isar.writeTxn(() async {
        await _isar.jobCaches.clear();
        await _isar.jobCaches.putAll(
          jobs.map(_jobToCache).toList(),
        );
      });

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

  /// Reads every cached job out of Isar. Makes no network call — safe to
  /// use as an offline fallback or for instant first paint before
  /// [getJobs] resolves.
  Future<List<Job>> getCachedJobs() async {
    final cached = await _isar.jobCaches.where().findAll();
    return cached.map(_jobFromCache).toList();
  }

  /// Converts a domain [Job] into its Isar-persisted [JobCache].
  /// `id` is left as Isar.autoIncrement since getJobs() clears the
  /// collection before every write, so no stable Isar id is needed.
  JobCache _jobToCache(Job job) {
    return JobCache()
      ..jobId = job.id
      ..title = job.title
      ..company = job.company
      ..location = job.location
      ..salary = job.salary
      ..closingDate = job.closingDate
      ..description = job.description
      ..employmentType = job.employmentType
      ..isOpen = job.isOpen;
  }

  /// Converts a persisted [JobCache] back into the domain [Job] model.
  Job _jobFromCache(JobCache cache) {
    return Job(
      id: cache.jobId,
      title: cache.title,
      company: cache.company,
      location: cache.location,
      salary: cache.salary,
      closingDate: cache.closingDate,
      description: cache.description,
      employmentType: cache.employmentType,
      isOpen: cache.isOpen,
    );
  }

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