import 'dart:math';

/// dd/MM/yyyy
String formatDate(DateTime date) {
  String two(int n) => n.toString().padLeft(2, '0');
  return '${two(date.day)}/${two(date.month)}/${date.year}';
}

/// Number of grid columns for the available width: at least 2, so a phone
/// gets 2 in portrait and more in landscape or on a tablet.
int gridColumnsFor(double width) => max(2, width ~/ 180);

/// Emits the current time now, then once per [interval]. Lets a StreamBuilder
/// refresh time-based labels (overdue, time left) while the screen is open.
Stream<DateTime> clock({
  Duration interval = const Duration(minutes: 1),
}) async* {
  while (true) {
    yield DateTime.now();
    await Future<void>.delayed(interval);
  }
}
