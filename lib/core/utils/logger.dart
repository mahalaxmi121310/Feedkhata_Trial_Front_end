import 'package:flutter/foundation.dart';

/// Simple debug logger. No-op in release builds.
abstract final class AppLogger {
  static void d(String message, [Object? error, StackTrace? stackTrace]) {
    if (!kDebugMode) return;
    debugPrint('[Feedkhata] $message');
    if (error != null) debugPrint('  error: $error');
    if (stackTrace != null) debugPrint('  $stackTrace');
  }

  static void e(String message, [Object? error, StackTrace? stackTrace]) {
    if (!kDebugMode) return;
    debugPrint('[Feedkhata][ERROR] $message');
    if (error != null) debugPrint('  error: $error');
    if (stackTrace != null) debugPrint('  $stackTrace');
  }
}
