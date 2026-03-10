import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:easylib/data/models/book.dart';
import 'package:easylib/domain/providers/book_provider.dart';
import 'package:easylib/domain/providers/borrow_provider.dart';

import 'package:easylib/core/constants.dart';

class BorrowTile extends ConsumerWidget {
  final String borrowId;
  final String bookId;
  final DateTime dueDate;
  const BorrowTile({super.key, required this.borrowId, required this.bookId, required this.dueDate});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookAsync = ref.watch(bookByIdProvider(bookId));
    final isOverdue = DateTime.now().isAfter(dueDate);
    double pendingFine = 0.0;
    if (isOverdue) {
      final days = DateTime.now().difference(dueDate).inDays;
      if (days > 0) {
        pendingFine = days * AppConstants.dailyFineAmount;
      }
    }

    return bookAsync.when(
      data: (book) => ListTile(
        title: Text(book?.title ?? 'Loading...', style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.w600)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Due: ${dueDate.toLocal().toString().split(' ')[0]}', style: GoogleFonts.outfit(color: Colors.white.withOpacity(0.5))),
            if (pendingFine > 0)
              Text('Pending Fine: \$${pendingFine.toStringAsFixed(2)}', style: GoogleFonts.outfit(color: Colors.redAccent, fontWeight: FontWeight.bold)),
          ],
        ),
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: book?.coverUrl != null 
            ? Image.network(book!.coverUrl!, width: 40, height: 40, fit: BoxFit.cover)
            : Container(width: 40, height: 40, color: Colors.grey.withOpacity(0.1), child: const Icon(Icons.book_rounded, size: 20, color: Colors.white24)),
        ),
        trailing: ElevatedButton(
          onPressed: () => _returnBook(context, ref, book!, borrowId),
          child: const Text('Return'),
          style: ElevatedButton.styleFrom(
            backgroundColor: isOverdue ? Colors.red.withOpacity(0.2) : const Color(0xFF8B5CF6).withOpacity(0.2),
            foregroundColor: isOverdue ? Colors.red : const Color(0xFF8B5CF6),
          ),
        ),
      ),
      loading: () => const ListTile(title: LinearProgressIndicator()),
      error: (e, s) => ListTile(title: Text('Error loading book')),
    );
  }

  Future<void> _returnBook(BuildContext context, WidgetRef ref, Book book, String borrowId) async {
    try {
      await ref.read(bookRepositoryProvider).returnIssuedBook(
        bookId: book.id,
        borrowRecordId: borrowId,
      );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Book returned successfully!')));
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to return book: $e')));
      }
    }
  }
}

class ReservationTile extends ConsumerWidget {
  final String resId;
  final String bookId;
  final DateTime expiryDate;
  final VoidCallback onCancel;
  const ReservationTile({super.key, required this.resId, required this.bookId, required this.expiryDate, required this.onCancel});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookAsync = ref.watch(bookByIdProvider(bookId));
    return bookAsync.when(
      data: (book) => ListTile(
         title: Text(book?.title ?? 'Loading...', style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.w600)),
        subtitle: Text('Expires: ${expiryDate.toLocal().toString().split(' ')[0]}', style: GoogleFonts.outfit(color: Colors.white.withOpacity(0.5))),
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: book?.coverUrl != null 
            ? Image.network(book!.coverUrl!, width: 40, height: 40, fit: BoxFit.cover)
            : Container(width: 40, height: 40, color: Colors.grey.withOpacity(0.1), child: const Icon(Icons.book_rounded, size: 20, color: Colors.white24)),
        ),
        trailing: ElevatedButton(
          onPressed: onCancel,
          child: const Text('Cancel'),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.red.withOpacity(0.2),
            foregroundColor: Colors.red,
          ),
        ),
      ),
      loading: () => const ListTile(title: LinearProgressIndicator()),
      error: (e, s) => ListTile(title: Text('Error loading book')),
    );
  }
}
