import 'package:flutter/material.dart';
import 'book_model.dart';
import 'storage_service.dart';

class StatsPage extends StatelessWidget {
  const StatsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Statistik Membaca'),
      ),
      body: FutureBuilder<List<Book>>(
        future: StorageService.loadBooks(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          
          final books = snapshot.data ?? [];
          if (books.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.analytics,
                    size: 64,
                    color: Colors.grey.shade300,
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Belum ada data statistik',
                    style: TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                  const SizedBox(height: 8),
                  const Text('Tambahkan buku dan mulai membaca!'),
                ],
              ),
            );
          }
          
          final totalBooks = books.length;
          final finishedBooks = books.where((b) => b.status == 'finished').length;
          final readingBooks = books.where((b) => b.status == 'reading').length;
          final unreadBooks = books.where((b) => b.status == 'unread').length;
          
          // Total pages read
          int totalPagesRead = 0;
          for (var book in books.where((b) => b.status == 'finished')) {
            totalPagesRead += book.totalPages ?? 0;
          }
          for (var book in books.where((b) => b.status == 'reading')) {
            totalPagesRead += book.pagesRead ?? 0;
          }
          
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // Overview Card
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        const Text(
                          'Ringkasan Membaca',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 20),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _buildStatItem(
                              'Total Buku',
                              '$totalBooks',
                              Icons.library_books,
                              Colors.blue,
                            ),
                            _buildStatItem(
                              'Selesai',
                              '$finishedBooks',
                              Icons.check_circle,
                              Colors.green,
                            ),
                            _buildStatItem(
                              'Sedang Baca',
                              '$readingBooks',
                              Icons.autorenew,
                              Colors.orange,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                
                const SizedBox(height: 16),
                
                // Progress Chart
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Progress Membaca',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 20),
                        
                        // Progress bars
                        _buildProgressBar('Selesai', finishedBooks, totalBooks, Colors.green),
                        _buildProgressBar('Sedang Baca', readingBooks, totalBooks, Colors.blue),
                        _buildProgressBar('Belum Baca', unreadBooks, totalBooks, Colors.grey),
                        
                        const SizedBox(height: 20),
                        
                        // Pages read
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Total halaman dibaca:'),
                            Text(
                              '$totalPagesRead halaman',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                
                const SizedBox(height: 16),
                
                // Reading Streak
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Target Membaca',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 10),
                        const Text('Target bulan ini: 5 buku'),
                        const SizedBox(height: 10),
                        LinearProgressIndicator(
                          value: finishedBooks / 5.0,
                          backgroundColor: Colors.grey[200],
                          color: Colors.purple,
                        ),
                        const SizedBox(height: 10),
                        Text('$finishedBooks dari 5 buku selesai'),
                        const SizedBox(height: 20),
                        ElevatedButton(
                          onPressed: () {
                            // Set target
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Fitur atur target akan datang!'),
                              ),
                            );
                          },
                          child: const Text('Atur Target'),
                        ),
                      ],
                    ),
                  ),
                ),
                
                const SizedBox(height: 16),
                
                // Recent Activity
                if (books.any((b) => b.status == 'finished' || b.status == 'reading'))
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Aktivitas Terakhir',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 10),
                          ...books
                              .where((b) => b.status == 'finished' || b.status == 'reading')
                              .take(3)
                              .map((book) => ListTile(
                                    leading: Icon(
                                      book.status == 'finished'
                                          ? Icons.check_circle
                                          : Icons.autorenew,
                                      color: book.status == 'finished'
                                          ? Colors.green
                                          : Colors.blue,
                                    ),
                                    title: Text(book.title),
                                    subtitle: Text(
                                      book.status == 'finished'
                                          ? 'Selesai dibaca'
                                          : 'Sedang dibaca - ${((book.progress) * 100).toStringAsFixed(0)}%',
                                    ),
                                  )),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon, Color color) {
    return Column(
      children: [
        Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: color.withOpacity(0.2),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: color),
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: const TextStyle(color: Colors.grey),
        ),
      ],
    );
  }

  Widget _buildProgressBar(String label, int count, int total, Color color) {
    // FIXED: Pastikan tidak ada pembagian dengan 0
    final percentage = total > 0 ? count / total : 0.0;
    
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label),
              Text(
                total > 0 
                  ? '$count buku (${(percentage * 100).toStringAsFixed(0)}%)'
                  : '$count buku',
              ),
            ],
          ),
          const SizedBox(height: 4),
          LinearProgressIndicator(
            value: percentage,
            backgroundColor: Colors.grey[200],
            color: color,
          ),
        ],
      ),
    );
  }
}