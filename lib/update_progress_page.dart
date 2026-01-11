import 'package:flutter/material.dart';
import 'book_model.dart';
import 'storage_service.dart';

class UpdateProgressPage extends StatefulWidget {
  final List<Book> books;
  final Book? selectedBook;
  final VoidCallback onProgressUpdated;

  const UpdateProgressPage({
    super.key,
    required this.books,
    this.selectedBook,
    required this.onProgressUpdated,
  });

  @override
  _UpdateProgressPageState createState() => _UpdateProgressPageState();
}

class _UpdateProgressPageState extends State<UpdateProgressPage> {
  Book? _selectedBook;
  String _status = 'unread';
  int _totalPages = 0;
  int _pagesRead = 0;
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _authorController = TextEditingController();
  String _category = 'Novel';

  @override
  void initState() {
    super.initState();

    if (widget.selectedBook != null) {
      // Edit existing book
      _selectedBook = widget.selectedBook;
      _titleController.text = _selectedBook!.title;
      _authorController.text = _selectedBook!.author;
      _category = _selectedBook!.category;
      _status = _selectedBook!.status;
      _totalPages = _selectedBook!.totalPages ?? 0;
      _pagesRead = _selectedBook!.pagesRead ?? 0;
    }
  }

  Future<void> _saveProgress() async {
    if (_titleController.text.isEmpty || _authorController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Judul dan penulis harus diisi'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final books = List<Book>.from(widget.books);

    final book = Book(
      id: _selectedBook?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
      title: _titleController.text,
      author: _authorController.text,
      category: _category,
      status: _status,
      dateAdded: _selectedBook?.dateAdded ?? DateTime.now(),
      totalPages: _totalPages > 0 ? _totalPages : null,
      pagesRead: _pagesRead,
      startDate: _status == 'reading' || _status == 'finished'
          ? (_selectedBook?.startDate ?? DateTime.now())
          : null,
      finishDate: _status == 'finished' ? DateTime.now() : null,
    );

    if (_selectedBook != null) {
      // Update existing
      final index = books.indexWhere((b) => b.id == _selectedBook!.id);
      if (index != -1) books[index] = book;
    } else {
      // Add new
      books.add(book);
    }

    await StorageService.saveBooks(books);
    widget.onProgressUpdated();

    Navigator.pop(context);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _selectedBook != null
              ? 'Progress berhasil diperbarui'
              : 'Buku berhasil ditambahkan',
        ),
        backgroundColor: Colors.green,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _selectedBook != null ? 'Update Progress' : 'Tambah Buku Baru',
        ),
        actions: [
          IconButton(icon: const Icon(Icons.save), onPressed: _saveProgress),
        ],
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Book Selection (if editing existing)
            if (widget.books.isNotEmpty && _selectedBook == null)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    children: [
                      const ListTile(
                        leading: Icon(Icons.library_books),
                        title: Text('Pilih buku yang sudah ada'),
                      ),
                      SizedBox(
                        height: 100,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: widget.books.length,
                          itemBuilder: (context, index) {
                            final book = widget.books[index];
                            return Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: ChoiceChip(
                                label: Text(book.title),
                                selected: false,
                                onSelected: (selected) {
                                  setState(() {
                                    _selectedBook = book;
                                    _titleController.text = book.title;
                                    _authorController.text = book.author;
                                    _category = book.category;
                                    _status = book.status;
                                    _totalPages = book.totalPages ?? 0;
                                    _pagesRead = book.pagesRead ?? 0;
                                  });
                                },
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),

            if (_selectedBook == null) const SizedBox(height: 20),

            // Form
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    // Title
                    TextField(
                      controller: _titleController,
                      decoration: const InputDecoration(
                        labelText: 'Judul Buku',
                        border: OutlineInputBorder(),
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Author
                    TextField(
                      controller: _authorController,
                      decoration: const InputDecoration(
                        labelText: 'Penulis',
                        border: OutlineInputBorder(),
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Category
                    DropdownButtonFormField<String>(
                      value: _category,
                      decoration: const InputDecoration(
                        labelText: 'Kategori',
                        border: OutlineInputBorder(),
                      ),
                      items: ['Novel', 'Textbook', 'Comic', 'Magazine', 'Other']
                          .map(
                            (category) => DropdownMenuItem(
                              value: category,
                              child: Text(category),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        setState(() => _category = value!);
                      },
                    ),

                    const SizedBox(height: 24),

                    // Status
                    const Text(
                      'Status Baca',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 12),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildStatusOption(
                          'Belum Baca',
                          'unread',
                          Icons.bookmark_border,
                        ),
                        _buildStatusOption(
                          'Sedang Baca',
                          'reading',
                          Icons.autorenew,
                        ),
                        _buildStatusOption(
                          'Selesai',
                          'finished',
                          Icons.check_circle,
                        ),
                      ],
                    ),

                    const SizedBox(height: 24),

                    // Pages (if reading or finished)
                    if (_status == 'reading' || _status == 'finished')
                      Column(
                        children: [
                          TextField(
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              labelText: 'Total Halaman',
                              border: const OutlineInputBorder(),
                              suffixText: 'halaman',
                            ),
                            onChanged: (value) {
                              _totalPages = int.tryParse(value) ?? 0;
                            },
                          ),

                          const SizedBox(height: 16),

                          TextField(
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              labelText: 'Halaman Dibaca',
                              border: const OutlineInputBorder(),
                              suffixText: 'halaman',
                            ),
                            onChanged: (value) {
                              _pagesRead = int.tryParse(value) ?? 0;
                            },
                          ),

                          if (_totalPages > 0 && _pagesRead > 0)
                            Column(
                              children: [
                                const SizedBox(height: 16),
                                LinearProgressIndicator(
                                  value: _pagesRead / _totalPages,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  '${((_pagesRead / _totalPages) * 100).toStringAsFixed(1)}% selesai',
                                ),
                              ],
                            ),
                        ],
                      ),

                    const SizedBox(height: 30),

                    // Save Button
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: _saveProgress,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF6C63FF),
                        ),
                        child: Text(
                          _selectedBook != null
                              ? 'UPDATE PROGRESS'
                              : 'SIMPAN BUKU',
                          style: const TextStyle(
                            fontSize: 16,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusOption(String label, String value, IconData icon) {
    final isSelected = _status == value;
    return GestureDetector(
      onTap: () => setState(() => _status = value),
      child: Column(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: isSelected ? _getStatusColor(value) : Colors.grey.shade200,
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              color: isSelected ? Colors.white : Colors.grey,
              size: 30,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: TextStyle(
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              color: isSelected ? _getStatusColor(value) : Colors.grey,
            ),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'unread':
        return Colors.grey;
      case 'reading':
        return Colors.blue;
      case 'finished':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }
}
