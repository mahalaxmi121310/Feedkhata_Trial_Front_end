import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/error_state.dart';
import '../../../../core/widgets/loading_view.dart';

class ReportAsyncBody<T> extends StatelessWidget {
  const ReportAsyncBody({
    super.key,
    required this.asyncValue,
    required this.onRetry,
    required this.builder,
  });

  final AsyncValue<T> asyncValue;
  final VoidCallback onRetry;
  final Widget Function(T data) builder;

  @override
  Widget build(BuildContext context) {
    return asyncValue.when(
      loading: () => const LoadingView(),
      error: (error, _) {
        final message = error is AppException
            ? AppSnackbar.messageFromException(error)
            : AppStrings.somethingWentWrong;
        return ErrorState(message: message, onRetry: onRetry);
      },
      data: builder,
    );
  }
}
