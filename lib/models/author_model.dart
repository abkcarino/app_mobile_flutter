class Author {
  final String name;
  final String? bio;
  final String? birthDate;
  final List<String>? topWorks;

  Author({
    required this.name,
    this.bio,
    this.birthDate,
    this.topWorks,
  });

  factory Author.fromJson(Map<String, dynamic> json) {
    String? bio;
    if (json['bio'] != null) {
      if (json['bio'] is String) bio = json['bio'];
      else if (json['bio'] is Map && json['bio']['value'] != null) bio = json['bio']['value'];
    }

    List<String>? top;
    if (json['top_works'] != null && json['top_works'] is List) {
      top = (json['top_works'] as List).map((e) => e.toString()).toList();
    }

    return Author(
      name: json['name'] ?? 'Unknown',
      bio: bio,
      birthDate: json['birth_date'],
      topWorks: top,
    );
  }
}
