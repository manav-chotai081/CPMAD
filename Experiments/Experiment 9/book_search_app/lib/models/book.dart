class Book {
  final String title;
  final String author;
  final String firstPublishYear;

  Book({
    required this.title,
    required this.author,
    required this.firstPublishYear,
  });

  factory Book.fromJson(Map<String, dynamic> json) {
    String authorName = 'Unknown Author';
    if (json['author_name'] is List && (json['author_name'] as List).isNotEmpty) {
      authorName = (json['author_name'] as List).first.toString();
    }

    return Book(
      title: (json['title'] ?? 'Untitled').toString(),
      author: authorName,
      firstPublishYear: (json['first_publish_year'] ?? 'N/A').toString(),
    );
  }
}

