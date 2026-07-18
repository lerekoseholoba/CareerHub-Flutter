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
import 'applications_table.dart';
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
      return Failure(
        _messageForDioException(e),
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      return Failure('Something went wrong while loading applications: $e');
    }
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