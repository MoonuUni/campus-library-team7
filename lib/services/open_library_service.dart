import '../models/book.dart';
import 'api_client.dart';

/// Book catalogue from the public Open Library REST API (no API key).
class OpenLibraryService {
  static const int pageSize = 20;

  // Open Library asks apps to identify themselves; identified apps get a
  // higher rate limit. TODO(catalog): put the group's contact email here.
  static const Map<String, String> _headers = {
    'User-Agent': 'CampusLibrary/1.0 (student project)',
  };

  /// [page] starts at 1.
  static Future<List<Book>> search(String query, {int page = 1}) async {
    final uri = Uri.https('openlibrary.org', '/search.json', {
      'q': query,
      'page': '$page',
      'limit': '$pageSize',
      'fields': 'key,title,author_name,publisher,first_publish_year,cover_i',
    });
    final data =
        await ApiClient.getJson(uri, headers: _headers) as Map<String, dynamic>;
    final docs = data['docs'] as List<dynamic>? ?? const [];
    return docs
        .cast<Map<String, dynamic>>()
        .map(Book.fromOpenLibrary)
        .toList();
  }
}
