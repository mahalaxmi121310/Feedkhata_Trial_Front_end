import 'models/app_user.dart';
import 'models/auth_tokens.dart';

abstract class AuthRepository {
  Future<AuthTokens> login({
    required String username,
    required String password,
  });

  Future<void> logout({required String refreshToken});

  Future<AuthTokens> refresh({required String refreshToken});

  Future<AppUser> me();
}
