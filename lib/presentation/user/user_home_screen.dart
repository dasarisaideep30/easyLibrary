import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:easylib/data/models/app_user.dart';
import 'package:easylib/data/models/book.dart';
import 'package:easylib/domain/providers/auth_provider.dart';
import 'package:easylib/domain/providers/book_provider.dart';
import 'package:easylib/domain/providers/borrow_provider.dart';
import 'package:easylib/domain/providers/reservation_provider.dart';
import 'package:easylib/presentation/user/widgets.dart';

class UserHomeScreen extends ConsumerStatefulWidget {
  const UserHomeScreen({super.key});

  @override
  ConsumerState<UserHomeScreen> createState() => _UserHomeScreenState();
}

class _UserHomeScreenState extends ConsumerState<UserHomeScreen> {
  int _selectedIndex = 0;
  String _searchQuery = '';
  String? _selectedCategory;

  final List<String> _categories = [
    'All', 'Fiction', 'Classic', 'Programming', 
    'Fantasy', 'Science', 'Sci-Fi', 'Self-Help', 'Finance',
  ];


  @override
  Widget build(BuildContext context) {
    final booksAsync = ref.watch(booksProvider);

    return Scaffold(
      backgroundColor: const Color(0xFF020617),
      extendBody: true,
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          // Tab 0 — Explore
          CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
          // Premium Modern Header
          SliverAppBar(
            expandedHeight: 220,
            floating: true,
            pinned: true,
            elevation: 0,
            backgroundColor: const Color(0xFF020617).withOpacity(0.8),
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF8B5CF6), Color(0xFF06B6D4)],
                  ),
                ),
                child: Stack(
                  children: [
                    Positioned(
                      top: 40,
                      right: -20,
                      child: Icon(Icons.auto_stories, size: 180, color: Colors.white.withOpacity(0.1)),
                    ),
                    Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const SizedBox(height: 40),
                          Text(
                            'Digital Library',
                            style: GoogleFonts.outfit(
                              fontSize: 36,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                              letterSpacing: -1,
                            ).copyWith(inherit: true),
                          ),
                          Text(
                            'Premium Knowledge Collection',
                            style: GoogleFonts.outfit(
                              fontSize: 16,
                              color: Colors.white.withOpacity(0.75),
                              fontWeight: FontWeight.w600,
                            ).copyWith(inherit: true),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              if (ref.watch(authStateProvider).value?.role == UserRole.admin)
                IconButton(
                  icon: const Icon(Icons.admin_panel_settings_rounded, color: Colors.white),
                  onPressed: () => GoRouter.of(context).go('/admin'),
                ),
              IconButton(
                icon: const Icon(Icons.logout_rounded, color: Colors.white),
                onPressed: () => ref.read(authRepositoryProvider).signOut(),
              ),
              const SizedBox(width: 8),
            ],
          ),
          // Category Selection
          SliverToBoxAdapter(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
              child: Row(
                children: _categories.map((cat) {
                  final isSelected = (_selectedCategory ?? 'All') == cat;
                  return GestureDetector(
                    onTap: () => setState(() => _selectedCategory = cat == 'All' ? null : cat),
                    child: Container(
                      margin: const EdgeInsets.only(right: 12),
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                      decoration: BoxDecoration(
                        color: isSelected ? const Color(0xFF8B5CF6) : Colors.white.withOpacity(0.05),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isSelected ? Colors.transparent : Colors.white.withOpacity(0.1),
                        ),
                      ),
                      child: Text(
                        cat,
                        style: GoogleFonts.outfit(
                          fontWeight: FontWeight.w600,
                          color: isSelected ? Colors.white : Colors.white.withOpacity(0.6),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          // Search Bar
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: TextField(
                onChanged: (value) => setState(() => _searchQuery = value.toLowerCase()),
                decoration: InputDecoration(
                  hintText: 'Search for books, authors...',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(onPressed: () => setState(() => _searchQuery = ''), icon: const Icon(Icons.clear_rounded))
                      : null,
                ),
              ),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 32)),
          // Book Grid
          booksAsync.when(
            data: (books) {
              final filteredBooks = books.where((book) {
                final matchesSearch = book.title.toLowerCase().contains(_searchQuery) ||
                    book.author.toLowerCase().contains(_searchQuery);
                final matchesCategory = _selectedCategory == null || book.category == _selectedCategory;
                return matchesSearch && matchesCategory;
              }).toList();

              if (filteredBooks.isEmpty) {
                return const SliverFillRemaining(
                  child: Center(
                    child: Text('No titles found.', style: TextStyle(color: Colors.white54)),
                  ),
                );
              }

              return SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                sliver: SliverGrid(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 32,
                    crossAxisSpacing: 24,
                    childAspectRatio: 0.6,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (context, index) => BookCard(book: filteredBooks[index]),
                    childCount: filteredBooks.length,
                  ),
                ),
              );
            },
            loading: () => const SliverFillRemaining(
              child: Center(child: CircularProgressIndicator(color: Color(0xFF8B5CF6))),
            ),
            error: (err, stack) => SliverFillRemaining(
              child: Center(child: Text('Error: $err', style: const TextStyle(color: Colors.white))),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 140)),
        ],
      ),
          // Tab 1 — Personal Collection (no onBack needed, we use bottom nav)
          _LibraryContent(selectedIndex: _selectedIndex),
        ],
      ),
      bottomNavigationBar: Container(
        margin: const EdgeInsets.all(24),
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: const Color(0xFF0F172A).withOpacity(0.95),
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: Colors.white.withOpacity(0.08)),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.5), blurRadius: 30, offset: const Offset(0, 15)),
          ],
        ),
        child: BottomNavigationBar(
          elevation: 0,
          backgroundColor: Colors.transparent,
          currentIndex: _selectedIndex,
          onTap: (index) => setState(() => _selectedIndex = index),
          selectedItemColor: const Color(0xFF8B5CF6),
          unselectedItemColor: Colors.white.withOpacity(0.3),
          showSelectedLabels: false,
          showUnselectedLabels: false,
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.explore_rounded, size: 28), label: 'Explore'),
            BottomNavigationBarItem(icon: Icon(Icons.auto_stories_rounded, size: 28), label: 'Library'),
          ],
        ),
      ),
    );
  }
}

/// Inline library view that shares the parent Scaffold — no nested Scaffold.
class _LibraryContent extends ConsumerStatefulWidget {
  final int selectedIndex;
  const _LibraryContent({required this.selectedIndex});

  @override
  ConsumerState<_LibraryContent> createState() => _LibraryContentState();
}

class _LibraryContentState extends ConsumerState<_LibraryContent>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reservationsAsync = ref.watch(userReservationsProvider);
    final activeBorrowsAsync = ref.watch(userActiveBorrowsProvider);

    return Column(
      children: [
        // Header
        Container(
          padding: const EdgeInsets.fromLTRB(24, 70, 24, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'My Collection',
                style: GoogleFonts.outfit(
                  fontSize: 36, fontWeight: FontWeight.w900,
                  color: Colors.white, letterSpacing: -1,
                ).copyWith(inherit: true),
              ),
              Text(
                'Your personal reading hub',
                style: GoogleFonts.outfit(
                  fontSize: 16, color: Colors.white.withOpacity(0.4),
                  fontWeight: FontWeight.w500,
                ).copyWith(inherit: true),
              ),
              const SizedBox(height: 32),
              TabBar(
                controller: _tabController,
                indicatorColor: const Color(0xFF8B5CF6),
                indicatorWeight: 4,
                indicatorSize: TabBarIndicatorSize.label,
                labelStyle: GoogleFonts.outfit(fontWeight: FontWeight.w800, fontSize: 16),
                unselectedLabelStyle: GoogleFonts.outfit(fontWeight: FontWeight.w500, fontSize: 16),
                labelColor: Colors.white,
                unselectedLabelColor: Colors.white.withOpacity(0.3),
                dividerColor: Colors.white.withOpacity(0.08),
                tabs: const [
                  Tab(text: 'Readlist'),
                  Tab(text: 'Reserved'),
                ],
              ),
            ],
          ),
        ),
        // Tab content
        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: [
              activeBorrowsAsync.when(
                data: (borrows) => borrows.isEmpty
                    ? _EmptyState(icon: Icons.menu_book_rounded, message: 'Your readlist is empty.')
                    : ListView.separated(
                        padding: const EdgeInsets.all(24),
                        itemCount: borrows.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 16),
                        itemBuilder: (context, index) {
                          final b = borrows[index];
                          return BorrowTile(borrowId: b.id, bookId: b.bookId, dueDate: b.dueDate);
                        },
                      ),
                loading: () => const Center(child: CircularProgressIndicator(color: Color(0xFF8B5CF6))),
                error: (e, _) => Center(child: Text('Error: $e', style: const TextStyle(color: Colors.white))),
              ),
              reservationsAsync.when(
                data: (reservations) => reservations.isEmpty
                    ? _EmptyState(icon: Icons.bookmark_border_rounded, message: 'No reserved books yet.')
                    : ListView.separated(
                        padding: const EdgeInsets.all(24),
                        itemCount: reservations.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 16),
                        itemBuilder: (context, index) {
                          final r = reservations[index];
                          return ReservationTile(
                            resId: r.id, 
                            bookId: r.bookId, 
                            expiryDate: r.expiryAt,
                            onCancel: () async {
                              final book = await ref.read(bookByIdProvider(r.bookId).future);
                              if (book != null) {
                                await ref.read(reservationRepositoryProvider).deleteReservation(r.id);
                                await ref.read(bookRepositoryProvider).updateBook(book.copyWith(status: BookStatus.available));
                              }
                            },
                          );
                        },
                      ),
                loading: () => const Center(child: CircularProgressIndicator(color: Color(0xFF8B5CF6))),
                error: (e, _) => Center(child: Text('Error: $e', style: const TextStyle(color: Colors.white))),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _EmptyState extends StatelessWidget {
  final IconData icon;
  final String message;
  const _EmptyState({required this.icon, required this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.03),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white.withOpacity(0.06)),
            ),
            child: Icon(icon, size: 48, color: Colors.white.withOpacity(0.15)),
          ),
          const SizedBox(height: 20),
          Text(
            message,
            style: GoogleFonts.outfit(
              color: Colors.white.withOpacity(0.3),
              fontSize: 16, fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class BookCard extends StatelessWidget {
  final Book book;
  const BookCard({super.key, required this.book});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.go('/user/book/${book.id}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(32),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF8B5CF6).withOpacity(0.15),
                    blurRadius: 30,
                    offset: const Offset(0, 15),
                  ),
                ],
                border: Border.all(color: Colors.white.withOpacity(0.1)),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(32),
                child: Hero(
                  tag: book.id,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      if (book.coverUrl != null)
                        Image.network(book.coverUrl!, fit: BoxFit.cover)
                      else
                        Container(
                          color: const Color(0xFF1E293B),
                          child: Center(child: Icon(Icons.book_rounded, size: 50, color: Colors.white.withOpacity(0.1))),
                        ),
                      // Elegant gradient overlay
                      Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.transparent,
                              Colors.black.withOpacity(0.4),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  book.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.outfit(fontWeight: FontWeight.w800, fontSize: 18, color: Colors.white, letterSpacing: -0.5),
                ),
                Text(
                  book.author,
                  maxLines: 1,
                  style: GoogleFonts.outfit(fontSize: 14, color: Colors.white.withOpacity(0.5), fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 12),
                StatusBadge(status: book.status),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class StatusBadge extends StatelessWidget {
  final BookStatus status;
  const StatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    Color color;
    switch (status) {
      case BookStatus.available:
        color = Colors.green;
        break;
      case BookStatus.borrowed:
        color = Colors.red;
        break;
      case BookStatus.reserved:
        color = Colors.orange;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        status.name.toUpperCase(),
        style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold),
      ),
    );
  }
}
