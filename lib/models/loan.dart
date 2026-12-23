import 'book.dart';

class LoanSource {
  /// Created by a librarian, synced from Firebase.
  static const String library = 'library';

  /// Typed in by the reader, only on this phone.
  static const String manual = 'manual';
}

/// A borrowed book. Firebase: /loans/{uid}/{id}. SQLite: tables loans + books.
class Loan {
  final String id;
  final String uid;
  final Book book;
  final String readerName;
  final DateTime borrowedAt;
  final DateTime dueAt;
  final DateTime? returnedAt;

  /// SQLite only: where the row came from and the reader's private note.
  final String source;
  final String note;

  const Loan({
    required this.id,
    required this.uid,
    required this.book,
    this.readerName = '',
    required this.borrowedAt,
    required this.dueAt,
    this.returnedAt,
    this.source = LoanSource.library,
    this.note = '',
  });

  bool get isReturned => returnedAt != null;

  bool isOverdue(DateTime now) => !isReturned && now.isAfter(dueAt);

  static DateTime? _date(Object? millis) => millis == null
      ? null
      : DateTime.fromMillisecondsSinceEpoch((millis as num).toInt());

  factory Loan.fromFirebase(String uid, String id, Map<String, dynamic> map) {
    return Loan(
      id: id,
      uid: uid,
      book: Book.fromMap(
        map['bookId'] as String,
        Map<String, dynamic>.from(map['book'] as Map? ?? const {}),
      ),
      readerName: map['readerName'] as String? ?? '',
      borrowedAt: _date(map['borrowedAt'])!,
      dueAt: _date(map['dueAt'])!,
      returnedAt: _date(map['returnedAt']),
    );
  }

  Map<String, dynamic> toFirebase() {
    return {
      'bookId': book.id,
      'book': book.toMap(),
      'readerName': readerName,
      'borrowedAt': borrowedAt.millisecondsSinceEpoch,
      'dueAt': dueAt.millisecondsSinceEpoch,
      'returnedAt': returnedAt?.millisecondsSinceEpoch,
    };
  }

  /// A row of the JOIN query in LocalDatabase.getLoans.
  factory Loan.fromRow(Map<String, dynamic> row) {
    return Loan(
      id: row['id'] as String,
      uid: row['uid'] as String,
      book: Book(
        id: row['book_id'] as String,
        title: row['title'] as String,
        author: row['author'] as String,
        publisher: row['publisher'] as String,
        year: row['year'] as int?,
        coverId: row['cover_id'] as int?,
      ),
      borrowedAt: _date(row['borrowed_at'])!,
      dueAt: _date(row['due_at'])!,
      returnedAt: _date(row['returned_at']),
      source: row['source'] as String,
      note: row['note'] as String,
    );
  }
}
