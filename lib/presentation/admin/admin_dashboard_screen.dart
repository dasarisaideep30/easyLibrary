import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:easylib/domain/providers/book_provider.dart';
import 'package:easylib/domain/providers/auth_provider.dart';
import 'package:easylib/data/models/book.dart';
import 'package:easylib/data/repositories/firebase_book_repository.dart';
import 'add_book_screen.dart';
import 'edit_book_screen.dart';
import 'package:google_fonts/google_fonts.dart';


class AdminDashboardScreen extends ConsumerWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final booksAsync = ref.watch(booksProvider);

    return Scaffold(
      backgroundColor: const Color(0xFF020617),
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverAppBar(
            expandedHeight: 240,
            pinned: true,
            stretch: true,
            backgroundColor: const Color(0xFF020617),
            flexibleSpace: FlexibleSpaceBar(
              centerTitle: false,
              titlePadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              title: Text(
                'Librarian Center',
                style: GoogleFonts.outfit(
                  fontWeight: FontWeight.w900, 
                  color: Colors.white,
                  letterSpacing: -1,
                ),
              ),
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xFF8B5CF6), Color(0xFF4C1D95)],
                      ),
                    ),
                  ),
                  Positioned(
                    right: -20,
                    bottom: -20,
                    child: Icon(
                      Icons.admin_panel_settings_rounded, 
                      size: 200, 
                      color: Colors.white.withOpacity(0.1)
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.auto_awesome_rounded, color: Colors.white),
                onPressed: () => _seedData(context, ref),
                tooltip: 'Seed sample data',
              ),
              IconButton(
                icon: const Icon(Icons.logout_rounded, color: Colors.white),
                onPressed: () => ref.read(authRepositoryProvider).signOut(),
              ),
              const SizedBox(width: 8),
            ],
          ),
          booksAsync.when(
            data: (books) {
              final totalStock = books.fold(0, (sum, b) => sum + b.totalCopies);
              final availableStock = books.fold(0, (sum, b) => sum + b.availableCopies);
              
              return SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Premium Stats Grid
                      Row(
                        children: [
                          _DashboardStat(
                            label: 'Total Titles', 
                            value: '${books.length}', 
                            icon: Icons.collections_bookmark_rounded
                          ),
                          const SizedBox(width: 16),
                          _DashboardStat(
                            label: 'In Stock', 
                            value: '$availableStock', 
                            icon: Icons.check_circle_rounded,
                            color: const Color(0xFF06B6D4),
                          ),
                        ],
                      ),
                      const SizedBox(height: 48),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Inventory',
                            style: GoogleFonts.outfit(
                              fontSize: 28, 
                              fontWeight: FontWeight.w900, 
                              color: Colors.white
                            ),
                          ),
                          Text(
                            '${books.length} Items Indexed',
                            style: GoogleFonts.outfit(
                              fontSize: 14, 
                              color: Colors.white.withOpacity(0.4),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      ListView.separated(
                        shrinkWrap: true,
                        padding: EdgeInsets.zero,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: books.length,
                        separatorBuilder: (context, index) => const SizedBox(height: 16),
                        itemBuilder: (context, index) {
                          final book = books[index];
                          return Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.03),
                              borderRadius: BorderRadius.circular(28),
                              border: Border.all(color: Colors.white.withOpacity(0.08)),
                            ),
                            child: Row(
                              children: [
                                Hero(
                                  tag: 'admin-${book.id}',
                                  child: Container(
                                    width: 70,
                                    height: 100,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(16),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withOpacity(0.3),
                                          blurRadius: 10,
                                        ),
                                      ],
                                      image: book.coverUrl != null
                                          ? DecorationImage(image: NetworkImage(book.coverUrl!), fit: BoxFit.cover)
                                          : null,
                                      color: const Color(0xFF1E293B),
                                    ),
                                    child: book.coverUrl == null
                                        ? const Icon(Icons.book_rounded, color: Colors.white10)
                                        : null,
                                  ),
                                ),
                                const SizedBox(width: 20),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        book.title,
                                        style: GoogleFonts.outfit(
                                          color: Colors.white, 
                                          fontWeight: FontWeight.w800, 
                                          fontSize: 18
                                        ),
                                      ),
                                      Text(
                                        book.author,
                                        style: GoogleFonts.outfit(
                                          color: Colors.white.withOpacity(0.4), 
                                          fontSize: 14,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                      const SizedBox(height: 12),
                                      _StockIndicator(available: book.availableCopies, total: book.totalCopies),
                                    ],
                                  ),
                                ),
                                Column(
                                  children: [
                                    IconButton(
                                      tooltip: 'Issue to User',
                                      icon: const Icon(Icons.assignment_turned_in_rounded, color: Color(0xFF06B6D4)),
                                      onPressed: book.availableCopies > 0
                                          ? () => _showIssueDialog(context, ref, book)
                                          : null,
                                    ),
                                    IconButton(
                                      tooltip: 'Edit',
                                      icon: const Icon(Icons.edit_note_rounded, color: Colors.white54),
                                      onPressed: () => context.push('/admin/edit-book', extra: book),
                                    ),
                                    IconButton(
                                      tooltip: 'Delete',
                                      icon: const Icon(Icons.delete_sweep_rounded, color: Colors.redAccent),
                                      onPressed: () => _confirmDelete(context, ref, book.id),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 120),
                    ],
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
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xFF8B5CF6),
        onPressed: () => context.push('/admin/add-book'),
        icon: const Icon(Icons.add_rounded, color: Colors.white, size: 28),
        label: Text(
          'Index New Title', 
          style: GoogleFonts.outfit(
            color: Colors.white, 
            fontWeight: FontWeight.w900,
            fontSize: 16,
          )
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
    );
  }

  void _seedData(BuildContext context, WidgetRef ref) async {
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
        coverUrl: 'https://images.unsplash.com/photo-1589998059171-988d887df646?q=80&w=800&auto=format&fit=crop',
        totalCopies: 8,
        availableCopies: 8,
        status: BookStatus.available,
      ),
      Book(
        id: '4',
        title: 'Sapiens',
        author: 'Yuval Noah Harari',
        category: 'Science',
        description: 'A Brief History of Humankind.',
        coverUrl: 'https://images.unsplash.com/photo-1532012197267-da84d08386f6?q=80&w=800&auto=format&fit=crop',
        totalCopies: 15,
        availableCopies: 15,
        status: BookStatus.available,
      ),
      Book(
        id: '5',
        title: 'Atomic Habits',
        author: 'James Clear',
        category: 'Self-Help',
        description: 'An Easy & Proven Way to Build Good Habits & Break Bad Ones.',
        coverUrl: 'https://images.unsplash.com/photo-1512820790803-83ca734da794?q=80&w=800&auto=format&fit=crop',
        totalCopies: 20,
        availableCopies: 20,
        status: BookStatus.available,
      ),
      Book(
        id: '6',
        title: 'The Alchemist',
        author: 'Paulo Coelho',
        category: 'Classic',
        description: 'A fable about following your dream.',
        coverUrl: 'https://images.unsplash.com/photo-1544947950-fa07a98d237f?q=80&w=800&auto=format&fit=crop',
        totalCopies: 10,
        availableCopies: 10,
        status: BookStatus.available,
      ),
      Book(
        id: '7',
        title: 'Dune',
        author: 'Frank Herbert',
        category: 'Sci-Fi',
        description: 'Set in the distant future amidst a huge interstellar empire.',
        coverUrl: 'https://images.unsplash.com/photo-1532012197267-da84d08386f6?q=80&w=800&auto=format&fit=crop',
        totalCopies: 7,
        availableCopies: 7,
        status: BookStatus.available,
      ),
      Book(
        id: '8',
        title: 'Zero to One',
        author: 'Peter Thiel',
        category: 'Finance',
        description: 'Notes on Startups, or How to Build the Future.',
        coverUrl: 'https://images.unsplash.com/photo-1589998059171-988d887df646?q=80&w=800&auto=format&fit=crop',
        totalCopies: 9,
        availableCopies: 9,
        status: BookStatus.available,
      ),
      Book(
        id: '9',
        title: 'Thinking, Fast and Slow',
        author: 'Daniel Kahneman',
        category: 'Science',
        description: 'The psychologist explains how our minds work.',
        coverUrl: 'https://images.unsplash.com/photo-1532012197267-da84d08386f6?q=80&w=800&auto=format&fit=crop',
        totalCopies: 6,
        availableCopies: 6,
        status: BookStatus.available,
      ),
      Book(
        id: '10',
        title: 'The Pragmatic Programmer',
        author: 'Andrew Hunt',
        category: 'Programming',
        description: 'Your journey to mastery.',
        coverUrl: 'https://images.unsplash.com/photo-1589998059171-988d887df646?q=80&w=800&auto=format&fit=crop',
        totalCopies: 4,
        availableCopies: 4,
        status: BookStatus.available,
      ),
      Book(
        id: '11',
        title: 'Hyperfocus',
        author: 'Chris Bailey',
        category: 'Self-Help',
        description: 'How to Be More Productive in a World of Distraction.',
        coverUrl: 'https://images.unsplash.com/photo-1512820790803-83ca734da794?q=80&w=800&auto=format&fit=crop',
        totalCopies: 7,
        availableCopies: 7,
        status: BookStatus.available,
      ),
      Book(
        id: '12',
        title: 'Foundation',
        author: 'Isaac Asimov',
        category: 'Sci-Fi',
        description: 'A galactic empire in decline.',
        coverUrl: 'https://images.unsplash.com/photo-1532012197267-da84d08386f6?q=80&w=800&auto=format&fit=crop',
        totalCopies: 5,
        availableCopies: 5,
        status: BookStatus.available,
      ),
      Book(
        id: '13',
        title: 'The Intelligent Investor',
        author: 'Benjamin Graham',
        category: 'Finance',
        description: 'The definitive book on value investing.',
        coverUrl: 'https://images.unsplash.com/photo-1589998059171-988d887df646?q=80&w=800&auto=format&fit=crop',
        totalCopies: 3,
        availableCopies: 3,
        status: BookStatus.available,
      ),
      Book(
        id: '14',
        title: 'Brave New World',
        author: 'Aldous Huxley',
        category: 'Sci-Fi',
        description: 'A vision of a futuristic society.',
        coverUrl: 'https://images.unsplash.com/photo-1544947950-fa07a98d237f?q=80&w=800&auto=format&fit=crop',
        totalCopies: 6,
        availableCopies: 6,
        status: BookStatus.available,
      ),
    ];

    try {
      final repo = ref.read(bookRepositoryProvider);
      for (final book in books) {
        await repo.addBook(book);
      }
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Repository synchronized with 18 titles!')));
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Sync failed: $e')));
      }
    }
  }

  void _confirmDelete(BuildContext context, WidgetRef ref, String id) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E293B),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        title: Text('De-index Title?', style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.w900)),
        content: Text('This resource will be permanently removed from the collection.', style: TextStyle(color: Colors.white.withOpacity(0.6))),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Abort')),
          ElevatedButton(
            onPressed: () async {
              await ref.read(bookRepositoryProvider).deleteBook(id);
              if (context.mounted) Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent, foregroundColor: Colors.white),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _showIssueDialog(BuildContext context, WidgetRef ref, Book book) {
    final userIdController = TextEditingController();
    int dueDays = 14;
    bool isLoading = false;
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, set) => AlertDialog(
          backgroundColor: const Color(0xFF1E293B),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
          title: Text('Issue Book', style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.w900)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(book.title, style: GoogleFonts.outfit(color: const Color(0xFF8B5CF6), fontWeight: FontWeight.w700)),
              Text('${book.availableCopies}/${book.totalCopies} available',
                  style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 12)),
              const SizedBox(height: 20),
              TextField(
                controller: userIdController,
                style: GoogleFonts.outfit(color: Colors.white),
                decoration: InputDecoration(
                  labelText: 'User Firebase UID',
                  labelStyle: TextStyle(color: Colors.white.withOpacity(0.5)),
                  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.white.withOpacity(0.1))),
                  focusedBorder: const OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(12)),
                      borderSide: BorderSide(color: Color(0xFF8B5CF6))),
                  filled: true, fillColor: Colors.white.withOpacity(0.03),
                ),
              ),
              const SizedBox(height: 16),
              Text('Due in:', style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 13)),
              const SizedBox(height: 8),
              Row(
                children: [7, 14, 30].map((d) => Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: GestureDetector(
                    onTap: () => set(() => dueDays = d),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: dueDays == d ? const Color(0xFF8B5CF6) : Colors.white.withOpacity(0.05),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: dueDays == d ? Colors.transparent : Colors.white.withOpacity(0.1)),
                      ),
                      child: Text('$d d', style: GoogleFonts.outfit(
                        color: dueDays == d ? Colors.white : Colors.white.withOpacity(0.4),
                        fontWeight: FontWeight.w700,
                      )),
                    ),
                  ),
                )).toList(),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF06B6D4), foregroundColor: Colors.white),
              onPressed: isLoading ? null : () async {
                final uid = userIdController.text.trim();
                if (uid.isEmpty) return;
                set(() => isLoading = true);
                try {
                  final repo = ref.read(bookRepositoryProvider);
                  await repo.issueBook(bookId: book.id, userId: uid, dueDays: dueDays);
                  if (context.mounted) {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('"${book.title}" issued!')));
                  }
                } catch (e) {
                  if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
                } finally { set(() => isLoading = false); }
              },
              child: isLoading
                  ? const SizedBox(height: 16, width: 16, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                  : const Text('Issue'),
            ),
          ],
        ),
      ),
    );
  }
}

class _DashboardStat extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color? color;
  const _DashboardStat({required this.label, required this.value, required this.icon, this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.04),
          borderRadius: BorderRadius.circular(32),
          border: Border.all(color: Colors.white.withOpacity(0.08)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: (color ?? const Color(0xFF8B5CF6)).withOpacity(0.1),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(icon, color: color ?? const Color(0xFF8B5CF6), size: 24),
            ),
            const SizedBox(height: 20),
            Text(value, style: GoogleFonts.outfit(fontSize: 34, fontWeight: FontWeight.w900, color: Colors.white)),
            Text(label, style: GoogleFonts.outfit(fontSize: 12, color: Colors.white.withOpacity(0.4), fontWeight: FontWeight.w700, letterSpacing: 0.5)),
          ],
        ),
      ),
    );
  }
}

class _StockIndicator extends StatelessWidget {
  final int available;
  final int total;
  const _StockIndicator({required this.available, required this.total});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('STOCK LEVEL', style: GoogleFonts.outfit(fontSize: 10, fontWeight: FontWeight.w900, color: Colors.white.withOpacity(0.3), letterSpacing: 1)),
            Text('$available OF $total', style: GoogleFonts.outfit(fontSize: 10, fontWeight: FontWeight.w900, color: Colors.white.withOpacity(0.5))),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          height: 8,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.05),
            borderRadius: BorderRadius.circular(4),
          ),
          child: FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: total > 0 ? available / total : 0,
            child: Container(
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [Color(0xFF8B5CF6), Color(0xFF06B6D4)]),
                borderRadius: BorderRadius.circular(4),
                boxShadow: [
                  BoxShadow(color: const Color(0xFF8B5CF6).withOpacity(0.3), blurRadius: 4, spreadRadius: 1),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
