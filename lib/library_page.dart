import 'package:flutter/material.dart';
import 'book_model.dart';
import 'update_progress_page.dart'; // Ganti add_book_page.dart
import 'stats_page.dart'; // Ganti progress_page.dart
import 'storage_service.dart';

class LibraryPage extends StatefulWidget {
  const LibraryPage({super.key});

  @override
  _LibraryPageState createState() => _LibraryPageState();
}

class _LibraryPageState extends State<LibraryPage> {
  List<Book> books = [];
  List<Book> filteredBooks = [];
  bool isGridView = false;
  bool isLoading = true;
  int _selectedIndex = 0;
  String _selectedFilter = 'all';
  
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadBooks();
  }

  Future<void> _loadBooks() async {
    setState(() => isLoading = true);
    await Future.delayed(const Duration(milliseconds: 300));
    final loadedBooks = await StorageService.loadBooks();
    setState(() {
      books = loadedBooks;
      filteredBooks = loadedBooks;
      isLoading = false;
    });
  }

  void _filterBooks(String query) {
    setState(() {
      filteredBooks = books.where((book) {
        final matchesSearch = query.isEmpty ||
            book.title.toLowerCase().contains(query.toLowerCase()) ||
            book.author.toLowerCase().contains(query.toLowerCase());
        
        final matchesFilter = _selectedFilter == 'all' || 
            book.status == _selectedFilter;
        
        return matchesSearch && matchesFilter;
      }).toList();
    });
  }

  void _onItemTapped(int index) {
    setState(() => _selectedIndex = index);
    
    if (index == 1) {
      // Pindah ke Update Progress Page
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => UpdateProgressPage(
            books: books,
            onProgressUpdated: _loadBooks,
          ),
        ),
      ).then((_) => setState(() => _selectedIndex = 0));
    } else if (index == 2) {
      // Pindah ke Stats Page
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => const StatsPage(),
        ),
      ).then((_) => setState(() => _selectedIndex = 0));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Perpustakaan'),
        actions: [
          IconButton(
            icon: Icon(isGridView ? Icons.list : Icons.grid_view),
            onPressed: () => setState(() => isGridView = !isGridView),
          ),
        ],
      ),
      
      body: Column(
        children: [
          // Search & Filter Bar
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // Search
                TextField(
                  controller: _searchController,
                  onChanged: _filterBooks,
                  decoration: InputDecoration(
                    hintText: 'Cari buku...',
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    filled: true,
                    fillColor: Colors.grey.shade100,
                  ),
                ),
                
                const SizedBox(height: 12),
                
                // Filter Chips
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _buildFilterChip('Semua', 'all'),
                      _buildFilterChip('Belum Baca', 'unread'),
                      _buildFilterChip('Sedang Baca', 'reading'),
                      _buildFilterChip('Selesai', 'finished'),
                    ],
                  ),
                ),
              ],
            ),
          ),
          
          // Book Count
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${filteredBooks.length} buku',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.grey,
                  ),
                ),
                Text(
                  _getFilterText(),
                  style: TextStyle(
                    color: _getStatusColor(_selectedFilter),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 8),
          
          // Books List/Grid
          Expanded(
            child: isLoading
                ? const Center(child: CircularProgressIndicator())
                : filteredBooks.isEmpty
                    ? _buildEmptyState()
                    : isGridView ? _buildGridView() : _buildListView(),
          ),
        ],
      ),
      
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.library_books),
            label: 'Perpustakaan',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.edit_note),
            label: 'Update',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.insights),
            label: 'Statistik',
          ),
        ],
      ),
      
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => UpdateProgressPage(
                books: books,
                onProgressUpdated: _loadBooks,
              ),
            ),
          );
        },
        backgroundColor: const Color(0xFF6C63FF),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildFilterChip(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(right: 8.0),
      child: ChoiceChip(
        label: Text(label),
        selected: _selectedFilter == value,
        onSelected: (selected) {
          setState(() {
            _selectedFilter = value;
            _filterBooks(_searchController.text);
          });
        },
        selectedColor: _getStatusColor(value),
        labelStyle: TextStyle(
          color: _selectedFilter == value ? Colors.white : Colors.black,
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.menu_book,
            size: 64,
            color: Colors.grey.shade300,
          ),
          const SizedBox(height: 16),
          Text(
            _getEmptyMessage(),
            style: const TextStyle(
              fontSize: 16,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 8),
          if (_selectedFilter != 'all')
            ElevatedButton(
              onPressed: () {
                setState(() {
                  _selectedFilter = 'all';
                  _searchController.clear();
                  _filterBooks('');
                });
              },
              child: const Text('Lihat Semua Buku'),
            ),
        ],
      ),
    );
  }

  String _getEmptyMessage() {
    switch (_selectedFilter) {
      case 'unread':
        return 'Tidak ada buku yang belum dibaca';
      case 'reading':
        return 'Tidak ada buku sedang dibaca';
      case 'finished':
        return 'Belum ada buku selesai dibaca';
      default:
        return 'Belum ada buku di perpustakaan';
    }
  }

  String _getFilterText() {
    switch (_selectedFilter) {
      case 'unread': return 'Belum Dibaca';
      case 'reading': return 'Sedang Dibaca';
      case 'finished': return 'Selesai';
      default: return 'Semua Buku';
    }
  }

  Widget _buildListView() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: filteredBooks.length,
      itemBuilder: (context, index) {
        final book = filteredBooks[index];
        return _buildBookItem(book);
      },
    );
  }

  Widget _buildGridView() {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.8,
      ),
      itemCount: filteredBooks.length,
      itemBuilder: (context, index) {
        final book = filteredBooks[index];
        return _buildBookItem(book);
      },
    );
  }

  Widget _buildBookItem(Book book) {
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      elevation: 2,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => _showBookOptions(book),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Status Badge
              Align(
                alignment: Alignment.topRight,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _getStatusColor(book.status),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _getStatusText(book.status),
                    style: const TextStyle(
                      fontSize: 10,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              
              const SizedBox(height: 8),
              
              // Book Icon
              Center(
                child: Container(
                  width: 60,
                  height: 80,
                  decoration: BoxDecoration(
                    color: _getCategoryColor(book.category),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.book, size: 40, color: Colors.white),
                ),
              ),
              
              const SizedBox(height: 12),
              
              // Title
              Text(
                book.title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              
              const SizedBox(height: 4),
              
              // Author
              Text(
                book.author,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              
              const SizedBox(height: 8),
              
              // Progress (if reading)
              if (book.status == 'reading' && book.totalPages != null)
                Column(
                  children: [
                    LinearProgressIndicator(
                      value: book.progress,
                      backgroundColor: Colors.grey[200],
                      color: Colors.blue,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${((book.progress) * 100).toStringAsFixed(0)}% selesai',
                      style: const TextStyle(fontSize: 10),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _showBookOptions(Book book) {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.info),
              title: const Text('Detail Buku'),
              subtitle: Text('${book.title} - ${book.author}'),
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.edit, color: Colors.blue),
              title: const Text('Update Progress'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => UpdateProgressPage(
                      books: books,
                      selectedBook: book,
                      onProgressUpdated: _loadBooks,
                    ),
                  ),
                );
              },
            ),
            ListTile(
              leading: Icon(
                Icons.delete,
                color: Colors.red.shade400,
              ),
              title: const Text('Hapus Buku'),
              onTap: () {
                Navigator.pop(context);
                _deleteBook(book.id);
              },
            ),
          ],
        );
      },
    );
  }

  void _deleteBook(String id) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Buku'),
        content: const Text('Apakah Anda yakin ingin menghapus buku ini?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(
              foregroundColor: Colors.red,
            ),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      setState(() {
        books.removeWhere((book) => book.id == id);
        filteredBooks = List.from(books);
      });
      await StorageService.saveBooks(books);
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Buku berhasil dihapus'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'unread': return Colors.grey;
      case 'reading': return Colors.blue;
      case 'finished': return Colors.green;
      default: return Colors.grey;
    }
  }

  String _getStatusText(String status) {
    switch (status) {
      case 'unread': return 'Belum Baca';
      case 'reading': return 'Sedang Baca';
      case 'finished': return 'Selesai';
      default: return 'Unknown';
    }
  }

  Color _getCategoryColor(String category) {
    switch (category) {
      case 'Novel': return const Color(0xFF36D1DC);
      case 'Textbook': return const Color(0xFFFF6B6B);
      case 'Comic': return const Color(0xFF4ECDC4);
      default: return const Color(0xFF6C63FF);
    }
  }
}