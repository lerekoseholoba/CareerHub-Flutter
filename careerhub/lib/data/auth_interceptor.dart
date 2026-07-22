import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Secure-storage key for the access token. Must stay identical to the
/// constant of the same name in auth_repository.dart — if the two
/// diverge, this interceptor will read from a different storage key
/// than the repository writes to, silently breaking token attachment.
const _accessTokenKey = 'access_token';

/// Secure-storage key for the refresh token. Same consistency
/// requirement as [_accessTokenKey].
const _refreshTokenKey = 'refresh_token';

/// Path fragment identifying the refresh endpoint. Used to detect
/// whether a 401 came from the refresh call itself (in which case the
/// refresh token is invalid and there's nothing left to retry) versus
/// from some other request (in which case a refresh should be
/// attempted).
const _refreshEndpointPath = '/api/auth/refresh';

/// Attaches the access token to outgoing requests and transparently
/// handles 401s by refreshing the token and retrying the original
/// request. Deliberately has no dependency on Riverpod or any other
/// providers-layer code: [onUnauthenticated] is a plain callback handed
/// in by whatever assembles this interceptor, so this file never needs
/// to import upward into the providers layer.
class AuthInterceptor extends Interceptor {
  final FlutterSecureStorage storage;

  /// A separate Dio instance (no interceptors attached) used for the
  /// refresh call and for retrying the original request after a
  /// successful refresh. Using the same Dio that this interceptor is
  /// attached to would re-trigger this same interceptor recursively.
  final Dio retryDio;

  /// Called when the refresh token itself turns out to be invalid, or
  /// when there's no refresh token to use at all — i.e. when the
  /// session can no longer be trusted and the app should be forced
  /// back to a logged-out state.
  final void Function() onUnauthenticated;

  bool _isRefreshing = false;

  /// Requests that hit a 401 while a refresh is already in progress
  /// queue here instead of firing their own refresh attempt. Each
  /// Completer resolves with the new access token on success, or
  /// completes with an error if the in-flight refresh fails.
  final List<Completer<String>> _queue = [];

  AuthInterceptor({
    required this.storage,
    required this.retryDio,
    required this.onUnauthenticated,
  });

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await storage.read(key: _accessTokenKey);
    if (token != null) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    // Case 1: not a 401 — nothing for this interceptor to do.
    if (err.response?.statusCode != 401) {
      handler.next(err);
      return;
    }

    // Case 2: the 401 came from the refresh request itself — the
    // refresh token is invalid, so there's nothing left to retry.
    final failingPath = err.requestOptions.path;
    if (failingPath.contains(_refreshEndpointPath)) {
      _drainQueue(err);
      await storage.deleteAll();
      onUnauthenticated();
      handler.next(err);
      return;
    }

    // Case 3: a refresh is already in progress — queue behind it
    // instead of starting a second, redundant refresh.
    if (_isRefreshing) {
      final completer = Completer<String>();
      _queue.add(completer);
      try {
        final newToken = await completer.future;
        final retryOptions = err.requestOptions;
        retryOptions.headers['Authorization'] = 'Bearer $newToken';
        final response = await retryDio.fetch(retryOptions);
        handler.resolve(response);
      } catch (_) {
        handler.next(err);
      }
      return;
    }

    // Case 4: no refresh in progress — this request drives the
    // refresh attempt.
    _isRefreshing = true;
    try {
      final refreshToken = await storage.read(key: _refreshTokenKey);
      if (refreshToken == null) {
        _drainQueue(err);
        await storage.deleteAll();
        onUnauthenticated();
        handler.next(err);
        return;
      }

      try {
        final response = await retryDio.post(
          _refreshEndpointPath,
          data: {'refreshToken': refreshToken},
        );

        final newAccessToken = response.data['accessToken'] as String;
        await storage.write(key: _accessTokenKey, value: newAccessToken);

        final newRefreshToken = response.data['refreshToken'] as String?;
        if (newRefreshToken != null) {
          await storage.write(key: _refreshTokenKey, value: newRefreshToken);
        }

        for (final completer in _queue) {
          completer.complete(newAccessToken);
        }
        _queue.clear();

        final retryOptions = err.requestOptions;
        retryOptions.headers['Authorization'] = 'Bearer $newAccessToken';
        final retryResponse = await retryDio.fetch(retryOptions);
        handler.resolve(retryResponse);
      } catch (_) {
        _drainQueue(err);
        await storage.deleteAll();
        onUnauthenticated();
        handler.next(err);
      }
    } finally {
      _isRefreshing = false;
    }
  }

  void _drainQueue(DioException err) {
    for (final completer in _queue) {
      completer.completeError(err);
    }
    _queue.clear();
  }
}