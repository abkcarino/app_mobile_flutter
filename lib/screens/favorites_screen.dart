// lib/screens/favorites_screen.dart
import 'package:flutter/material.dart';
import '../services/favorites_service.dart';
import '../models/book_model.dart';
import '../widgets/book_card.dart';
import 'book_detail_screen.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});
  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  final FavoritesService fav = FavoritesService();
  List<Book> favorites = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => loading = true);
    favorites = await fav.getFavorites();
    setState(() => loading = false);
  }

  Future<void> _remove(Book b) async {
    await fav.removeFavorite(b.workKey);
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Library'),
        backgroundColor: Colors.transparent,
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : favorites.isEmpty
          ? const Center(child: Text('No favorite books yet.'))
          : GridView.builder(
        padding: const EdgeInsets.all(12),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, childAspectRatio: 0.62, mainAxisSpacing: 12, crossAxisSpacing: 12),
        itemCount: favorites.length,
        itemBuilder: (context, i) {
          final b = favorites[i];
          return Stack(
            children: [
              InkWell(
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => BookDetailScreen(book: b))).then((_) => _load()),
                child: BookCard(book: b),
              ),
              Positioned(
                top: 8,
                right: 8,
                child: GestureDetector(
                  onTap: () => _remove(b),
                  child: Container(
                    decoration: const BoxDecoration(shape: BoxShape.circle, color: Colors.black54),
                    padding: const EdgeInsets.all(6),
                    child: const Icon(Icons.delete, size: 18, color: Colors.redAccent),
                  ),
                ),
              )
            ],
          );
        },
      ),
    );
  }
}
