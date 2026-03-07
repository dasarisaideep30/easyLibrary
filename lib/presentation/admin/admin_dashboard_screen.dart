import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/providers/book_provider.dart';
import '../../domain/providers/auth_provider.dart';
import '../../data/models/book.dart';
import '../../data/repositories/firebase_book_repository.dart';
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
                                      onPressed: () => Navigator.push(
                                        context,
                                        MaterialPageRoute(builder: (_) => EditBookScreen(book: book)),
                                      ),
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
        onPressed: () {
          Navigator.push(context, MaterialPageRoute(builder: (context) => const AddBookScreen()));
        },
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
        description: 'A 1925 novel by American writer F. Scott Fitzgerald. Set in the Jazz Age on Long Island.',
        totalCopies: 5,
        availableCopies: 5,
        status: BookStatus.available,
        coverUrl: 'https://images.unsplash.com/photo-1544947950-fa07a98d237f?auto=format&fit=crop&q=80&w=400',
      ),
      Book(
        id: '2',
        title: 'Clean Code',
        author: 'Robert C. Martin',
        category: 'Programming',
        description: 'A Handbook of Agile Software Craftsmanship. Learn to write code that is readable and maintainable.',
        totalCopies: 5,
        availableCopies: 5,
        status: BookStatus.available,
        coverUrl: 'https://images.unsplash.com/photo-1516259762381-22954d7d3ad2?auto=format&fit=crop&q=80&w=400',
      ),
      Book(
        id: '3',
        title: 'The Hobbit',
        author: 'J.R.R. Tolkien',
        category: 'Fantasy',
        description: 'Bilbo Baggins, a hobbit, is whisked away into a breathtaking adventure.',
        totalCopies: 3,
        availableCopies: 3,
        status: BookStatus.available,
        coverUrl: 'https://images.unsplash.com/photo-1621351183012-e2f9972dd9bf?auto=format&fit=crop&q=80&w=400',
      ),
      Book(
        id: '4',
        title: 'Project Hail Mary',
        author: 'Andy Weir',
        category: 'Science',
        description: 'Ryland Grace is the sole survivor on a desperate, last-chance mission.',
        totalCopies: 4,
        availableCopies: 4,
        status: BookStatus.available,
        coverUrl: 'https://images.unsplash.com/photo-1614728263952-84ea256f9679?auto=format&fit=crop&q=80&w=400',
      ),
      Book(
        id: '5',
        title: 'Atomic Habits',
        author: 'James Clear',
        category: 'Self-Help',
        description: 'A revolutionary system to get 1% better every day.',
        totalCopies: 10,
        availableCopies: 10,
        status: BookStatus.available,
        coverUrl: 'https://images.unsplash.com/photo-1544716278-ca5e3f4abd8c?auto=format&fit=crop&q=80&w=400',
      ),
      Book(
        id: '6',
        title: 'Dune',
        author: 'Frank Herbert',
        category: 'Sci-Fi',
        description: 'Set on the desert planet Arrakis, Dune is the story of the boy Paul Atreides.',
        totalCopies: 6,
        availableCopies: 6,
        status: BookStatus.available,
        coverUrl: 'https://images.unsplash.com/photo-1593642532400-2682810df593?auto=format&fit=crop&q=80&w=400',
      ),
      Book(
        id: '7',
        title: 'The Pragmatic Programmer',
        author: 'Andrew Hunt',
        category: 'Programming',
        description: 'Your journey to mastery.',
        totalCopies: 4,
        availableCopies: 4,
        status: BookStatus.available,
        coverUrl: 'https://images.unsplash.com/photo-1587620962725-abab7fe55159?auto=format&fit=crop&q=80&w=400',
      ),
      Book(
        id: '8',
        title: 'The Alchemist',
        author: 'Paulo Coelho',
        category: 'Fiction',
        description: 'A magical story about following your dreams.',
        totalCopies: 7,
        availableCopies: 7,
        status: BookStatus.available,
        coverUrl: 'https://images.unsplash.com/photo-1512820790803-83ca734da794?auto=format&fit=crop&q=80&w=400',
      ),
      Book(
        id: '9',
        title: '1984',
        author: 'George Orwell',
        category: 'Classic',
        description: 'A dystopian social science fiction novel.',
        totalCopies: 5,
        availableCopies: 5,
        status: BookStatus.available,
        coverUrl: 'https://images.unsplash.com/photo-1541963463532-d68292c34b19?auto=format&fit=crop&q=80&w=400',
      ),
      Book(
        id: '10',
        title: 'The Psychology of Money',
        author: 'Morgan Housel',
        category: 'Finance',
        description: 'Timeless lessons on wealth, greed, and happiness.',
        totalCopies: 8,
        availableCopies: 8,
        status: BookStatus.available,
        coverUrl: 'https://images.unsplash.com/photo-1579621909532-2d6fee2bc1b9?auto=format&fit=crop&q=80&w=400',
      ),
      Book(
        id: '11',
        title: 'Sapiens',
        author: 'Yuval Noah Harari',
        category: 'Science',
        description: 'A brief history of humankind — from the Stone Age to the modern era.',
        totalCopies: 6,
        availableCopies: 6,
        status: BookStatus.available,
        coverUrl: 'https://images.unsplash.com/photo-1446776858070-70c3d5ed6758?auto=format&fit=crop&q=80&w=400',
      ),
      Book(
        id: '12',
        title: 'Thinking, Fast and Slow',
        author: 'Daniel Kahneman',
        category: 'Self-Help',
        description: 'A groundbreaking tour of the mind by Nobel Prize winner Daniel Kahneman.',
        totalCopies: 5,
        availableCopies: 5,
        status: BookStatus.available,
        coverUrl: 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?auto=format&fit=crop&q=80&w=400',
      ),
      Book(
        id: '13',
        title: 'The Midnight Library',
        author: 'Matt Haig',
        category: 'Fiction',
        description: 'A library between life and death, full of books about alternate lives.',
        totalCopies: 4,
        availableCopies: 4,
        status: BookStatus.available,
        coverUrl: 'https://images.unsplash.com/photo-1481627834876-b7833e8f5570?auto=format&fit=crop&q=80&w=400',
      ),
      Book(
        id: '14',
        title: 'Ender\'s Game',
        author: 'Orson Scott Card',
        category: 'Sci-Fi',
        description: 'A gifted child is trained to lead the human fleet against an alien threat.',
        totalCopies: 5,
        availableCopies: 5,
        status: BookStatus.available,
        coverUrl: 'https://images.unsplash.com/photo-1464802686167-b939a6910659?auto=format&fit=crop&q=80&w=400',
      ),
      Book(
        id: '15',
        title: 'Rich Dad Poor Dad',
        author: 'Robert Kiyosaki',
        category: 'Finance',
        description: 'What the rich teach their kids about money that the poor and middle class do not.',
        totalCopies: 8,
        availableCopies: 8,
        status: BookStatus.available,
        coverUrl: 'https://images.unsplash.com/photo-1554224155-6726b3ff858f?auto=format&fit=crop&q=80&w=400',
      ),
      Book(
        id: '16',
        title: 'A Song of Ice and Fire',
        author: 'George R.R. Martin',
        category: 'Fantasy',
        description: 'Epic fantasy set in the Seven Kingdoms of Westeros.',
        totalCopies: 3,
        availableCopies: 3,
        status: BookStatus.available,
        coverUrl: 'https://images.unsplash.com/photo-1518770660439-4636190af475?auto=format&fit=crop&q=80&w=400',
      ),
      Book(
        id: '17',
        title: 'You Don\'t Know JS',
        author: 'Kyle Simpson',
        category: 'Programming',
        description: 'A deep dive into the JavaScript language and how it really works.',
        totalCopies: 6,
        availableCopies: 6,
        status: BookStatus.available,
        coverUrl: 'https://images.unsplash.com/photo-1555066931-4365d14bab8c?auto=format&fit=crop&q=80&w=400',
      ),
      Book(
        id: '18',
        title: 'Brave New World',
        author: 'Aldous Huxley',
        category: 'Classic',
        description: 'A dystopian novel set in a futuristic World State of genetically modified citizens.',
        totalCopies: 4,
        availableCopies: 4,
        status: BookStatus.available,
        coverUrl: 'https://images.unsplash.com/photo-1519682337058-a94d519337bc?auto=format&fit=crop&q=80&w=400',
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
                  final repo = ref.read(bookRepositoryProvider) as FirebaseBookRepository;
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
