import 'package:dio/dio.dart';

import '../../../core/network/api_envelope.dart';
import '../domain/book_repository.dart';
import '../domain/models/book_summary.dart';
import '../domain/models/credit_book_item.dart';

class ApiBookRepository implements BookRepository {
  ApiBookRepository(Dio dio) : _api = ApiClient(dio);

  final ApiClient _api;

  @override
  Future<BookSummary> cashBook({DateTime? from, DateTime? to}) {
    return _book('/books/cash', from: from, to: to);
  }

  @override
  Future<BookSummary> upiBook({DateTime? from, DateTime? to}) {
    return _book('/books/upi', from: from, to: to);
  }

  @override
  Future<List<CreditBookItem>> creditBook() async {
    final env = await _api.get('/books/credit');
    return env.asList().map(CreditBookItem.fromJson).toList();
  }

  Future<BookSummary> _book(
    String path, {
    DateTime? from,
    DateTime? to,
  }) async {
    final env = await _api.get(path, query: apiQuery({'from': from, 'to': to}));
    return BookSummary.fromJson(env.asMap());
  }
}
