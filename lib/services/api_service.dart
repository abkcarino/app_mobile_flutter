import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/book_model.dart';
import '../models/author_model.dart';

class ApiService {
  static const String base = 'https://openlibrary.org';

  /// 🔎 Search books by query
  Future<List<Book>> searchBooks(String query, {int limit = 20}) async {
    final uri = Uri.parse('$base/search.json?q=${Uri.encodeComponent(query)}&limit=$limit');
    final res = await http.get(uri);
    if (res.statusCode == 200) {
      final data = jsonDecode(res.body);
      final docs = (data['docs'] as List<dynamic>?) ?? [];
      return docs.map((d) => Book.fromJson(d as Map<String, dynamic>)).toList();
    } else {
      throw Exception('Search failed');
    }
  }

  /// 📚 Get "initial" books for home (popular)
  Future<List<Book>> getInitialBooks({int limit = 20}) async {
    final uri = Uri.parse('$base/subjects/popular.json?limit=$limit');
    final res = await http.get(uri);
    if (res.statusCode == 200) {
      final data = jsonDecode(res.body);
      final works = (data['works'] as List<dynamic>?) ?? [];
      return works.map((w) => Book.fromSubjectJson(w as Map<String, dynamic>)).toList();
    } else {
      return searchBooks('bestseller', limit: limit);
    }
  }

  /// 📖 Fetch a specific book (work or edition)
  Future<Map<String, dynamic>> fetchBookDetails(String workKey) async {
    var key = workKey;
    if (key.startsWith('/works/')) key = key.replaceFirst('/works/', '');
    final uri = Uri.parse('$base/works/$key.json');
    final res = await http.get(uri);

    if (res.statusCode == 200) {
      final data = jsonDecode(res.body);
      return data as Map<String, dynamic>;
    } else {
      throw Exception('Failed to load book details');
    }
  }

  /// 👨‍💼 Fetch author details
  Future<Map<String, dynamic>> fetchAuthorDetails(String authorKey) async {
    var key = authorKey;
    if (key.startsWith('/authors/')) key = key.replaceFirst('/authors/', '');
    final uri = Uri.parse('$base/authors/$key.json');
    final res = await http.get(uri);

    if (res.statusCode == 200) {
      final data = jsonDecode(res.body);
      return data as Map<String, dynamic>;
    } else {
      throw Exception('Failed to load author details');
    }
  }

  /// 📚 Fetch works of an author
  Future<List<Map<String, dynamic>>> fetchAuthorWorks(String authorKey, {int limit = 20}) async {
    var key = authorKey;
    if (key.startsWith('/authors/')) key = key.replaceFirst('/authors/', '');
    final uri = Uri.parse('$base/authors/$key/works.json?limit=$limit');
    final res = await http.get(uri);

    if (res.statusCode == 200) {
      final data = jsonDecode(res.body);
      final entries = (data['entries'] as List<dynamic>?) ?? [];
      return entries.map((e) => e as Map<String, dynamic>).toList();
    } else {
      throw Exception('Failed to load author works');
    }
  }

  /// 📚 Get books by subject
  Future<List<Book>> getBooksBySubject(String subject, {int limit = 20}) async {
    final uri = Uri.parse('$base/subjects/${Uri.encodeComponent(subject)}.json?limit=$limit');
    final res = await http.get(uri);
    if (res.statusCode == 200) {
      final data = jsonDecode(res.body);
      final works = (data['works'] as List<dynamic>?) ?? [];
      return works.map((w) => Book.fromSubjectJson(w as Map<String, dynamic>)).toList();
    } else {
      throw Exception('Failed to load subject');
    }
  }

  /// 🔄 Recent changes (optional feature)
  Future<List<Map<String, dynamic>>> fetchRecentChanges({int limit = 10}) async {
    final uri = Uri.parse('$base/recentchanges.json?limit=$limit');
    final res = await http.get(uri);
    if (res.statusCode == 200) {
      final data = jsonDecode(res.body);
      return (data as List<dynamic>).cast<Map<String, dynamic>>();
    } else {
      throw Exception('Failed to load recent changes');
    }
  }

  /// 🧩 Get book cover image URL
  String getCoverUrl(dynamic coverId, {String size = 'L'}) {
    if (coverId == null) return 'https://via.placeholder.com/300x400?text=No+Cover';
    return 'https://covers.openlibrary.org/b/id/$coverId-$size.jpg';
  }
}
