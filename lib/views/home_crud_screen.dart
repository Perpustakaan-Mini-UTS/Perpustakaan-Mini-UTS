import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/book_model.dart';
import '../providers/auth_provider.dart';
import '../providers/book_provider.dart';
import '../providers/view_state.dart';
import 'list_api_screen.dart';
import 'platform_channel_screen.dart';

class HomeCrudScreen extends StatefulWidget {
  const HomeCrudScreen({super.key});

  @override
  State<HomeCrudScreen> createState() => _HomeCrudScreenState();
}

class _HomeCrudScreenState extends State<HomeCrudScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        Provider.of<BookProvider>(context, listen: false).listenToBooks();
      }
    });
  }

  void _showForm(
    BuildContext context, [
    String? id,
    String? currentTitle,
    String? currentAuthor,
    String? currentStatus,
    String? currentBorrower,
  ]) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => _BookFormSheet(
        id: id,
        currentTitle: currentTitle,
        currentAuthor: currentAuthor,
        currentStatus: currentStatus,
        currentBorrower: currentBorrower,
      ),
    );
  }

  void _openBookDetail(BuildContext context, BookModel book) {
    Navigator.push(
      context,
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 280),
        reverseTransitionDuration: const Duration(milliseconds: 220),
        pageBuilder: (_, __, ___) => _BookDetailScreen(
          book: book,
          onEdit: () => _showForm(
            context,
            book.id,
            book.title,
            book.author,
            book.status,
            book.borrower,
          ),
        ),
        transitionsBuilder: (_, animation, __, child) {
          final curved = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
          );
          return FadeTransition(
            opacity: curved,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0.05, 0.0),
                end: Offset.zero,
              ).animate(curved),
              child: child,
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bookProvider = Provider.of<BookProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Perpustakaan Mini'),
        actions: [
          IconButton(
            icon: const Icon(Icons.menu_book),
            tooltip: 'Katalog API',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ListApiScreen()),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.vibration),
            tooltip: 'Fitur Native (Platform Channel)',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const PlatformChannelScreen()),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Keluar',
            onPressed: () =>
                Provider.of<AuthProvider>(context, listen: false).logout(),
          ),
        ],
      ),
      body: _buildBody(context, bookProvider),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showForm(context),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildBody(BuildContext context, BookProvider provider) {
    if (provider.state == ViewState.loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (provider.state == ViewState.error) {
      return Center(child: Text('Error: ${provider.errorMessage}'));
    }
    if (provider.state == ViewState.empty) {
      return const Center(child: Text('Belum ada koleksi buku.'));
    }

    return ListView.builder(
      itemCount: provider.books.length,
      itemBuilder: (ctx, i) {
        final book = provider.books[i];
        final isBorrowed = book.status == 'Dipinjam';

        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: ListTile(
            onTap: () => _openBookDetail(context, book),
            title: Text(
              book.title,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Penulis: ${book.author}'),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Hero(
                        tag: 'book_status_${book.id}',
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 250),
                          curve: Curves.easeInOut,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: isBorrowed
                                ? Colors.orange.withValues(alpha: 0.18)
                                : Colors.green.withValues(alpha: 0.18),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isBorrowed ? Colors.orange : Colors.green,
                            ),
                          ),
                          child: Material(
                            color: Colors.transparent,
                            child: Text(
                              book.status,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: isBorrowed
                                    ? Colors.orange.shade800
                                    : Colors.green.shade800,
                              ),
                            ),
                          ),
                        ),
                      ),
                      if (isBorrowed) ...[
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            'Peminjam: ${book.borrower}',
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.edit, color: Colors.blue),
                  onPressed: () => _showForm(
                    context,
                    book.id,
                    book.title,
                    book.author,
                    book.status,
                    book.borrower,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () => provider.deleteBook(book.id),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _BookDetailScreen extends StatelessWidget {
  final BookModel book;
  final VoidCallback onEdit;

  const _BookDetailScreen({
    required this.book,
    required this.onEdit,
  });

  String _formatDate(DateTime dt) {
    final local = dt.toLocal();
    final day = local.day.toString().padLeft(2, '0');
    final month = local.month.toString().padLeft(2, '0');
    final year = local.year.toString();
    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');
    return '$day/$month/$year $hour:$minute';
  }

  @override
  Widget build(BuildContext context) {
    final isBorrowed = book.status == 'Dipinjam';
    final dateText = _formatDate(book.borrowedAt.toDate());

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Buku'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            tooltip: 'Edit Buku',
            onPressed: () {
              Navigator.pop(context);
              onEdit();
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Hero(
              tag: 'book_status_${book.id}',
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                curve: Curves.easeInOut,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: isBorrowed
                      ? Colors.orange.withValues(alpha: 0.18)
                      : Colors.green.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: isBorrowed ? Colors.orange : Colors.green,
                  ),
                ),
                child: Material(
                  color: Colors.transparent,
                  child: Text(
                    book.status,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: isBorrowed
                          ? Colors.orange.shade800
                          : Colors.green.shade800,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              book.title,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  children: [
                    _DetailRow(label: 'Penulis', value: book.author),
                    const Divider(),
                    _DetailRow(label: 'Status', value: book.status),
                    const Divider(),
                    _DetailRow(
                      label: 'Peminjam',
                      value: isBorrowed && book.borrower.isNotEmpty
                          ? book.borrower
                          : '-',
                    ),
                    const Divider(),
                    _DetailRow(label: 'Tanggal Dicatat', value: dateText),
                    const Divider(),
                    _DetailRow(label: 'ID Dokumen', value: book.id),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 125,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}

class _BookFormSheet extends StatefulWidget {
  final String? id;
  final String? currentTitle;
  final String? currentAuthor;
  final String? currentStatus;
  final String? currentBorrower;

  const _BookFormSheet({
    this.id,
    this.currentTitle,
    this.currentAuthor,
    this.currentStatus,
    this.currentBorrower,
  });

  @override
  State<_BookFormSheet> createState() => _BookFormSheetState();
}

class _BookFormSheetState extends State<_BookFormSheet> {
  late final TextEditingController _titleController;
  late final TextEditingController _authorController;
  late final TextEditingController _borrowerController;
  late String _selectedStatus;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.currentTitle ?? '');
    _authorController = TextEditingController(text: widget.currentAuthor ?? '');
    _borrowerController =
        TextEditingController(text: widget.currentBorrower ?? '');
    _selectedStatus = widget.currentStatus ?? 'Tersedia';
  }

  @override
  void dispose() {
    _titleController.dispose();
    _authorController.dispose();
    _borrowerController.dispose();
    super.dispose();
  }

  void _save() {
    final provider = Provider.of<BookProvider>(context, listen: false);
    final title = _titleController.text.trim();
    final author = _authorController.text.trim();

    if (title.isEmpty || author.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Judul dan Penulis wajib diisi!')),
      );
      return;
    }

    if (widget.id == null) {
      provider.addBook(title, author);
    } else {
      final finalBorrower = (_selectedStatus == 'Tersedia')
          ? '-'
          : (_borrowerController.text.trim().isEmpty
              ? '-'
              : _borrowerController.text.trim());

      provider.updateBook(
        widget.id!,
        title,
        author,
        _selectedStatus,
        finalBorrower,
      );
    }

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        top: 16,
        left: 16,
        right: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            widget.id == null ? 'Tambah Buku' : 'Edit Buku',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          TextField(
            controller: _titleController,
            decoration: const InputDecoration(labelText: 'Judul Buku'),
          ),
          TextField(
            controller: _authorController,
            decoration: const InputDecoration(labelText: 'Penulis'),
          ),
          if (widget.id != null) ...[
            DropdownButtonFormField<String>(
              initialValue: _selectedStatus,
              items: ['Tersedia', 'Dipinjam']
                  .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                  .toList(),
              onChanged: (val) {
                setState(() {
                  _selectedStatus = val ?? 'Tersedia';
                });
              },
              decoration: const InputDecoration(labelText: 'Status'),
            ),
            if (_selectedStatus == 'Dipinjam')
              TextField(
                controller: _borrowerController,
                decoration: const InputDecoration(labelText: 'Nama Peminjam'),
              ),
          ],
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _save,
            child: Text(widget.id == null ? 'Simpan' : 'Update'),
          ),
        ],
      ),
    );
  }
}
