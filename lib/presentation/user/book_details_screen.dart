import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';
import 'package:easylib/domain/providers/book_provider.dart';
import 'package:easylib/domain/providers/reservation_provider.dart';
import 'package:easylib/data/models/book.dart';
import 'package:easylib/data/models/reservation.dart';
import 'package:easylib/domain/providers/auth_provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:easylib/data/models/favorite.dart';
import 'package:easylib/domain/providers/favorite_provider.dart';

class BookDetailsScreen extends ConsumerWidget {
  final String bookId;
  const BookDetailsScreen({super.key, required this.bookId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookAsync = ref.watch(bookByIdProvider(bookId));
    final currentUser = ref.watch(authStateProvider).value;
    final isFavorite = ref.watch(isFavoriteProvider(currentUser?.uid ?? '', bookId));

    return Scaffold(
      backgroundColor: const Color(0xFF020617),
      body: bookAsync.when(
        data: (book) {
          if (book == null) return const Center(child: Text('Book not found', style: TextStyle(color: Colors.white)));
          
          return Stack(
            children: [
              // Immersive Background Blur
              if (book.coverUrl != null)
                Positioned.fill(
                  child: Image.network(
                    book.coverUrl!, 
                    fit: BoxFit.cover, 
                    opacity: const AlwaysStoppedAnimation(0.15)
                  ),
                ),
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        const Color(0xFF020617).withOpacity(0.8),
                        const Color(0xFF020617)
                      ],
                    ),
                  ),
                ),
              ),
              // Content
              CustomScrollView(
                physics: const BouncingScrollPhysics(),
                slivers: [
                  SliverAppBar(
                    leading: IconButton(
                      icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
                      onPressed: () => context.pop(),
                    ),
                    backgroundColor: Colors.transparent,
                    elevation: 0,
                    actions: [
                      isFavorite.when(
                        data: (isFav) => IconButton(
                          icon: Icon(
                            isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                            color: isFav ? Colors.red : Colors.white,
                          ),
                          onPressed: () => _toggleFavorite(ref, book, currentUser?.uid, isFav),
                        ),
                        loading: () => const IconButton(
                          icon: Icon(Icons.favorite_border_rounded, color: Colors.white),
                          onPressed: null,
                        ),
                        error: (err, stack) => const IconButton(
                          icon: Icon(Icons.favorite_border_rounded, color: Colors.white),
                          onPressed: null,
                        ),
                      ),
                      const SizedBox(width: 8),
                    ],
                  ),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
                      child: Column(
                        children: [
                          // Hero Image with massive depth
                          Hero(
                            tag: book.id,
                            child: Container(
                              height: 480,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(40),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.6), 
                                    blurRadius: 50, 
                                    offset: const Offset(0, 30)
                                  ),
                                ],
                                image: book.coverUrl != null
                                    ? DecorationImage(image: NetworkImage(book.coverUrl!), fit: BoxFit.cover)
                                    : null,
                                color: const Color(0xFF1E293B),
                              ),
                              child: book.coverUrl == null
                                  ? Center(child: Icon(Icons.book_rounded, size: 120, color: Colors.white.withOpacity(0.05)))
                                  : null,
                            ),
                          ),
                          const SizedBox(height: 56),
                          // Text Content
                          Text(
                            book.title,
                            textAlign: TextAlign.center,
                            style: GoogleFonts.outfit(
                              fontSize: 38, 
                              fontWeight: FontWeight.w900, 
                              color: Colors.white,
                              letterSpacing: -1,
                            ).copyWith(inherit: true),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            book.author,
                            style: GoogleFonts.outfit(
                              fontSize: 20, 
                              color: Colors.white.withOpacity(0.5),
                              fontWeight: FontWeight.w600,
                            ).copyWith(inherit: true),
                          ),
                          const SizedBox(height: 40),
                          // Stats Bar
                          Container(
                            padding: const EdgeInsets.all(28),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.03),
                              borderRadius: BorderRadius.circular(32),
                              border: Border.all(color: Colors.white.withOpacity(0.08)),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: [
                                 _StatItem(label: 'Copies', value: book.totalCopies.toString()),
                                _StatDivider(),
                                _StatItem(label: 'Category', value: book.category),
                                _StatDivider(),
                                _StatItem(label: 'Stock', value: '${book.availableCopies}'),
                              ],
                            ),
                          ),
                          const SizedBox(height: 48),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              'Synopsis',
                              style: GoogleFonts.outfit(
                                fontSize: 24, 
                                fontWeight: FontWeight.w800, 
                                color: Colors.white
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            book.description,
                            textAlign: TextAlign.justify,
                            style: GoogleFonts.outfit(
                              fontSize: 16, 
                              color: Colors.white.withOpacity(0.6), 
                              height: 1.8,
                              letterSpacing: 0.2,
                            ),
                          ),
                          const SizedBox(height: 160),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              // Floating Action Button
              Positioned(
                bottom: 40,
                left: 40,
                right: 40,
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(28),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF8B5CF6).withOpacity(0.3),
                        blurRadius: 30,
                        offset: const Offset(0, 15),
                      ),
                    ],
                  ),
                  child: ElevatedButton(
                    onPressed: book.status == BookStatus.available
                        ? () => _reserveBook(context, ref, book, currentUser?.uid)
                        : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF8B5CF6),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 24),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                    ),
                    child: Text(
                      book.status == BookStatus.available ? 'Unlock This Story' : 'Reserved',
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, letterSpacing: 0.5),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator(color: Color(0xFF8B5CF6))),
        error: (err, stack) => Center(child: Text('Error: $err', style: const TextStyle(color: Colors.white))),
      ),
    );
  }

  Future<void> _toggleFavorite(WidgetRef ref, Book book, String? userId, bool isCurrentlyFavorite) async {
    if (userId == null) return;

    final favoriteRepository = ref.read(favoriteRepositoryProvider);
    const uuid = Uuid();

    if (isCurrentlyFavorite) {
      await favoriteRepository.removeFavoriteByBookId(userId, book.id);
    } else {
      final favorite = Favorite(
        id: uuid.v4(),
        userId: userId,
        bookId: book.id,
        createdAt: DateTime.now(),
      );
      await favoriteRepository.addFavorite(favorite);
    }
  }

  Future<void> _reserveBook(BuildContext context, WidgetRef ref, Book book, String? userId) async {
    if (userId == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please log in to reserve books.')));
      return;
    }

    const uuid = Uuid();
    final reservation = Reservation(
      id: uuid.v4(),
      bookId: book.id,
      userId: userId,
      reservedAt: DateTime.now(),
      status: ReservationStatus.active,
      expiryAt: DateTime.now().add(const Duration(days: 3)),
    );

    try {
      await ref.read(reservationRepositoryProvider).createReservation(reservation);
      await ref.read(bookRepositoryProvider).updateBook(book.copyWith(status: BookStatus.reserved));
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Book reserved successfully!')));
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to reserve: $e')));
      }
    }
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final String value;
  const _StatItem({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value, 
          style: GoogleFonts.outfit(
            fontWeight: FontWeight.w800, 
            fontSize: 20, 
            color: Colors.white
          )
        ),
        const SizedBox(height: 6),
        Text(
          label.toUpperCase(), 
          style: GoogleFonts.outfit(
            fontSize: 10, 
            fontWeight: FontWeight.w900,
            color: Colors.white.withOpacity(0.3),
            letterSpacing: 2,
          )
        ),
      ],
    );
  }
}

class _StatDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 30,
      color: Colors.white.withOpacity(0.1),
    );
  }
}
