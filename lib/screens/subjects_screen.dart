// lib/screens/subjects_screen.dart
import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/book_model.dart';
import '../widgets/book_card.dart';
import 'book_detail_screen.dart';

class SubjectsScreen extends StatefulWidget {
  const SubjectsScreen({super.key});
  @override
  State<SubjectsScreen> createState() => _SubjectsScreenState();
}

class _SubjectsScreenState extends State<SubjectsScreen> {
  final ApiService api = ApiService();
  final List<String> subjects = ['science', 'art', 'history', 'technology', 'romance', 'fantasy'];
  String active = 'science';
  List<Book> books = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _load(active);
  }

  Future<void> _load(String s) async {
    setState(() { loading = true; active = s; books = []; });
    try {
      final r = await api.getBooksBySubject(s, limit: 24);
      setState(() => books = r);
    } catch (e) {
      setState(() => books = []);
    } finally {
      setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Subjects'),
        backgroundColor: Colors.transparent,
      ),
      body: Column(
        children: [
          SizedBox(
            height: 56,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              scrollDirection: Axis.horizontal,
              itemBuilder: (context, i) {
                final s = subjects[i];
                final selected = s == active;
                return GestureDetector(
                  onTap: () => _load(s),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: selected ? Colors.deepPurple : Colors.white10,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(child: Text(s.replaceAll('_', ' ').toUpperCase())),
                  ),
                );
              },
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemCount: subjects.length,
            ),
          ),
          Expanded(
            child: loading
                ? const Center(child: CircularProgressIndicator())
                : GridView.builder(
              padding: const EdgeInsets.all(12),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, childAspectRatio: 0.62, mainAxisSpacing: 12, crossAxisSpacing: 12),
              itemCount: books.length,
              itemBuilder: (context, i) {
                final b = books[i];
                return InkWell(
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => BookDetailScreen(book: b))),
                  child: BookCard(book: b),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
