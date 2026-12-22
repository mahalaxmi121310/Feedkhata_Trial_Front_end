import 'package:dio/dio.dart';

import '../errors/app_exception.dart';
import '../utils/date_formatter.dart';
import '../utils/number_utils.dart';
import 'error_mapper.dart';

/// `{success, data, meta}` body. [meta.total] is the paging total.
class ApiEnvelope {
  const ApiEnvelope({required this.data, required this.meta});

  final Object? data;
  final Map<String, dynamic> meta;

  factory ApiEnvelope.parse(Object? body) {
    if (body is Map) {
      final map = Map<String, dynamic>.from(body);
      if (map.containsKey('data') || map.containsKey('success')) {
        if (map['success'] == false) {
          throw ErrorMapper.fromBody(map);
        }
        final metaRaw = map['meta'];
        return ApiEnvelope(
          data: map['data'],
          meta: metaRaw is Map
              ? Map<String, dynamic>.from(metaRaw)
              : const {},
        );
      }
    }
    return ApiEnvelope(data: body, meta: const {});
  }

  Map<String, dynamic> asMap() {
    if (data is Map) return Map<String, dynamic>.from(data as Map);
    throw const FormatException('Expected JSON object');
  }

  /// List responses, or a bare list wrapped as `{items: ...}` for report models.
  Map<String, dynamic> asObjectOrItems() {
    if (data is List) return {'items': data};
    if (data is Map) return Map<String, dynamic>.from(data as Map);
    return {};
  }

  List<Map<String, dynamic>> asList() {
    if (data is! List) return const [];
    return [
      for (final item in data as List)
        if (item is Map) Map<String, dynamic>.from(item),
    ];
  }

  int pageOf(int fallback) =>
      (meta['page'] as num?)?.toInt() ?? fallback;

  int limitOf(int fallback) =>
      (meta['limit'] as num?)?.toInt() ?? fallback;

  int totalOf(int itemCount) =>
      meta.containsKey('total') ? NumberUtils.readInt(meta['total']) : itemCount;

  double? get totalAmount => NumberUtils.readDoubleOrNull(meta['total_amount']);
}

/// Drops nulls and formats [DateTime] query values as `yyyy-MM-dd`.
Map<String, dynamic> apiQuery(Map<String, Object?> source) {
  final out = <String, dynamic>{};
  source.forEach((key, value) {
    if (value == null) return;
    out[key] = value is DateTime ? DateFormatter.toApi(value) : value;
  });
  return out;
}

/// Dio calls that unwrap the envelope and throw [AppException].
class ApiClient {
  ApiClient(this._dio);

  final Dio _dio;

  Future<ApiEnvelope> get(
    String path, {
    Map<String, dynamic>? query,
  }) {
    return _guard(() async {
      final response = await _dio.get<dynamic>(
        path,
        queryParameters: query,
      );
      return ApiEnvelope.parse(response.data);
    });
  }

  Future<ApiEnvelope> post(
    String path, {
    Object? data,
    Options? options,
    String? idempotencyKey,
  }) {
    return _send(
      (merged) => _dio.post<dynamic>(path, data: data, options: merged),
      options: options,
      idempotencyKey: idempotencyKey,
    );
  }

  Future<ApiEnvelope> put(
    String path, {
    Object? data,
  }) {
    return _send((merged) => _dio.put<dynamic>(path, data: data, options: merged));
  }

  Future<ApiEnvelope> patch(
    String path, {
    Object? data,
  }) {
    return _send(
      (merged) => _dio.patch<dynamic>(path, data: data, options: merged),
    );
  }

  Future<ApiEnvelope> delete(String path) {
    return _send((merged) => _dio.delete<dynamic>(path, options: merged));
  }

  Future<ApiEnvelope> _send(
    Future<Response<dynamic>> Function(Options? options) send, {
    Options? options,
    String? idempotencyKey,
  }) {
    return _guard(() async {
      final response = await send(_withIdempotency(options, idempotencyKey));
      return ApiEnvelope.parse(response.data);
    });
  }

  Options? _withIdempotency(Options? options, String? idempotencyKey) {
    if (idempotencyKey == null || idempotencyKey.isEmpty) return options;
    final headers = <String, dynamic>{
      ...?options?.headers,
      'Idempotency-Key': idempotencyKey,
    };
    if (options == null) return Options(headers: headers);
    return options.copyWith(headers: headers);
  }

  Future<T> _guard<T>(Future<T> Function() run) async {
    try {
      return await run();
    } on AppException {
      rethrow;
    } on DioException catch (error) {
      throw ErrorMapper.fromDio(error);
    } on FormatException catch (error) {
      throw UnknownException(message: error.message);
    }
  }
}
