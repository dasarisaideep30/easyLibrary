import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:easylib/data/models/book.dart';
import 'package:easylib/data/repositories/firebase_book_repository.dart';
import 'package:easylib/domain/repositories/book_repository.dart';

part 'book_provider.g.dart';

@riverpod
BookRepository bookRepository(Ref ref) {
  return FirebaseBookRepository(ref);
}

@riverpod
Stream<List<Book>> books(Ref ref) {
  return ref.watch(bookRepositoryProvider).getBooks();
}

@riverpod
Stream<Book?> bookById(Ref ref, String id) {
  return ref.watch(bookRepositoryProvider).getBookById(id);
}
