import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:easylib/data/models/app_user.dart';
import 'package:easylib/data/repositories/firebase_auth_repository.dart';
import 'package:easylib/domain/repositories/auth_repository.dart';

part 'auth_provider.g.dart';

@riverpod
AuthRepository authRepository(Ref ref) {
  return FirebaseAuthRepository();
}

@riverpod
Stream<AppUser?> authState(Ref ref) {
  return ref.watch(authRepositoryProvider).authStateChanges;
}

@riverpod
Future<AppUser?> currentUser(Ref ref) {
  return ref.watch(authRepositoryProvider).getCurrentUser();
}
