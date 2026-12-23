import 'package:firebase_database/firebase_database.dart';

import '../models/loan.dart';
import '../models/reservation.dart';

/// Loans at /loans/{uid}/{loanId}. Only librarians can write them.
class LoanService {
  LoanService._();
  static final LoanService instance = LoanService._();

  static const int loanDays = 14;

  final DatabaseReference _loans = FirebaseDatabase.instance.ref('loans');

  /// Loans of one reader. MyLoansScreen copies them into SQLite.
  Stream<List<Loan>> watchMine(String uid) async* {
    await for (final event in _loans.child(uid).onValue) {
      yield [
        for (final child in event.snapshot.children)
          if (child.value is Map)
            Loan.fromFirebase(
              uid,
              child.key!,
              Map<String, dynamic>.from(child.value as Map),
            ),
      ];
    }
  }

  // TODO(borrowing): loans of every reader that are not returned yet, nearest due
  // date first. Used by LibrarianDeskScreen.
  Stream<List<Loan>> watchAllActive() {
    throw UnimplementedError('LoanService.watchAllActive');
  }

  // TODO(borrowing): the reader picks the book up. In one update():
  //   reservations/{uid}/{bookId}     -> null
  //   loans/{uid}/{newId}             -> Loan(...).toFirebase()
  // newId = _loans.child(uid).push().key. Stock does not change: the copy was
  // already taken when the hold was made.
  Future<void> handOver(Reservation reservation) {
    throw UnimplementedError('LoanService.handOver');
  }

  // TODO(borrowing): the reader brings the book back. In one update():
  //   loans/{uid}/{loanId}/returnedAt -> now in milliseconds
  //   books/{bookId}/available        -> ServerValue.increment(1)
  Future<void> returnBook(Loan loan) {
    throw UnimplementedError('LoanService.returnBook');
  }
}
