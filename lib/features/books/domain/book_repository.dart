import 'models/book_summary.dart';
import 'models/credit_book_item.dart';

abstract class BookRepository {
  Future<BookSummary> cashBook({DateTime? from, DateTime? to});

  Future<BookSummary> upiBook({DateTime? from, DateTime? to});

  Future<List<CreditBookItem>> creditBook();
}
