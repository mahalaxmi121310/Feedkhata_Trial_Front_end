import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'dart:async';

import '../../../core/errors/app_exception.dart';
import '../../../core/network/session_expiry.dart';
import '../../../core/network/token_storage.dart';
import '../../../core/utils/logger.dart';
import '../domain/models/app_user.dart';
import 'auth_providers.dart';

/// Session controller: restores stored tokens, login, and logout.
class AuthController extends AsyncNotifier<AppUser?> {
  bool _acceptExpiry = false;

  @override
  Future<AppUser?> build() async {
    _acceptExpiry = false;
    final session = ref.read(sessionExpiryProvider);
    session.onExpired = () {
      if (!_acceptExpiry || !ref.mounted) return;
      handleSessionExpired();
    };
    try {
      return await restoreSession();
    } finally {
      _acceptExpiry = true;
    }
  }

  /// Clears the session after refresh fails so the router returns to login.
  void handleSessionExpired() {
    state = const AsyncData(null);
    unawaited(ref.read(tokenStorageProvider).clear());
  }

  TokenStorage get _storage => ref.read(tokenStorageProvider);

  /// Reads secure storage and loads the current user when a token exists.
  Future<AppUser?> restoreSession() async {
    try {
      final hasToken = await _storage.hasToken();
      if (!hasToken) return null;

      final user = await ref.read(authRepositoryProvider).me();
      return user;
    } on AppException catch (e, st) {
      AppLogger.e('Failed to restore session', e, st);
      await _storage.clear();
      return null;
    } catch (e, st) {
      AppLogger.e('Failed to restore session', e, st);
      await _storage.clear();
      return null;
    }
  }

  Future<void> login({
    required String email,
    required String password,
  }) async {
    final repo = ref.read(authRepositoryProvider);
    final tokens = await repo.login(
      username: email.trim(),
      password: password,
    );
    await _storage.saveTokens(
      accessToken: tokens.accessToken,
      refreshToken: tokens.refreshToken,
    );
    final user = await repo.me();
    state = AsyncData(user);
  }

  Future<void> logout() async {
    final refreshToken = await _storage.getRefreshToken();
    try {
      if (refreshToken != null && refreshToken.isNotEmpty) {
        await ref
            .read(authRepositoryProvider)
            .logout(refreshToken: refreshToken);
      }
    } catch (e, st) {
      AppLogger.e('Logout API failed; clearing local session', e, st);
    }
    await _storage.clear();
    state = const AsyncData(null);
  }
}

final authControllerProvider =
    AsyncNotifierProvider<AuthController, AppUser?>(AuthController.new);
