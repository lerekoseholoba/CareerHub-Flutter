import 'package:dio/dio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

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

  Future<List<Job>> getJobs() async {
    final response = await _dio.get('/api/v1/jobs');

    final data = response.data['data'] as List<dynamic>;

    return data
        .map((json) => JobDto.fromJson(json as Map<String, dynamic>))
        .map(Job.fromDto)
        .toList();
  }
}