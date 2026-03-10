import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:easylib/domain/repositories/borrow_repository.dart';
import '../models/borrow_record.dart';

class FirebaseBorrowRepository implements BorrowRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  Stream<List<BorrowRecord>> getBorrowHistory(String userId) {
    return _firestore.collection('borrow_records')
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => BorrowRecord.fromJson(doc.data())).toList());
  }

  @override
  Stream<List<BorrowRecord>> getActiveBorrows(String userId) {
    return _firestore.collection('borrow_records')
        .where('userId', isEqualTo: userId)
        .where('status', isEqualTo: BorrowStatus.borrowed.name)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => BorrowRecord.fromJson(doc.data())).toList());
  }

  @override
  Stream<List<BorrowRecord>> getAllBorrowRecords() {
    return _firestore.collection('borrow_records')
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => BorrowRecord.fromJson(doc.data())).toList());
  }

  @override
  Future<void> borrowBook(BorrowRecord record) {
    // Note: In a real app, this should be a transaction updating book availability too.
    return _firestore.collection('borrow_records').doc(record.id).set(record.toJson());
  }

  @override
  Future<void> returnBook(String recordId, DateTime returnedAt) {
    return _firestore.collection('borrow_records').doc(recordId).update({
      'returnedAt': Timestamp.fromDate(returnedAt),
      'status': BorrowStatus.returned.name,
    });
  }

  @override
  Future<void> updateBorrowStatus(String id, BorrowStatus status) {
    return _firestore.collection('borrow_records').doc(id).update({'status': status.name});
  }

  @override
  Future<void> deleteBorrowRecord(String id) {
    return _firestore.collection('borrow_records').doc(id).delete();
  }
}
