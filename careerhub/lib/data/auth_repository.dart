import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../models/user.dart';
import 'api_result.dart';

part 'auth_repository.g.dart';

/// Secure-storage key for the access token. Referenced from both this
/// file and auth_interceptor.dart, so it must not be redeclared or
/// re-typed as a string literal anywhere else — any drift between the
/// two would silently break token attachment/refresh.
const _accessTokenKey = 'access_token';

/// Secure-storage key for the refresh token. Same consistency
/// requirement as [_accessTokenKey].
const _refreshTokenKey = 'refresh_token';

@riverpod
AuthRepository authRepository(Ref ref) {
  // Deliberately a brand-new, bare Dio instance — NOT ref.watch(dioProvider).
  // dioProvider's Dio will later have an auth interceptor attached to it
  // that attempts token refresh on a 401 by calling back into
  // AuthRepository. If AuthRepository's own network calls (login,
  // refresh) went through that same interceptor-equipped Dio, a failed
  // refresh call could itself trigger another refresh attempt, which
  // could fail and trigger another — an infinite loop. Using a separate,
  // interceptor-free Dio here breaks that cycle structurally: this
  // repository's requests are never subject to the interceptor that only
  // it is allowed to drive.
  final dio = Dio(
    BaseOptions(
      baseUrl: const String.fromEnvironment(
        'API_BASE_URL',
        defaultValue: 'http://10.0.2.2:5000',
      ),
    ),
  );

  return AuthRepository(
    dio: dio,
    storage: const FlutterSecureStorage(),
  );
}

/// Handles login, logout, token refresh, and JWT decoding. Talks to the
/// API via its own plain Dio (see [authRepository] for why) and persists
/// tokens via [FlutterSecureStorage] rather than SharedPreferences or
/// Isar, since tokens are sensitive credentials, not app data.
class AuthRepository {
  final Dio _dio;
  final FlutterSecureStorage _storage;

  const AuthRepository({
    required Dio dio,
    required FlutterSecureStorage storage,
  })  : _dio = dio,
        _storage = storage;

  Future<String?> readAccessToken() {
    return _storage.read(key: _accessTokenKey);
  }

  /// True if [token]'s `exp` claim is in the past, or if the token can't
  /// be decoded at all (treated as expired out of caution — an
  /// undecodable token can never be trusted as valid). False only when
  /// the token decodes successfully and either has no `exp` claim or an
  /// `exp` claim that hasn't passed yet.
  bool isTokenExpired(String token) {
    final Map<String, dynamic> claims;
    try {
      claims = _decodeJwtPayload(token);
    } catch (_) {
      return true;
    }

    final exp = claims['exp'];
    if (exp == null) return false;

    final expiry = DateTime.fromMillisecondsSinceEpoch(
      (exp as int) * 1000,
    );
    return expiry.isBefore(DateTime.now());
  }

  /// Builds a [User] from a token's claims. Assumes the token is already
  /// known to be valid and non-expired by the time this is called —
  /// callers should check [isTokenExpired] first.
  ///
  /// This backend's JWTs carry `sub` (or `nameid`) for the user id and
  /// do not include `email` or `name` claims, so those are read
  /// defensively rather than force-cast — a missing claim falls back
  /// to an empty string / the id instead of throwing.
  User decodeUser(String token) {
    final claims = _decodeJwtPayload(token);

    final id = (claims['sub'] ?? claims['nameid']) as String;
    final email = claims['email'] as String? ?? '';
    final displayName =
        (claims['name'] as String?) ?? (email.isNotEmpty ? email : id);

    return User(
      id: id,
      email: email,
      displayName: displayName,
    );
  }

  Future<ApiResult<User>> login(String email, String password) async {
    try {
      final response = await _dio.post(
        '/api/v1/auth/login',
        data: {'email': email, 'password': password},
      );

      // This backend returns the access token under "token", not
      // "accessToken", and does not currently return a refresh token
      // from the login endpoint at all — so the refresh token is read
      // defensively and only persisted if present.
      final accessToken = response.data['token'] as String;
      final refreshToken = response.data['refreshToken'] as String?;

      await _storage.write(key: _accessTokenKey, value: accessToken);
      if (refreshToken != null) {
        await _storage.write(key: _refreshTokenKey, value: refreshToken);
      }

      return Success(decodeUser(accessToken));
    } on DioException catch (e) {
      final statusCode = e.response?.statusCode;
      if (statusCode == 400 || statusCode == 401) {
        return const Failure('Incorrect email or password.');
      }
      return Failure(_messageForDioException(e), statusCode: statusCode);
    } catch (e) {
      return Failure('Something went wrong while logging in: $e');
    }
  }

  /// Attempts to exchange the stored refresh token for a new access
  /// token. Returns the decoded [User] on success, or `null` if there
  /// was no refresh token to use or the refresh attempt itself failed —
  /// in the failure case, all stored tokens are wiped, since a rejected
  /// refresh token means the session can no longer be trusted at all.
  Future<User?> tryRefresh() async {
    final refreshToken = await _storage.read(key: _refreshTokenKey);
    if (refreshToken == null) return null;

    try {
      final response = await _dio.post(
        '/api/auth/refresh',
        data: {'refreshToken': refreshToken},
      );

      final newAccessToken =
          (response.data['token'] ?? response.data['accessToken']) as String;
      await _storage.write(key: _accessTokenKey, value: newAccessToken);

      final newRefreshToken = response.data['refreshToken'] as String?;
      if (newRefreshToken != null) {
        await _storage.write(key: _refreshTokenKey, value: newRefreshToken);
      }

      return decodeUser(newAccessToken);
    } catch (_) {
      await _storage.deleteAll();
      return null;
    }
  }

  Future<void> logout() {
    return _storage.deleteAll();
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

  /// Decodes a JWT's payload (the middle, base64url-encoded segment)
  /// into its claims map. JWTs use base64url without padding, but
  /// Dart's base64 codec requires the input length to be a multiple of
  /// four — so '=' padding characters must be added back before
  /// decoding. The number needed is `(4 - length % 4) % 4`: this handles
  /// all three possible remainders (1, 2, 3) and correctly adds zero
  /// padding when the segment is already a multiple of four.
  static Map<String, dynamic> _decodeJwtPayload(String token) {
    final segments = token.split('.');
    var payload = segments[1];

    payload += '=' * ((4 - payload.length % 4) % 4);

    final decodedBytes = base64Url.decode(payload);
    final decodedString = utf8.decode(decodedBytes);
    return jsonDecode(decodedString) as Map<String, dynamic>;
  }
}