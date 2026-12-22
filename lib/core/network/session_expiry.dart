import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Set by the auth controller so a failed token refresh can return to login.
class SessionExpiry {
  void Function()? onExpired;
}

final sessionExpiryProvider = Provider<SessionExpiry>((ref) => SessionExpiry());
