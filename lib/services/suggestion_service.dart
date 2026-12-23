import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

import '../core/app_exception.dart';
import '../models/book_suggestion.dart';
import 'api_client.dart';

/// Purchase suggestions through the Realtime Database REST API
/// (database URL + ".json"), so the app also demonstrates HTTP POST.
class SuggestionService {
  /// The ID token tells the security rules who is calling.
  static Future<Uri> _uri() async {
    final databaseUrl = Firebase.app().options.databaseURL;
    if (databaseUrl == null) {
      throw const AppException(
        'Thiếu databaseURL. Hãy chạy lại flutterfire configure.',
      );
    }
    final String? token;
    try {
      token = await FirebaseAuth.instance.currentUser?.getIdToken();
    } on FirebaseException {
      throw const AppException('Không xác thực được. Hãy kiểm tra mạng.');
    }
    if (token == null) throw const AppException('Bạn chưa đăng nhập.');
    return Uri.parse('$databaseUrl/suggestions.json')
        .replace(queryParameters: {'auth': token});
  }

  /// HTTP POST: the server creates the id.
  static Future<void> submit(BookSuggestion suggestion) async {
    await ApiClient.postJson(await _uri(), {
      ...suggestion.toMap(),
      'uid': FirebaseAuth.instance.currentUser!.uid,
    });
  }

  /// HTTP GET, librarians only (enforced by the rules). Newest first.
  static Future<List<BookSuggestion>> getAll() async {
    final data = await ApiClient.getJson(await _uri());
    if (data is! Map) return []; // null when there are no suggestions yet
    final items = data.values
        .map((e) => BookSuggestion.fromMap(Map<String, dynamic>.from(e as Map)))
        .toList();
    items.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return items;
  }
}
