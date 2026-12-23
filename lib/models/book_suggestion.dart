/// A reader's request to buy a book, stored at /suggestions/{id}.
class BookSuggestion {
  final String title;
  final String author;
  final String reason;
  final String readerName;
  final DateTime createdAt;

  const BookSuggestion({
    required this.title,
    required this.author,
    required this.reason,
    required this.readerName,
    required this.createdAt,
  });

  factory BookSuggestion.fromMap(Map<String, dynamic> map) {
    return BookSuggestion(
      title: map['title'] as String? ?? '',
      author: map['author'] as String? ?? '',
      reason: map['reason'] as String? ?? '',
      readerName: map['readerName'] as String? ?? '',
      createdAt: DateTime.fromMillisecondsSinceEpoch(
        (map['createdAt'] as num?)?.toInt() ?? 0,
      ),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'author': author,
      'reason': reason,
      'readerName': readerName,
      'createdAt': createdAt.millisecondsSinceEpoch,
    };
  }
}
