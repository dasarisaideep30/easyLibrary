import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:easylib/data/models/borrow_record.dart';
import 'package:easylib/data/repositories/firebase_borrow_repository.dart';
import 'package:easylib/domain/repositories/borrow_repository.dart';
import 'auth_provider.dart';

part 'borrow_provider.g.dart';

@riverpod
BorrowRepository borrowRepository(Ref ref) {
  return FirebaseBorrowRepository();
}

@riverpod
Stream<List<BorrowRecord>> userBorrowHistory(Ref ref) {
  final user = ref.watch(authStateProvider).value;
  if (user == null) return Stream.value([]);
  return ref.watch(borrowRepositoryProvider).getBorrowHistory(user.uid);
}

@riverpod
Stream<List<BorrowRecord>> userActiveBorrows(Ref ref) {
  final user = ref.watch(authStateProvider).value;
  if (user == null) return Stream.value([]);
  return ref.watch(borrowRepositoryProvider).getActiveBorrows(user.uid);
}

@riverpod
Stream<List<BorrowRecord>> allBorrowRecords(Ref ref) {
  return ref.watch(borrowRepositoryProvider).getAllBorrowRecords();
}
