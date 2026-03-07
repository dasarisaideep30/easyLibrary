import '../../data/models/book.dart';

abstract class BookRepository {
  Stream<List<Book>> getBooks();
  Stream<Book?> getBookById(String id);
  Future<void> addBook(Book book);
  Future<void> updateBook(Book book);
  Future<void> deleteBook(String id);
  Future<List<Book>> searchBooks(String query);
}
