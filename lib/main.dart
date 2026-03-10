import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:easylib/core/theme/app_theme.dart';
import 'package:easylib/presentation/routes/app_router.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  if (kIsWeb) {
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
  } else {
    await Firebase.initializeApp();
  }
  
  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      title: 'Library Management System',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      routerConfig: router,
    );
  }
}
