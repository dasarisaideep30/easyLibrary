
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/widgets.dart';
import 'package:library_app/data/repositories/firebase_auth_repository.dart';
import 'package:library_app/data/models/app_user.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: const FirebaseOptions(
      apiKey: "AIzaSyABtfHqraVw4LwQDyT0FGFxtcs1jd0goC0",
      authDomain: "easy-library-9135b.firebaseapp.com",
      projectId: "easy-library-9135b",
      storageBucket: "easy-library-9135b.firebasestorage.app",
      messagingSenderId: "954358771386",
      appId: "1:954358771386:web:09912fa1341d0f64c89c83",
      measurementId: "G-M1FRSSE17D",
    ),
  );

  final authRepository = FirebaseAuthRepository();
  try {
    await authRepository.signUp(
      "santosh@gmail.com",
      "123456",
      "Santosh",
      UserRole.admin,
    );
    print("Admin user created successfully!");
  } catch (e) {
    print("Error creating admin user: $e");
  }
}
