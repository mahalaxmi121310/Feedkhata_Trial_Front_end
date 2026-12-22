import 'package:dio/dio.dart';

import '../../../core/network/api_envelope.dart';
import '../domain/auth_repository.dart';
import '../domain/models/app_user.dart';
import '../domain/models/auth_tokens.dart';

class ApiAuthRepository implements AuthRepository {
  ApiAuthRepository(Dio dio) : _api = ApiClient(dio);

  final ApiClient _api;

  @override
  Future<AuthTokens> login({
    required String username,
    required String password,
  }) async {
    final env = await _api.post(
      '/auth/login',
      data: {'username': username, 'password': password},
      options: Options(
        contentType: Headers.formUrlEncodedContentType,
        headers: {
          Headers.contentTypeHeader: Headers.formUrlEncodedContentType,
        },
      ),
    );
    return AuthTokens.fromJson(env.asMap());
  }

  @override
  Future<void> logout({required String refreshToken}) async {
    await _api.post('/auth/logout', data: {'refresh_token': refreshToken});
  }

  @override
  Future<AuthTokens> refresh({required String refreshToken}) async {
    final env = await _api.post(
      '/auth/refresh',
      data: {'refresh_token': refreshToken},
    );
    return AuthTokens.fromJson(env.asMap());
  }

  @override
  Future<AppUser> me() async {
    final env = await _api.get('/me');
    return AppUser.fromJson(env.asMap());
  }
}
