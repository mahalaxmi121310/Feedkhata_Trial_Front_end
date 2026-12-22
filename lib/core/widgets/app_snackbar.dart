import 'package:flutter/material.dart';

import '../constants/app_strings.dart';
import '../errors/app_exception.dart';
import '../theme/app_colors.dart';

abstract final class AppSnackbar {
  static void success(
    BuildContext context,
    String message, {
    Duration duration = const Duration(milliseconds: 2200),
  }) {
    _show(
      context,
      message: message,
      backgroundColor: AppColors.success,
      duration: duration,
    );
  }

  static void error(
    BuildContext context,
    String message, {
    Duration duration = const Duration(seconds: 4),
  }) {
    _show(
      context,
      message: message,
      backgroundColor: AppColors.error,
      duration: duration,
    );
  }

  /// Maps [AppException] codes to friendly copy, then shows an error snackbar.
  static void showErrorFromException(
    BuildContext context,
    AppException exception,
  ) {
    error(context, messageFromException(exception));
  }

  static String messageFromException(AppException exception) {
    final code = exception.code;
    if (code != null) {
      final mapped = switch (code) {
        BusinessException.insufficientStock => AppStrings.insufficientStock,
        BusinessException.batchAlreadySold => AppStrings.batchAlreadySold,
        BusinessException.creditRequiresCustomer =>
          AppStrings.creditRequiresCustomer,
        BusinessException.paymentExceedsDue => AppStrings.paymentExceedsDue,
        BusinessException.cannotDeleteNonzeroBalance =>
          AppStrings.cannotDeleteNonzeroBalance,
        BusinessException.validationError => AppStrings.validationError,
        'UNAUTHORIZED' => AppStrings.unauthorizedError,
        _ => null,
      };
      if (mapped != null) return mapped;
    }

    return switch (exception) {
      NetworkException() => AppStrings.networkError,
      UnauthorizedException() => AppStrings.unauthorizedError,
      ValidationException() => AppStrings.validationError,
      UnknownException() => AppStrings.unknownError,
      BusinessException() => exception.message,
    };
  }

  static OverlayEntry? _current;

  /// Custom toast pinned above the bottom nav (prototype `.toast`).
  static void _show(
    BuildContext context, {
    required String message,
    required Color backgroundColor,
    required Duration duration,
  }) {
    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    if (overlay == null) return;
    final isError = backgroundColor == AppColors.error;

    _current?.remove();
    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (context) => _Toast(
        message: message,
        isError: isError,
        duration: duration,
        onDone: () {
          if (_current == entry) _current = null;
          if (entry.mounted) entry.remove();
        },
      ),
    );
    _current = entry;
    overlay.insert(entry);
  }
}

class _Toast extends StatefulWidget {
  const _Toast({
    required this.message,
    required this.isError,
    required this.duration,
    required this.onDone,
  });

  final String message;
  final bool isError;
  final Duration duration;
  final VoidCallback onDone;

  @override
  State<_Toast> createState() => _ToastState();
}

class _ToastState extends State<_Toast> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 260),
  );

  @override
  void initState() {
    super.initState();
    _c.forward();
    Future<void>.delayed(widget.duration, () async {
      if (!mounted) return;
      await _c.reverse();
      widget.onDone();
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final dark = AppColors.isDark(context);
    final bg = dark ? AppColors.textDark : AppColors.textLight;
    final fg = dark ? AppColors.surfaceDark : AppColors.surface;
    final bottom = media.viewInsets.bottom > 0
        ? media.viewInsets.bottom + 16
        : media.viewPadding.bottom + 80;
    final t = CurvedAnimation(parent: _c, curve: Curves.easeOutCubic);

    return Positioned(
      left: 16,
      right: 16,
      bottom: bottom,
      child: FadeTransition(
        opacity: t,
        child: SlideTransition(
          position: Tween(
            begin: const Offset(0, 0.4),
            end: Offset.zero,
          ).animate(t),
          child: Semantics(
            liveRegion: true,
            child: Material(
              color: bg,
              elevation: 6,
              shadowColor: const Color(0x55000000),
              borderRadius: BorderRadius.circular(14),
              child: InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () async {
                  await _c.reverse();
                  widget.onDone();
                },
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      if (widget.isError) ...[
                        const Text('⚠️', style: TextStyle(fontSize: 16)),
                        const SizedBox(width: 10),
                      ],
                      Expanded(
                        child: Text(
                          widget.message,
                          style: TextStyle(
                            color: fg,
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
