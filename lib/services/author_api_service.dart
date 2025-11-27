import 'dart:convert';
import 'package:http/http.dart' as http;

class AuthorApiService {
  static const String base = "https://openlibrary.org";

  /// 🔍 Recherche un auteur par nom et retourne son "key" (ex: /authors/OL23919A)
  Future<String?> findAuthorKey(String authorName) async {
    final uri = Uri.parse('$base/search/authors.json?q=${Uri.encodeComponent(authorName)}');
    final res = await http.get(uri);
    if (res.statusCode != 200) return null;

    final data = jsonDecode(res.body);
    if (data['docs'] == null || (data['docs'] as List).isEmpty) return null;

    return data['docs'][0]['key'];
  }

  /// 📘 Récupère les détails de l'auteur
  Future<Map<String, dynamic>?> getAuthorDetails(String authorKey) async {
    var key = authorKey;
    if (key.startsWith('/authors/')) key = key.replaceFirst('/authors/', '');
    final uri = Uri.parse('$base/authors/$key.json');
    final res = await http.get(uri);

    if (res.statusCode == 200) {
      return jsonDecode(res.body);
    }
    return null;
  }

  /// 📚 Récupère les livres de l'auteur
  Future<List<Map<String, dynamic>>> getAuthorWorks(String authorKey) async {
    var key = authorKey;
    if (key.startsWith('/authors/')) key = key.replaceFirst('/authors/', '');
    final uri = Uri.parse('$base/authors/$key/works.json');
    final res = await http.get(uri);

    if (res.statusCode == 200) {
      final data = jsonDecode(res.body);
      final entries = (data['entries'] as List?) ?? [];
      return entries.map((e) => Map<String, dynamic>.from(e)).toList();
    }
    return [];
  }

  /// 🚀 Combine tout : recherche auteur → détails + livres
  Future<Map<String, dynamic>?> getFullAuthorData(String authorName) async {
    final key = await findAuthorKey(authorName);
    if (key == null) return null;

    final author = await getAuthorDetails(key);
    final works = await getAuthorWorks(key);

    return {
      'author': author,
      'works': works,
    };
  }
}
