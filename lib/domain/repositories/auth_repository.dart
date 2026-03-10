import 'package:easylib/data/models/app_user.dart';

abstract class AuthRepository {
  Stream<AppUser?> get authStateChanges;
  Future<AppUser?> signIn(String email, String password);
  Future<void> signUp(String email, String password, String name, UserRole role);
  Future<void> signOut();
  Future<AppUser?> getCurrentUser();
}
