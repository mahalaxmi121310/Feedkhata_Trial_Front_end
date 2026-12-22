import 'package:equatable/equatable.dart';

import '../constants/app_strings.dart';

/// Base exception for all app-level errors.
sealed class AppException extends Equatable implements Exception {
  const AppException({
    required this.message,
    this.code,
    this.details,
  });

  final String message;
  final String? code;
  final Map<String, dynamic>? details;

  /// Friendly message for UI display.
  String get userMessage => message;

  @override
  List<Object?> get props => [message, code, details];

  @override
  String toString() => '$runtimeType(code: $code, message: $message)';
}

class NetworkException extends AppException {
  const NetworkException({
    super.message = AppStrings.networkError,
    super.code,
    super.details,
  });
}

class UnauthorizedException extends AppException {
  const UnauthorizedException({
    super.message = AppStrings.unauthorizedError,
    super.code = 'UNAUTHORIZED',
    super.details,
  });
}

class ValidationException extends AppException {
  const ValidationException({
    super.message = AppStrings.validationError,
    super.code = 'VALIDATION_ERROR',
    super.details,
    this.fieldErrors = const {},
  });

  final Map<String, String> fieldErrors;

  @override
  List<Object?> get props => [...super.props, fieldErrors];
}

class BusinessException extends AppException {
  const BusinessException({
    required super.message,
    required String code,
    super.details,
  }) : super(code: code);

  /// Known business error codes from the API spec.
  static const insufficientStock = 'INSUFFICIENT_STOCK';
  static const batchAlreadySold = 'BATCH_ALREADY_SOLD';
  static const creditRequiresCustomer = 'CREDIT_REQUIRES_CUSTOMER';
  static const paymentExceedsDue = 'PAYMENT_EXCEEDS_DUE';
  static const cannotDeleteNonzeroBalance = 'CANNOT_DELETE_NONZERO_BALANCE';
  static const validationError = 'VALIDATION_ERROR';
}

class UnknownException extends AppException {
  const UnknownException({
    super.message = AppStrings.unknownError,
    super.code,
    super.details,
  });
}
