import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/book_model.dart';

class BookApiService {
  static const String baseUrl = 'https://openlibrary.org';

  Future<List<Book>> searchBooks(String query) async {
    final response = await http.get(Uri.parse('$baseUrl/search.json?q=$query'));
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final List docs = data['docs'];
      return docs.map((json) => Book.fromJson(json)).toList();
    } else {
      throw Exception('Failed to search books');
    }
  }

  Future<List<Book>> getRecentBooks() async {
    final response = await http.get(Uri.parse('$baseUrl/recentchanges.json?limit=20'));
    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);
      final List<Book> books = [];
      for (var change in data) {
        final workKey = change['data']?['key'];
        if (workKey != null && workKey.startsWith('/works/')) {
          final book = await getBookByWorkKey(workKey);
          if (book != null) books.add(book);
        }
      }
      return books;
    } else {
      throw Exception('Failed to load recent books');
    }
  }

  Future<Book?> getBookByWorkKey(String key) async {
    final response = await http.get(Uri.parse('$baseUrl$key.json'));
    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);
      return Book.fromJson({
        'title': json['title'],
        'author_name': [json['authors'] != null && json['authors'].isNotEmpty
            ? json['authors'][0]['author']['key']
            : 'Unknown'],
        'cover_i': json['covers'] != null ? json['covers'][0] : null,
        'key': json['key']
      });
    }
    return null;
  }

  Future<List<Book>> getBooksBySubject(String subject) async {
    final response = await http.get(Uri.parse('$baseUrl/subjects/$subject.json?limit=20'));
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final List works = data['works'];
      return works.map((json) => Book.fromSubjectJson(json)).toList();
    } else {
      throw Exception('Failed to load subject books');
    }
  }
}
