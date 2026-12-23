import 'package:campus_library/core/formatters.dart';
import 'package:campus_library/models/book.dart';
import 'package:campus_library/models/loan.dart';
import 'package:campus_library/models/reservation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const book = Book(id: 'OL1W', title: 'Dart', author: 'An', coverId: 7);
  final day = DateTime(2027, 1, 10);

  test('Book.fromOpenLibrary reads one search result', () {
    final parsed = Book.fromOpenLibrary({
      'key': '/works/OL45804W',
      'title': 'Fantastic Mr Fox',
      'author_name': ['Roald Dahl', 'Someone Else'],
      'first_publish_year': 1970,
      'cover_i': 6498519,
    });
    expect(parsed.id, 'OL45804W');
    expect(parsed.author, 'Roald Dahl');
    expect(parsed.publisher, '');
    expect(parsed.coverUrl, endsWith('/6498519-M.jpg'));
  });

  test('Book.fromOpenLibrary survives missing fields', () {
    final parsed = Book.fromOpenLibrary({'key': '/works/OL2W'});
    expect(parsed.author, 'Không rõ tác giả');
    expect(parsed.year, isNull);
    expect(parsed.coverUrl, isNull);
  });

  test('Loan is overdue only after the due date and before return', () {
    Loan loan({DateTime? returnedAt}) => Loan(
          id: 'l1',
          uid: 'u1',
          book: book,
          borrowedAt: day.subtract(const Duration(days: 14)),
          dueAt: day,
          returnedAt: returnedAt,
        );
    final later = day.add(const Duration(days: 1));
    expect(loan().isOverdue(day), isFalse);
    expect(loan().isOverdue(later), isTrue);
    expect(loan(returnedAt: later).isOverdue(later), isFalse);
  });

  test('Loan and Reservation survive a Firebase round trip', () {
    final loan = Loan(
      id: 'l1',
      uid: 'u1',
      book: book,
      readerName: 'Moonu',
      borrowedAt: day,
      dueAt: day.add(const Duration(days: 14)),
    );
    final loanCopy = Loan.fromFirebase('u1', 'l1', loan.toFirebase());
    expect(loanCopy.book.id, 'OL1W');
    expect(loanCopy.dueAt, loan.dueAt);
    expect(loanCopy.isReturned, isFalse);

    final hold = Reservation(
      uid: 'u1',
      book: book,
      readerName: 'Moonu',
      createdAt: day,
      expiresAt: day.add(const Duration(days: 2)),
    );
    final holdCopy = Reservation.fromMap('u1', 'OL1W', hold.toMap());
    expect(holdCopy.book.title, 'Dart');
    expect(holdCopy.expiresAt, hold.expiresAt);
  });

  test('Grid has 2 columns on a phone and more when it is rotated', () {
    expect(gridColumnsFor(360), 2);
    expect(gridColumnsFor(800), 4);
  });
}
