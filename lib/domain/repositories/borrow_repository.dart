import 'package:easylib/data/models/borrow_record.dart';

abstract class BorrowRepository {
  Stream<List<BorrowRecord>> getBorrowHistory(String userId);
  Stream<List<BorrowRecord>> getActiveBorrows(String userId);
  Stream<List<BorrowRecord>> getAllBorrowRecords();
  Future<void> borrowBook(BorrowRecord record);
  Future<void> returnBook(String recordId, DateTime returnedAt);
  Future<void> updateBorrowStatus(String id, BorrowStatus status);
  Future<void> deleteBorrowRecord(String id);
}
