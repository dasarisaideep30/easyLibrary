import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:easylib/data/models/book.dart';
import 'package:easylib/domain/providers/book_provider.dart';
import 'package:go_router/go_router.dart';

class EditBookScreen extends ConsumerStatefulWidget {
  final Book book;
  const EditBookScreen({super.key, required this.book});

  @override
  ConsumerState<EditBookScreen> createState() => _EditBookScreenState();
}

class _EditBookScreenState extends ConsumerState<EditBookScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _authorController;
  late final TextEditingController _categoryController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _coverUrlController;
  late int _totalCopies;
  late int _availableCopies;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.book.title);
    _authorController = TextEditingController(text: widget.book.author);
    _categoryController = TextEditingController(text: widget.book.category);
    _descriptionController = TextEditingController(text: widget.book.description);
    _coverUrlController = TextEditingController(text: widget.book.coverUrl ?? '');
    _totalCopies = widget.book.totalCopies;
    _availableCopies = widget.book.availableCopies;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _authorController.dispose();
    _categoryController.dispose();
    _descriptionController.dispose();
    _coverUrlController.dispose();
    super.dispose();
  }

  Future<void> _saveChanges() async {
    if (!_formKey.currentState!.validate()) return;
    if (_availableCopies > _totalCopies) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Available copies cannot exceed total copies.')),
      );
      return;
    }

    setState(() => _isLoading = true);

    final updatedBook = widget.book.copyWith(
      title: _titleController.text.trim(),
      author: _authorController.text.trim(),
      category: _categoryController.text.trim(),
      description: _descriptionController.text.trim(),
      coverUrl: _coverUrlController.text.trim().isEmpty ? null : _coverUrlController.text.trim(),
      totalCopies: _totalCopies,
      availableCopies: _availableCopies,
      status: _availableCopies == 0 ? BookStatus.borrowed : BookStatus.available,
    );

    try {
      await ref.read(bookRepositoryProvider).updateBook(updatedBook);
      if (mounted) {
        context.pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Book updated successfully!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF020617),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
          onPressed: () => context.pop(),
        ),
        title: Text(
          'Edit Title',
          style: GoogleFonts.outfit(fontWeight: FontWeight.w900, color: Colors.white),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            // Cover preview
            if (_coverUrlController.text.isNotEmpty)
              Center(
                child: Container(
                  height: 200,
                  width: 140,
                  margin: const EdgeInsets.only(bottom: 32),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24),
                    image: DecorationImage(
                      image: NetworkImage(_coverUrlController.text),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ),
            _buildField('Title', _titleController, required: true),
            const SizedBox(height: 20),
            _buildField('Author', _authorController, required: true),
            const SizedBox(height: 20),
            _buildField('Category', _categoryController, required: true),
            const SizedBox(height: 20),
            _buildField('Description', _descriptionController, maxLines: 4),
            const SizedBox(height: 20),
            _buildField('Cover Image URL', _coverUrlController,
                onChanged: (_) => setState(() {})),
            const SizedBox(height: 32),
            // Copies row
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.03),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: Colors.white.withOpacity(0.08)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Stock Management', style: GoogleFonts.outfit(
                    color: Colors.white, fontWeight: FontWeight.w800, fontSize: 18)),
                  const SizedBox(height: 20),
                  _CopiesRow(
                    label: 'Total Copies',
                    value: _totalCopies,
                    onDecrement: _totalCopies > 1 ? () => setState(() {
                      _totalCopies--;
                      if (_availableCopies > _totalCopies) _availableCopies = _totalCopies;
                    }) : null,
                    onIncrement: () => setState(() => _totalCopies++),
                  ),
                  const SizedBox(height: 16),
                  _CopiesRow(
                    label: 'Available Copies',
                    value: _availableCopies,
                    onDecrement: _availableCopies > 0 ? () => setState(() => _availableCopies--) : null,
                    onIncrement: _availableCopies < _totalCopies ? () => setState(() => _availableCopies++) : null,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 40),
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(color: const Color(0xFF8B5CF6).withOpacity(0.3),
                      blurRadius: 20, offset: const Offset(0, 10)),
                ],
              ),
              child: ElevatedButton(
                onPressed: _isLoading ? null : _saveChanges,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF8B5CF6),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                ),
                child: _isLoading
                    ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : Text('Save Changes', style: GoogleFonts.outfit(fontWeight: FontWeight.w900, fontSize: 18)),
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildField(
    String label,
    TextEditingController controller, {
    bool required = false,
    int maxLines = 1,
    void Function(String)? onChanged,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      onChanged: onChanged,
      style: GoogleFonts.outfit(color: Colors.white),
      validator: required ? (v) => (v == null || v.isEmpty) ? '$label is required' : null : null,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: GoogleFonts.outfit(color: Colors.white.withOpacity(0.5)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.08)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFF8B5CF6)),
        ),
        filled: true,
        fillColor: Colors.white.withOpacity(0.03),
      ),
    );
  }
}

class _CopiesRow extends StatelessWidget {
  final String label;
  final int value;
  final VoidCallback? onDecrement;
  final VoidCallback? onIncrement;
  const _CopiesRow({required this.label, required this.value, this.onDecrement, this.onIncrement});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: GoogleFonts.outfit(color: Colors.white.withOpacity(0.6), fontSize: 15)),
        Row(
          children: [
            _CounterBtn(icon: Icons.remove_rounded, onTap: onDecrement),
            const SizedBox(width: 16),
            Text('$value', style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 20)),
            const SizedBox(width: 16),
            _CounterBtn(icon: Icons.add_rounded, onTap: onIncrement),
          ],
        ),
      ],
    );
  }
}

class _CounterBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;
  const _CounterBtn({required this.icon, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 36, height: 36,
        decoration: BoxDecoration(
          color: onTap != null ? const Color(0xFF8B5CF6).withOpacity(0.15) : Colors.white.withOpacity(0.03),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: onTap != null ? const Color(0xFF8B5CF6).withOpacity(0.3) : Colors.white.withOpacity(0.06)),
        ),
        child: Icon(icon, size: 18, color: onTap != null ? const Color(0xFF8B5CF6) : Colors.white.withOpacity(0.2)),
      ),
    );
  }
}
