import 'package:flutter/material.dart';
import '../services/author_api_service.dart';

class AuthorDetailScreen extends StatefulWidget {
  final String authorName;
  const AuthorDetailScreen({Key? key, required this.authorName}) : super(key: key);

  @override
  State<AuthorDetailScreen> createState() => _AuthorDetailScreenState();
}

class _AuthorDetailScreenState extends State<AuthorDetailScreen> {
  final api = AuthorApiService();
  Map<String, dynamic>? authorData;
  List<dynamic> books = [];
  bool isLoading = true;
  bool hasError = false;

  @override
  void initState() {
    super.initState();
    _loadAuthor();
  }

  Future<void> _loadAuthor() async {
    try {
      final data = await api.getFullAuthorData(widget.authorName);
      if (data == null) {
        setState(() {
          hasError = true;
          isLoading = false;
        });
        return;
      }

      setState(() {
        authorData = data['author'];
        books = data['works'];
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        hasError = true;
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(widget.authorName)),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : hasError
          ? const Center(child: Text("Author not found or network error."))
          : SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // --- Author Photo ---
            if (authorData?['photos'] != null &&
                (authorData!['photos'] as List).isNotEmpty)
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  'https://covers.openlibrary.org/a/id/${authorData!['photos'][0]}-L.jpg',
                  height: 180,
                  fit: BoxFit.cover,
                ),
              )
            else
              Container(
                height: 180,
                width: 180,
                decoration: BoxDecoration(
                  color: Colors.grey[900],
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.person, size: 80, color: Colors.white54),
              ),

            const SizedBox(height: 16),

            // --- Author Name ---
            Text(
              authorData?['name'] ?? widget.authorName,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 12),

            // --- Biography ---
            if (authorData?['bio'] != null)
              Text(
                authorData!['bio'] is String
                    ? authorData!['bio']
                    : (authorData!['bio']['value'] ?? ''),
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              )
            else
              const Text(
                "No biography available.",
                style: TextStyle(color: Colors.grey),
              ),

            const SizedBox(height: 24),

            // --- Works ---
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "Books by this author:",
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 12),

            if (books.isEmpty)
              const Text("No books found.")
            else
              ListView.builder(
                physics: const NeverScrollableScrollPhysics(),
                shrinkWrap: true,
                itemCount: books.length,
                itemBuilder: (context, index) {
                  final b = books[index];
                  final title = b['title'] ?? "Untitled";
                  return Card(
                    color: theme.colorScheme.surfaceVariant,
                    margin: const EdgeInsets.symmetric(vertical: 6),
                    child: ListTile(
                      leading: const Icon(Icons.menu_book_rounded),
                      title: Text(title),
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}
