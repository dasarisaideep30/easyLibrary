import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:easylib/domain/providers/borrow_provider.dart';
import 'package:easylib/domain/providers/reservation_provider.dart';
import 'package:easylib/domain/providers/book_provider.dart';
import 'package:easylib/data/models/book.dart';
import 'package:easylib/presentation/user/widgets.dart';

class MyLibraryScreen extends ConsumerWidget {
  final VoidCallback? onBack;
  const MyLibraryScreen({super.key, this.onBack});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reservationsAsync = ref.watch(userReservationsProvider);
    final activeBorrowsAsync = ref.watch(userActiveBorrowsProvider);

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: const Color(0xFF020617),
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
            onPressed: onBack ?? () => Navigator.pop(context),
          ),
          title: Text(
            'Personal Collection',
            style: GoogleFonts.outfit(fontWeight: FontWeight.w900, color: Colors.white, fontSize: 24),
          ),
          bottom: TabBar(
            indicatorColor: const Color(0xFF8B5CF6),
            indicatorWeight: 4,
            labelStyle: GoogleFonts.outfit(fontWeight: FontWeight.w800, fontSize: 16),
            unselectedLabelStyle: GoogleFonts.outfit(fontWeight: FontWeight.w600, fontSize: 16),
            labelColor: const Color(0xFF8B5CF6),
            unselectedLabelColor: Colors.white.withOpacity(0.3),
            dividerColor: Colors.transparent,
            tabs: const [
              Tab(text: 'Readlist'),
              Tab(text: 'Reserved'),
            ],
          ),
        ),
        body: Padding(
          padding: const EdgeInsets.only(top: 24),
          child: TabBarView(
            children: [
              // Active Borrows Tab
              activeBorrowsAsync.when(
                data: (borrows) => borrows.isEmpty
                    ? _EmptyState(message: 'No active borrowings yet.')
                    : ListView.separated(
                        padding: const EdgeInsets.all(24),
                        itemCount: borrows.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 16),
                        itemBuilder: (context, index) {
                          final borrow = borrows[index];
                          return BorrowTile(borrowId: borrow.id, bookId: borrow.bookId, dueDate: borrow.dueDate);
                        },
                      ),
                loading: () => const Center(child: CircularProgressIndicator(color: Color(0xFF8B5CF6))),
                error: (e, s) => Center(child: Text('Error: $e', style: const TextStyle(color: Colors.white))),
              ),
              // Reservations Tab
              reservationsAsync.when(
                data: (reservations) => reservations.isEmpty
                    ? _EmptyState(message: 'Your reserved shelf is empty.')
                    : ListView.separated(
                        padding: const EdgeInsets.all(24),
                        itemCount: reservations.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 16),
                        itemBuilder: (context, index) {
                          final res = reservations[index];
                          return ReservationTile(
                            resId: res.id, 
                            bookId: res.bookId, 
                            expiryDate: res.expiryAt,
                            onCancel: () => _cancelReservation(context, ref, res.id, res.bookId),
                          );
                        },
                      ),
                loading: () => const Center(child: CircularProgressIndicator(color: Color(0xFF8B5CF6))),
                error: (e, s) => Center(child: Text('Error: $e', style: const TextStyle(color: Colors.white))),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _cancelReservation(BuildContext context, WidgetRef ref, String reservationId, String bookId) async {
    try {
      await ref.read(reservationRepositoryProvider).deleteReservation(reservationId);
      final book = await ref.read(bookByIdProvider(bookId).future);
      if (book != null) {
        await ref.read(bookRepositoryProvider).updateBook(book.copyWith(status: BookStatus.available));
      }
      if(context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Reservation cancelled.')));
      }
    } catch (e) {
      if(context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to cancel reservation: $e')));
      }
    }
  }
}

class _EmptyState extends StatelessWidget {
  final String message;
  const _EmptyState({required this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.auto_stories_rounded, size: 60, color: Colors.white.withOpacity(0.1)),
          const SizedBox(height: 16),
          Text(message, style: GoogleFonts.outfit(color: Colors.white.withOpacity(0.3), fontSize: 16)),
        ],
      ),
    );
  }
}
