import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:easylib/domain/providers/auth_provider.dart';
import 'package:easylib/presentation/auth/login_screen.dart';
import 'package:easylib/presentation/auth/register_screen.dart';
import 'package:easylib/presentation/user/user_home_screen.dart';
import 'package:easylib/presentation/user/my_library_screen.dart';
import 'package:easylib/presentation/user/book_details_screen.dart';
import 'package:easylib/presentation/admin/admin_dashboard_screen.dart';
import 'package:easylib/presentation/admin/add_book_screen.dart';
import 'package:easylib/presentation/admin/edit_book_screen.dart';
import 'package:easylib/data/models/book.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);

  return GoRouter(
    initialLocation: '/',
    redirect: (context, state) {
      final user = authState.value;
      final isLoggingIn = state.matchedLocation == '/login' || state.matchedLocation == '/register';

      if (user == null) {
        return isLoggingIn ? null : '/login';
      }

      if (isLoggingIn) {
        return user.role.name == 'admin' ? '/admin' : '/';
      }

      if (state.matchedLocation == '/' && user.role.name == 'admin') {
        return '/admin';
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const UserHomeScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/admin',
        builder: (context, state) => const AdminDashboardScreen(),
        routes: [
          GoRoute(
            path: 'add-book',
            builder: (context, state) => const AddBookScreen(),
          ),
          GoRoute(
            path: 'edit-book',
            builder: (context, state) {
              final book = state.extra as Book;
              return EditBookScreen(book: book);
            },
          ),
        ],
      ),
      GoRoute(
        path: '/my-library',
        builder: (context, state) => const MyLibraryScreen(),
      ),
      GoRoute(
        path: '/user/book/:id',
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return BookDetailsScreen(bookId: id);
        },
      ),
    ],
  );
});
