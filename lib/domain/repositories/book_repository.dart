import 'package:easylib/data/models/book.dart';

abstract class BookRepository {
  Stream<List<Book>> getBooks();
  Stream<Book?> getBookById(String id);
  Future<void> addBook(Book book);
  Future<void> updateBook(Book book);
  Future<void> deleteBook(String id);
  Future<List<Book>> searchBooks(String query);
  Future<void> issueBook({
    required String bookId,
    required String userId,
    required int dueDays,
  });
  Future<void> returnIssuedBook({
    required String bookId,
    required String borrowRecordId,
  });
}
