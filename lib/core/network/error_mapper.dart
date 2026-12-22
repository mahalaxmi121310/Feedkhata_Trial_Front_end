import 'package:dio/dio.dart';

import '../errors/app_exception.dart';

/// Maps Dio errors and API error envelopes to [AppException].
///
/// Spec envelope: `{success:false, error:{code,message,details}}`.
/// `error.details` may be a list (`[{field, message, ...}]`) or a map.
abstract final class ErrorMapper {
  static AppException fromDio(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
      case DioExceptionType.connectionError:
        return NetworkException(
          message: error.message ?? 'Connection failed',
        );
      case DioExceptionType.badResponse:
        return fromResponse(error.response);
      case DioExceptionType.cancel:
        return const NetworkException(message: 'Request cancelled');
      case DioExceptionType.badCertificate:
        return const NetworkException(message: 'Invalid certificate');
      case DioExceptionType.unknown:
        return UnknownException(message: error.message ?? 'Unknown error');
    }
  }

  static AppException fromBody(Map<String, dynamic> body, {int statusCode = 400}) {
    return fromResponse(
      Response<dynamic>(
        requestOptions: RequestOptions(),
        statusCode: statusCode,
        data: body,
      ),
    );
  }

  static AppException fromResponse(Response<dynamic>? response) {
    final statusCode = response?.statusCode ?? 0;
    final data = response?.data;
    final body = data is Map ? Map<String, dynamic>.from(data) : null;
    final error = body?['error'];

    if (error is Map) {
      final errorMap = Map<String, dynamic>.from(error);
      final code = errorMap['code'] as String? ?? 'UNKNOWN';
      final message = errorMap['message'] as String? ?? 'Request failed';
      final details = _normalizeDetails(errorMap['details']);

      if (statusCode == 401 || code == 'UNAUTHORIZED') {
        return UnauthorizedException(message: message, details: details);
      }
      if (statusCode == 422 || code == 'VALIDATION_ERROR') {
        return ValidationException(
          message: message,
          code: code,
          details: details,
          fieldErrors: _extractFieldErrors(details),
        );
      }
      return BusinessException(
        message: message,
        code: code,
        details: details,
      );
    }

    if (statusCode == 401) {
      return const UnauthorizedException();
    }
    if (statusCode >= 500) {
      return const NetworkException(message: 'Server error. Try again later.');
    }
    return UnknownException(
      message: 'Request failed with status $statusCode',
      code: statusCode.toString(),
    );
  }

  /// List items become a map. A single item's `field` / `available` stay
  /// readable at the top level for business errors such as insufficient stock.
  static Map<String, dynamic>? _normalizeDetails(Object? raw) {
    if (raw is Map) return Map<String, dynamic>.from(raw);
    if (raw is! List) return null;

    final map = <String, dynamic>{'items': raw};
    final fields = <String, String>{};
    for (final item in raw) {
      if (item is! Map) continue;
      final entry = Map<String, dynamic>.from(item);
      final field = entry['field']?.toString();
      final message = entry['message']?.toString();
      if (field != null) {
        map['field'] = field;
        if (message != null && message.isNotEmpty) {
          fields[_fieldKey(field)] = message;
        }
      }
      for (final key in entry.keys) {
        if (key == 'field' || key == 'message') continue;
        map[key] = entry[key];
      }
    }
    if (fields.isNotEmpty) map['fields'] = fields;
    return map;
  }

  static Map<String, String> _extractFieldErrors(
    Map<String, dynamic>? details,
  ) {
    if (details == null) return {};
    final nested = details['fields'];
    if (nested is Map) return _stringMap(nested);

    final out = <String, String>{};
    for (final entry in details.entries) {
      if (entry.key == 'items' ||
          entry.key == 'field' ||
          entry.key == 'available') {
        continue;
      }
      final message = _message(entry.value);
      if (message != null) out[_fieldKey(entry.key)] = message;
    }
    return out;
  }

  static Map<String, String> _stringMap(Map<dynamic, dynamic> fields) {
    final out = <String, String>{};
    fields.forEach((key, value) {
      final message = _message(value);
      if (message != null) out[_fieldKey(key.toString())] = message;
    });
    return out;
  }

  static String? _message(Object? value) {
    if (value is String && value.isNotEmpty) return value;
    if (value is List && value.isNotEmpty) return value.first.toString();
    if (value is num || value is bool) return value.toString();
    return null;
  }

  /// `body.name` → `name` so form fields match the API locator.
  static String _fieldKey(String field) {
    final parts = field.split('.');
    return parts.isEmpty ? field : parts.last;
  }
}
