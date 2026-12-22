import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config/app_config.dart';
import '../errors/app_exception.dart';
import '../utils/logger.dart';
import 'api_envelope.dart';
import 'error_mapper.dart';
import 'session_expiry.dart';
import 'token_storage.dart';

/// Provides a configured [Dio] instance with auth + logging interceptors.
final dioProvider = Provider<Dio>((ref) {
  final tokenStorage = ref.watch(tokenStorageProvider);
  final session = ref.watch(sessionExpiryProvider);
  final refresher = _TokenRefresher(AppConfig.baseUrl, tokenStorage);

  final dio = Dio(
    BaseOptions(
      baseUrl: AppConfig.baseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 30),
      sendTimeout: const Duration(seconds: 30),
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
    ),
  );

  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = await tokenStorage.getAccessToken();
        if (token != null && token.isNotEmpty) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        handler.next(options);
      },
      onError: (error, handler) async {
        final options = error.requestOptions;
        final shouldRefresh = error.response?.statusCode == 401 &&
            options.extra['retried'] != true &&
            !_isAuthEndpoint(options);
        if (!shouldRefresh) {
          handler.next(error);
          return;
        }

        final access = await refresher.refresh();
        if (access == null || access.isEmpty) {
          await tokenStorage.clear();
          session.onExpired?.call();
          handler.next(error);
          return;
        }

        options.extra['retried'] = true;
        options.headers['Authorization'] = 'Bearer $access';
        try {
          final response = await dio.fetch<dynamic>(options);
          handler.resolve(response);
        } on DioException catch (retryError) {
          if (retryError.response?.statusCode == 401) {
            await tokenStorage.clear();
            session.onExpired?.call();
          }
          handler.next(retryError);
        }
      },
    ),
  );

  if (kDebugMode) {
    dio.interceptors.add(
      LogInterceptor(
        requestBody: true,
        responseBody: true,
        logPrint: (obj) => AppLogger.d(obj.toString()),
      ),
    );
  }

  return dio;
});

bool _isAuthEndpoint(RequestOptions options) {
  final path = options.uri.path;
  return path.endsWith('/auth/login') ||
      path.endsWith('/auth/refresh') ||
      path.endsWith('/auth/logout');
}

/// One in-flight refresh shared by concurrent 401s. Uses a bare [Dio]
/// so the refresh call does not re-enter the auth interceptor.
class _TokenRefresher {
  _TokenRefresher(this._baseUrl, this._storage);

  final String _baseUrl;
  final TokenStorage _storage;
  Future<String?>? _inFlight;

  Future<String?> refresh() {
    return _inFlight ??= _refresh().whenComplete(() => _inFlight = null);
  }

  Future<String?> _refresh() async {
    final refreshToken = await _storage.getRefreshToken();
    if (refreshToken == null || refreshToken.isEmpty) return null;

    final dio = Dio(
      BaseOptions(
        baseUrl: _baseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 30),
        headers: const {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      ),
    );
    try {
      final response = await dio.post<dynamic>(
        '/auth/refresh',
        data: {'refresh_token': refreshToken},
      );
      final data = ApiEnvelope.parse(response.data).asMap();
      final access = data['access_token'] as String?;
      final refresh = data['refresh_token'] as String?;
      if (access == null || access.isEmpty) return null;
      await _storage.saveTokens(accessToken: access, refreshToken: refresh);
      return access;
    } catch (error, stack) {
      AppLogger.e('Token refresh failed', error, stack);
      return null;
    }
  }
}

/// Maps a caught [DioException] (or any error) to [AppException].
AppException mapToAppException(Object error) {
  if (error is AppException) return error;
  if (error is DioException) return ErrorMapper.fromDio(error);
  return UnknownException(message: error.toString());
}
