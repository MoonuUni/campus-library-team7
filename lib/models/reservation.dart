import 'book.dart';

/// A hold stored at /reservations/{uid}/{bookId}.
/// Using bookId as the key means one reader can hold a title only once.
class Reservation {
  final String uid;
  final Book book;
  final String readerName;
  final DateTime createdAt;
  final DateTime expiresAt;

  const Reservation({
    required this.uid,
    required this.book,
    required this.readerName,
    required this.createdAt,
    required this.expiresAt,
  });

  bool isExpired(DateTime now) => now.isAfter(expiresAt);

  factory Reservation.fromMap(
    String uid,
    String bookId,
    Map<String, dynamic> map,
  ) {
    return Reservation(
      uid: uid,
      book: Book.fromMap(
        bookId,
        Map<String, dynamic>.from(map['book'] as Map? ?? const {}),
      ),
      readerName: map['readerName'] as String? ?? '',
      createdAt: DateTime.fromMillisecondsSinceEpoch(
        (map['createdAt'] as num).toInt(),
      ),
      expiresAt: DateTime.fromMillisecondsSinceEpoch(
        (map['expiresAt'] as num).toInt(),
      ),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'book': book.toMap(),
      'readerName': readerName,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'expiresAt': expiresAt.millisecondsSinceEpoch,
    };
  }
}
