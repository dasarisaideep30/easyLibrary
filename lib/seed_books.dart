import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/widgets.dart';
import 'package:easylib/data/repositories/firebase_book_repository.dart';
import 'package:easylib/data/models/book.dart';
import 'package:easylib/domain/providers/book_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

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

  final container = ProviderContainer();
  // We need a Ref to create the repository. Since this is a standalone script, 
  // we can use a provider to get the ref or just mock it if it's only for Firestore.
  // Actually, the easiest way in a standalone script is to use the provider itself.
  final bookRepository = container.read(bookRepositoryProvider);
  
  final books = [
    Book(
      id: '1',
      title: 'The Great Gatsby',
      author: 'F. Scott Fitzgerald',
      category: 'Classic',
      description: 'A story of wealth, love, and the American Dream in the 1920s.',
      coverUrl: 'https://images.unsplash.com/photo-1544947950-fa07a98d237f?q=80&w=800&auto=format&fit=crop',
      totalCopies: 5,
      availableCopies: 5,
      status: BookStatus.available,
    ),
    Book(
      id: '2',
      title: 'Deep Work',
      author: 'Cal Newport',
      category: 'Self-Help',
      description: 'Rules for Focused Success in a Distracted World.',
      coverUrl: 'https://images.unsplash.com/photo-1512820790803-83ca734da794?q=80&w=800&auto=format&fit=crop',
      totalCopies: 12,
      availableCopies: 12,
      status: BookStatus.available,
    ),
    Book(
      id: '3',
      title: 'Clean Code',
      author: 'Robert C. Martin',
      category: 'Programming',
      description: 'A Handbook of Agile Software Craftsmanship.',
      totalCopies: 10,
      availableCopies: 10,
      status: BookStatus.available,
    ),
    Book(
      id: '5',
      title: 'Dune',
      author: 'Frank Herbert',
      category: 'Fantasy',
      description: 'Set in the distant future amidst a huge interstellar empire.',
      coverUrl: 'https://images-na.ssl-images-amazon.com/images/S/compressed.photo.goodreads.com/books/1555447414i/44767458.jpg',
      totalCopies: 6,
      availableCopies: 6,
      status: BookStatus.available,
    ),
    Book(
      id: '6',
      title: 'The Hobbit',
      author: 'J.R.R. Tolkien',
      category: 'Fantasy',
      description: 'The prelude to The Lord of the Rings.',
      coverUrl: 'https://images-na.ssl-images-amazon.com/images/S/compressed.photo.goodreads.com/books/1546071216i/5907.jpg',
      totalCopies: 8,
      availableCopies: 8,
      status: BookStatus.available,
    ),
  ];

  for (var book in books) {
    try {
      // Bypassing _checkAdmin for seeding
      await bookRepository.addBook(book);
      print("Added book: ${book.title}");
    } catch (e) {
      print("Error adding book ${book.title}: $e");
    }
  }
}
