class Book {
  final String title;
  final String author;
  final int? coverId;
  final String workKey;
  final String? authorKey;
  final int? firstPublishYear;

  Book({
    required this.title,
    required this.author,
    this.coverId,
    required this.workKey,
    this.authorKey,
    this.firstPublishYear,
  });

  factory Book.fromJson(Map<String, dynamic> json) {
    // Works from search.json and subjects endpoints
    String author = 'Unknown Author';
    if (json['author_name'] != null && (json['author_name'] as List).isNotEmpty) {
      author = json['author_name'][0].toString();
    } else if (json['authors'] != null && (json['authors'] as List).isNotEmpty) {
      // subject/work representation
      final a = json['authors'][0];
      if (a is Map && a['name'] != null) author = a['name'];
    } else if (json['author'] != null) {
      author = json['author'].toString();
    }

    return Book(
      title: json['title']?.toString() ?? 'No Title',
      author: author,
      coverId: json['cover_i'] ?? json['cover_id'],
      workKey: json['key']?.toString() ?? '',
      authorKey: (json['author_key'] != null && (json['author_key'] as List).isNotEmpty)
          ? json['author_key'][0].toString()
          : (json['authors'] != null && (json['authors'] as List).isNotEmpty && json['authors'][0] is Map && json['authors'][0]['key'] != null)
          ? (json['authors'][0]['key'] as String).replaceFirst('/authors/', '')
          : null,
      firstPublishYear: json['first_publish_year'] is int ? json['first_publish_year'] : (json['first_publish_year'] is String ? int.tryParse(json['first_publish_year']) : null),
    );
  }

  factory Book.fromStoredJson(Map<String, dynamic> json) {
    return Book(
      title: json['title'] ?? 'No Title',
      author: json['author'] ?? 'Unknown Author',
      coverId: json['coverId'],
      workKey: json['workKey'] ?? '',
      authorKey: json['authorKey'],
      firstPublishYear: json['firstPublishYear'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'author': author,
      'coverId': coverId,
      'workKey': workKey,
      'authorKey': authorKey,
      'firstPublishYear': firstPublishYear,
    };
  }

  String get coverUrl {
    if (coverId != null) {
      return 'https://covers.openlibrary.org/b/id/$coverId-L.jpg';
    }
    // placeholder (dark-friendly)
    return 'https://via.placeholder.com/200x300/121212/FFFFFF?text=No+Cover';
  }

  factory Book.fromSubjectJson(Map<String, dynamic> json) {
    return Book(
      title: json['title']?.toString() ?? 'No Title',
      author: (json['authors'] != null && (json['authors'] as List).isNotEmpty)
          ? (json['authors'][0] is Map ? json['authors'][0]['name'] : json['authors'][0].toString())
          : 'Unknown Author',
      coverId: json['cover_id'] ?? (json['covers'] != null && (json['covers'] as List).isNotEmpty ? json['covers'][0] : null),
      workKey: json['key']?.toString() ?? '',
      authorKey: (json['authors'] != null && (json['authors'] as List).isNotEmpty && json['authors'][0] is Map && json['authors'][0]['key'] != null)
          ? (json['authors'][0]['key'] as String).replaceFirst('/authors/', '')
          : null,
      firstPublishYear: json['first_publish_year'],
    );
  }

}
