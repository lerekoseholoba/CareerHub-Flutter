// lib/features/job_applications/data/applications_repository.dart
//
// Deliberately has no Riverpod imports — receives Dio and AppDatabase
// through the constructor (per Part 3.2's "must not obtain either
// itself"), so it can be constructed and tested without Riverpod at all.
// Note: brief says "Isar" — this project uses Drift instead, see Part 2's
// documented substitution (isar_community_generator/riverpod_generator
// analyzer conflict).
import 'package:dio/dio.dart';
import 'package:drift/drift.dart';

import '../../../data/api_result.dart';
import '../models/application.dart';
import 'app_database.dart';
import 'application_dto.dart';

class ApplicationsRepository {
  final Dio _dio;
  final AppDatabase _db;

  ApplicationsRepository(this._dio, this._db);

  /// Reads from the local cache only — no network call.
  Future<List<Application>> getCachedApplications() async {
    final entries = await _db.select(_db.applicationsTable).get();
    return entries.map((e) => e.toDomain()).toList();
  }

  /// Fetches from the API, writes the result to the local cache
  /// atomically inside a single transaction, and returns an ApiResult
  /// wrapping the domain list.
  Future<ApiResult<List<Application>>> fetchAndCacheApplications() async {
    try {
      final response = await _dio.get('/api/v1/applications/mine');

      // ASSUMPTION: bare array response, matching the sample JSON seen
      // for this endpoint — NOT the {"data": [...]} envelope JobsRepository
      // uses for /api/v1/jobs. Confirm against Scalar before relying on
      // this; if it's actually wrapped, change to:
      //   response.data['data'] as List<dynamic>
      final data = response.data as List<dynamic>;

      final dtos = data
          .map((json) => ApplicationDto.fromJson(json as Map<String, dynamic>))
          .toList();

      final applications = dtos.map((dto) => Application.fromDto(dto)).toList();

      await _db.transaction(() async {
        for (final dto in dtos) {
          await _db.into(_db.applicationsTable).insertOnConflictUpdate(
                ApplicationsTableCompanion.insert(
                  jobListingId: dto.jobListingId,
                  jobTitle: dto.jobTitle,
                  company: const Value.absent(), // no Jobs-cache join yet
                  dateApplied: DateTime.parse(dto.submittedAt),
                  status: dto.status,
                ),
              );
        }
      });

      return Success(applications);
    } on DioException catch (e) {
      return _failureForException<List<Application>>(e);
    } catch (e) {
      return Failure('Something went wrong while loading applications: $e');
    }
  }

  /// Submits a new application for [jobId] and returns the created
  /// [Application] on success.
  ///
  /// ASSUMPTION: the endpoint and request/response shape below are not
  /// confirmed against the live API — no submission call existed in this
  /// codebase before this method, since ApplyScreen currently only
  /// debug-prints its form values (a known, separately-tracked gap; see
  /// README). Confirm the route, field names, and response shape against
  /// Scalar before wiring ApplyScreen to call this.
  Future<ApiResult<Application>> submitApplication({
    required String jobId,
    required String fullName,
    required String email,
    required String coverLetter,
    required int yearsExperience,
    required DateTime startDate,
    String? portfolioUrl,
  }) async {
    try {
      final response = await _dio.post(
        '/api/v1/applications',
        data: {
          'jobListingId': jobId,
          'fullName': fullName,
          'email': email,
          'coverLetter': coverLetter,
          'yearsExperience': yearsExperience,
          'startDate': startDate.toIso8601String(),
          if (portfolioUrl != null && portfolioUrl.isNotEmpty)
            'portfolioUrl': portfolioUrl,
        },
      );

      final dto =
          ApplicationDto.fromJson(response.data as Map<String, dynamic>);

      return Success(Application.fromDto(dto));
    } on DioException catch (e) {
      return _failureForException<Application>(e);
    } catch (e) {
      return Failure('Something went wrong while submitting your application: $e');
    }
  }

  /// Maps a [DioException] to a specific, user-facing [Failure] based on
  /// its status code (or, if there's no response at all, its
  /// [DioException.type]) — shared between [fetchAndCacheApplications]
  /// and [submitApplication], since a null status code means the same
  /// thing (no response was ever received) regardless of which request
  /// failed, and 401/503 apply to both. 400/409/422 only ever occur on
  /// [submitApplication] in practice, but mapping them here too rather
  /// than in a second, near-duplicate helper costs nothing.
  Failure<T> _failureForException<T>(DioException e) {
    final statusCode = e.response?.statusCode;

    if (statusCode == null) {
      return switch (e.type) {
        DioExceptionType.connectionError => Failure<T>(
            'Could not reach the server. Check your internet connection.',
          ),
        DioExceptionType.connectionTimeout ||
        DioExceptionType.sendTimeout ||
        DioExceptionType.receiveTimeout =>
          Failure<T>('The connection timed out. Please try again.'),
        _ => Failure<T>(_messageForDioException(e)),
      };
    }

    return switch (statusCode) {
      400 => Failure<T>(
          'This submission contains invalid data.',
          statusCode: 400,
        ),
      401 => Failure<T>(
          'Your session has expired. Please log in again.',
          statusCode: 401,
        ),
      409 => Failure<T>(
          'You have already applied for this position.',
          statusCode: 409,
        ),
      422 => Failure<T>(
          'This listing is no longer accepting applications.',
          statusCode: 422,
        ),
      503 => Failure<T>(
          'The server is temporarily unavailable. Please try again shortly.',
          statusCode: 503,
        ),
      _ => Failure<T>(
          'The server returned an error (status $statusCode).',
          statusCode: statusCode,
        ),
    };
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