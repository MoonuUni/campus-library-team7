import '../models/book.dart';
import '../models/reservation.dart';
import '../models/user_model.dart';

/// Holds at /reservations/{uid}/{bookId}.
///
/// Every action changes two places (the hold and the stock). Write both in ONE
/// `FirebaseDatabase.instance.ref().update({path: value, ...})` call: Firebase
/// applies all paths or none. The security rules reject one without the other.
/// Change stock with `ServerValue.increment(-1)` / `ServerValue.increment(1)`
/// so two readers taking the last copy cannot both succeed.
/// Wrap calls in `guardFirebase` to get readable error messages.
class ReservationService {
  ReservationService._();
  static final ReservationService instance = ReservationService._();

  static const Duration holdTime = Duration(days: 2);

  // TODO(borrowing): holds of one reader, oldest first (async* / yield, see
  // InventoryService.watchAll). Used by MyReservationsScreen.
  Stream<List<Reservation>> watchMine(String uid) {
    throw UnimplementedError('ReservationService.watchMine');
  }

  // TODO(borrowing): holds of every reader; loop /reservations/{uid}/{bookId}.
  // Librarians only. Used by LibrarianDeskScreen.
  Stream<List<Reservation>> watchAll() {
    throw UnimplementedError('ReservationService.watchAll');
  }

  // TODO(borrowing): in one update():
  //   books/{bookId}/available        -> ServerValue.increment(-1)
  //   reservations/{uid}/{bookId}     -> Reservation(...).toMap()
  Future<void> reserve(Book book, UserModel reader) {
    throw UnimplementedError('ReservationService.reserve');
  }

  // TODO(borrowing): in one update():
  //   books/{bookId}/available        -> ServerValue.increment(1)
  //   reservations/{uid}/{bookId}     -> null
  // The reader cancels, or the librarian removes an expired hold.
  Future<void> cancel(Reservation reservation) {
    throw UnimplementedError('ReservationService.cancel');
  }
}
