class Book {
  String id;
  String title;
  String author;
  String category;
  String status; // "unread", "reading", "finished"
  DateTime dateAdded;
  int? totalPages;
  int? pagesRead;
  DateTime? startDate;
  DateTime? finishDate;

  Book({
    required this.id,
    required this.title,
    required this.author,
    required this.category,
    required this.status,
    required this.dateAdded,
    this.totalPages,
    this.pagesRead,
    this.startDate,
    this.finishDate,
  });

  // Progress membaca (0-1)
  double get progress {
    if (status == "unread") return 0.0;
    if (status == "finished") return 1.0;
    if (totalPages != null && pagesRead != null && totalPages! > 0) {
      return pagesRead! / totalPages!;
    }
    return 0.0;
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'author': author,
      'category': category,
      'status': status,
      'dateAdded': dateAdded.toIso8601String(),
      'totalPages': totalPages,
      'pagesRead': pagesRead,
      'startDate': startDate?.toIso8601String(),
      'finishDate': finishDate?.toIso8601String(),
    };
  }

  factory Book.fromMap(Map<String, dynamic> map) {
    return Book(
      id: map['id'] ?? '',
      title: map['title'] ?? '',
      author: map['author'] ?? '',
      category: map['category'] ?? 'Novel',
      status: map['status'] ?? 'unread',
      dateAdded: map['dateAdded'] != null
          ? DateTime.parse(map['dateAdded'])
          : DateTime.now(),
      totalPages: map['totalPages'],
      pagesRead: map['pagesRead'],
      startDate: map['startDate'] != null
          ? DateTime.parse(map['startDate'])
          : null,
      finishDate: map['finishDate'] != null
          ? DateTime.parse(map['finishDate'])
          : null,
    );
  }
}