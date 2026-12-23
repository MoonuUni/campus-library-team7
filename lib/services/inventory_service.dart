import 'package:firebase_database/firebase_database.dart';

import '../core/app_exception.dart';
import '../models/book.dart';

/// Live stock at /books/{bookId}. Open Library knows titles, not how many
/// copies this library owns, so stock lives in Firebase.
class InventoryService {
  InventoryService._();
  static final InventoryService instance = InventoryService._();

  final DatabaseReference _books = FirebaseDatabase.instance.ref('books');

  /// Emits on every change; null when the library does not own the book.
  Stream<StockedBook?> watchBook(String bookId) async* {
    await for (final event in _books.child(bookId).onValue) {
      final value = event.snapshot.value;
      yield value is Map
          ? StockedBook.fromMap(bookId, Map<String, dynamic>.from(value))
          : null;
    }
  }

  /// Every book the library owns, sorted by title.
  Stream<List<StockedBook>> watchAll() async* {
    await for (final event in _books.onValue) {
      final items = [
        for (final child in event.snapshot.children)
          if (child.value is Map)
            StockedBook.fromMap(
              child.key!,
              Map<String, dynamic>.from(child.value as Map),
            ),
      ];
      items.sort((a, b) => a.book.title.compareTo(b.book.title));
      yield items;
    }
  }

  /// Librarian: sets how many copies the library owns. Copies already held or
  /// borrowed stay counted, so the new total cannot go below that number.
  Future<void> setTotal(Book book, int total) {
    return guardFirebase(() async {
      final result = await _books.child(book.id).runTransaction((current) {
        var inUse = 0;
        if (current is Map) {
          final stock =
              StockedBook.fromMap(book.id, Map<String, dynamic>.from(current));
          inUse = stock.total - stock.available;
        }
        if (total < inUse) return Transaction.abort();
        return Transaction.success({
          ...book.toMap(),
          'total': total,
          'available': total - inUse,
        });
      });
      if (!result.committed) {
        throw const AppException(
          'Tổng số không được nhỏ hơn số sách đang giữ và đang mượn.',
        );
      }
    });
  }
}
