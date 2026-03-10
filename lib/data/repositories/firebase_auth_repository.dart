import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:rxdart/rxdart.dart';
import 'package:easylib/domain/repositories/auth_repository.dart';
import '../models/app_user.dart';

class FirebaseAuthRepository implements AuthRepository {
  final firebase_auth.FirebaseAuth _auth = firebase_auth.FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  Stream<AppUser?> get authStateChanges => _auth.authStateChanges().switchMap((user) {
        if (user == null) return Stream.value(null);
        return _firestore.collection('users').doc(user.uid).snapshots().map((doc) {
          if (doc.exists) {
            return AppUser.fromJson(doc.data()!);
          }
          return null;
        });
      });

  @override
  Future<AppUser?> getCurrentUser() async {
    final user = _auth.currentUser;
    if (user == null) return null;

    final doc = await _firestore.collection('users').doc(user.uid).get();
    if (doc.exists) {
      return AppUser.fromJson(doc.data()!);
    }
    return null;
  }

  @override
  Future<AppUser?> signIn(String email, String password) async {
    final credential = await _auth.signInWithEmailAndPassword(email: email, password: password);
    if (credential.user != null) {
      return await getCurrentUser();
    }
    return null;
  }

  @override
  Future<void> signUp(String email, String password, String name, UserRole role) async {
    final credential = await _auth.createUserWithEmailAndPassword(email: email, password: password);
    if (credential.user != null) {
      // Logic for admin role
      final UserRole finalRole = email == 'santosh@gmail.com' ? UserRole.admin : UserRole.user;

      final appUser = AppUser(
        uid: credential.user!.uid,
        email: email,
        name: name,
        role: finalRole,
        createdAt: DateTime.now(),
      );
      await _firestore.collection('users').doc(appUser.uid).set(appUser.toJson());
    }
  }

  @override
  Future<void> signOut() => _auth.signOut();
}
