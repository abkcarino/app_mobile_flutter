// lib/screens/search_screen.dart
import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/book_model.dart';
import '../widgets/book_card.dart';
import 'book_detail_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});
  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final ApiService api = ApiService();
  final TextEditingController controller = TextEditingController();
  List<Book> results = [];
  bool loading = false;
  String lastQuery = '';

  void _search(String q) async {
    if (q.trim().isEmpty) return;
    setState(() {
      loading = true;
      lastQuery = q;
      results = [];
    });
    try {
      final r = await api.searchBooks(q, limit: 40);
      setState(() => results = r);
    } catch (e) {
      // ignore
    } finally {
      setState(() => loading = false);
    }
  }

  Widget body() {
    if (loading) return const Center(child: CircularProgressIndicator());
    if (results.isEmpty) {
      return Center(child: Text(lastQuery.isEmpty ? 'Search for books' : 'No results for "$lastQuery"'));
    }
    return GridView.builder(
      padding: const EdgeInsets.all(12),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, childAspectRatio: 0.62, mainAxisSpacing: 12, crossAxisSpacing: 12),
      itemCount: results.length,
      itemBuilder: (context, i) {
        final b = results[i];
        return InkWell(
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => BookDetailScreen(book: b))),
          child: BookCard(book: b),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Search'),
        backgroundColor: Colors.transparent,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: controller,
              textInputAction: TextInputAction.search,
              onSubmitted: _search,
              decoration: InputDecoration(
                filled: true,
                fillColor: Colors.white10,
                prefixIcon: const Icon(Icons.search),
                hintText: 'Search by title or author',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                suffixIcon: IconButton(
                  onPressed: () { controller.clear(); setState(() { results = []; lastQuery = ''; }); },
                  icon: const Icon(Icons.clear),
                ),
              ),
            ),
          ),
          Expanded(child: body()),
        ],
      ),
    );
  }
}
