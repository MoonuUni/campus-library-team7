/// A title in the catalogue. [id] is the Open Library work id (e.g. OL45804W);
/// the same id is the key in Firebase (/books/{id}) and in SQLite.
class Book {
  final String id;
  final String title;
  final String author;
  final String publisher;
  final int? year;
  final int? coverId;

  const Book({
    required this.id,
    required this.title,
    required this.author,
    this.publisher = '',
    this.year,
    this.coverId,
  });

  /// Cover image URL, or null when Open Library has no cover.
  String? get coverUrl => coverId == null
      ? null
      : 'https://covers.openlibrary.org/b/id/$coverId-M.jpg';

  /// One item of `docs` in the search.json response.
  factory Book.fromOpenLibrary(Map<String, dynamic> json) {
    String firstOf(String key, String fallback) {
      final value = json[key];
      return value is List && value.isNotEmpty ? '${value.first}' : fallback;
    }

    return Book(
      id: (json['key'] as String).split('/').last,
      title: json['title'] as String? ?? 'Không có tên',
      author: firstOf('author_name', 'Không rõ tác giả'),
      publisher: firstOf('publisher', ''),
      year: (json['first_publish_year'] as num?)?.toInt(),
      coverId: (json['cover_i'] as num?)?.toInt(),
    );
  }

  factory Book.fromMap(String id, Map<String, dynamic> map) {
    return Book(
      id: id,
      title: map['title'] as String? ?? '',
      author: map['author'] as String? ?? '',
      publisher: map['publisher'] as String? ?? '',
      year: (map['year'] as num?)?.toInt(),
      coverId: (map['coverId'] as num?)?.toInt(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'author': author,
      'publisher': publisher,
      'year': year,
      'coverId': coverId,
    };
  }
}

/// A book the library owns: catalogue data plus live stock numbers.
class StockedBook {
  final Book book;
  final int total;
  final int available;

  const StockedBook({
    required this.book,
    required this.total,
    required this.available,
  });

  factory StockedBook.fromMap(String id, Map<String, dynamic> map) {
    return StockedBook(
      book: Book.fromMap(id, map),
      total: (map['total'] as num?)?.toInt() ?? 0,
      available: (map['available'] as num?)?.toInt() ?? 0,
    );
  }
}
