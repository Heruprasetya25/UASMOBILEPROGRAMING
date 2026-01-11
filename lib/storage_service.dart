import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'book_model.dart';

class StorageService {
  static const String _booksKey = 'books_data';
  static const String _userKey = 'user_logged_in';

  // Save books list
  static Future<void> saveBooks(List<Book> books) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final booksJson = books.map((book) => book.toMap()).toList();
      final jsonString = jsonEncode(booksJson);
      await prefs.setString(_booksKey, jsonString);
    } catch (e) {
      print('Error saving books: $e');
    }
  }

  // Load books list
  static Future<List<Book>> loadBooks() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final booksJson = prefs.getString(_booksKey);
      
      if (booksJson == null || booksJson.isEmpty) {
        return [];
      }
      
      final List<dynamic> booksList = jsonDecode(booksJson);
      return booksList.map((item) => Book.fromMap(item)).toList();
    } catch (e) {
      print('Error loading books: $e');
      return [];
    }
  }

  // Login status
  static Future<void> setLoggedIn(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_userKey, value);
  }

  static Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_userKey) ?? false;
  }

  // Clear all data (optional)
  static Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_booksKey);
    await prefs.remove(_userKey);
  }
}