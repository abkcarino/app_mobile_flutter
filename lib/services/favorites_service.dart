import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/book_model.dart';

class FavoritesService {
  static const _key = 'bookverse_favorites';

  /// Récupère tous les livres favoris depuis le stockage local
  Future<List<Book>> getFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return [];
    try {
      final List decoded = jsonDecode(raw) as List;
      return decoded
          .map((e) => Book.fromStoredJson(Map<String, dynamic>.from(e)))
          .toList();
    } catch (e) {
      return [];
    }
  }

  /// Sauvegarde la liste des livres favoris
  Future<void> saveFavorites(List<Book> books) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(books.map((b) => b.toJson()).toList());
    await prefs.setString(_key, encoded);
  }

  /// Ajoute un livre aux favoris
  Future<void> addFavorite(Book book) async {
    final favs = await getFavorites();
    if (favs.any((b) => b.workKey == book.workKey)) return;
    favs.insert(0, book);
    await saveFavorites(favs);
  }

  /// Supprime un livre des favoris
  Future<void> removeFavorite(String workKey) async {
    final favs = await getFavorites();
    favs.removeWhere((b) => b.workKey == workKey);
    await saveFavorites(favs);
  }

  /// Vérifie si un livre est favori
  Future<bool> isFavorite(String workKey) async {
    final favs = await getFavorites();
    return favs.any((b) => b.workKey == workKey);
  }

  /// Ajoute ou supprime un livre des favoris (toggle)
  Future<void> toggleFavorite(Book book) async {
    final favs = await getFavorites();
    final exists = favs.any((b) => b.workKey == book.workKey);
    if (exists) {
      favs.removeWhere((b) => b.workKey == book.workKey);
    } else {
      favs.insert(0, book);
    }
    await saveFavorites(favs);
  }
}
