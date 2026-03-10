import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:easylib/domain/providers/auth_provider.dart';
import 'package:easylib/domain/repositories/book_repository.dart';
import '../models/book.dart';
import '../models/borrow_record.dart';
import '../models/app_user.dart';
import 'package:easylib/core/constants.dart';

class FirebaseBookRepository implements BookRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final Ref _ref;

  FirebaseBookRepository(this._ref);

  @override
  Stream<List<Book>> getBooks() {
    return _firestore.collection('books').snapshots().map((snapshot) {
      return snapshot.docs.map((doc) => Book.fromJson(doc.data())).toList();
    });
  }

  @override
  Stream<Book?> getBookById(String id) {
    return _firestore.collection('books').doc(id).snapshots().map((doc) {
      if (doc.exists) {
        return Book.fromJson(doc.data()!);
      }
      return null;
    });
  }

  @override
  Future<void> addBook(Book book) async {
    await _checkAdmin();
    return _firestore.collection('books').doc(book.id).set(book.toJson());
  }

  @override
  Future<void> updateBook(Book book) async {
    await _checkAdmin();
    return _firestore.collection('books').doc(book.id).update(book.toJson());
  }

  @override
  Future<void> deleteBook(String id) async {
    await _checkAdmin();
    return _firestore.collection('books').doc(id).delete();
  }

  @override
  Future<void> issueBook({
    required String bookId,
    required String userId,
    required int dueDays,
  }) async {
    final bookRef = _firestore.collection('books').doc(bookId);
    final borrowRef = _firestore.collection('borrow_records').doc(
      DateTime.now().millisecondsSinceEpoch.toString(),
    );

    await _firestore.runTransaction((transaction) async {
      final bookSnap = await transaction.get(bookRef);
      if (!bookSnap.exists) throw Exception('Book not found.');

      final book = Book.fromJson(bookSnap.data()!);
      if (book.availableCopies <= 0) throw Exception('No copies available.');

      final newAvailable = book.availableCopies - 1;
      final newStatus = newAvailable == 0 ? BookStatus.borrowed : BookStatus.available;

      transaction.update(bookRef, {
        'availableCopies': newAvailable,
        'status': newStatus.name,
      });

      final now = DateTime.now();
      final record = BorrowRecord(
        id: borrowRef.id,
        bookId: bookId,
        userId: userId,
        borrowedAt: now,
        dueDate: now.add(Duration(days: dueDays)),
        status: BorrowStatus.borrowed,
      );
      transaction.set(borrowRef, record.toJson());
    });
  }

  @override
  Future<void> returnIssuedBook({
    required String bookId,
    required String borrowRecordId,
  }) async {
    final bookRef = _firestore.collection('books').doc(bookId);
    final borrowRef = _firestore.collection('borrow_records').doc(borrowRecordId);

    await _firestore.runTransaction((transaction) async {
      final bookSnap = await transaction.get(bookRef);
      if (!bookSnap.exists) throw Exception('Book not found.');

      final borrowSnap = await transaction.get(borrowRef);
      if (!borrowSnap.exists) throw Exception('Borrow record not found.');

      final book = Book.fromJson(bookSnap.data()!);
      final borrowRecord = BorrowRecord.fromJson(borrowSnap.data()!);
      
      final newAvailable = book.availableCopies + 1;
      final now = DateTime.now();
      
      double fineAmount = 0.0;
      if (now.isAfter(borrowRecord.dueDate)) {
        final delayInDays = now.difference(borrowRecord.dueDate).inDays;
        if (delayInDays > 0) {
          fineAmount = delayInDays * AppConstants.dailyFineAmount;
        }
      }

      transaction.update(bookRef, {
        'availableCopies': newAvailable,
        'status': BookStatus.available.name,
      });

      transaction.update(borrowRef, {
        'returnedAt': Timestamp.fromDate(now),
        'status': BorrowStatus.returned.name,
        'fineAmount': fineAmount,
      });
    });
  }

  @override
  Future<List<Book>> searchBooks(String query) async {
    final snapshot = await _firestore.collection('books')
        .where('title', isGreaterThanOrEqualTo: query)
        .where('title', isLessThanOrEqualTo: '$query\uf8ff')
        .get();
    return snapshot.docs.map((doc) => Book.fromJson(doc.data())).toList();
  }

  Future<void> _checkAdmin() async {
    final user = await _ref.read(currentUserProvider.future);
    if (user?.role != UserRole.admin) {
      throw Exception('You do not have permission to perform this action.');
    }
  }
}
