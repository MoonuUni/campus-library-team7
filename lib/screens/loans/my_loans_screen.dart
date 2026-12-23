import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/formatters.dart';
import '../../models/loan.dart';
import '../../services/loan_service.dart';
import '../../services/local_database.dart';

/// The reader's loans, always read from SQLite so they work offline.
/// Firebase changes are copied into SQLite in the background.
class MyLoansScreen extends StatefulWidget {
  final String uid;

  const MyLoansScreen({super.key, required this.uid});

  @override
  State<MyLoansScreen> createState() => _MyLoansScreenState();
}

class _MyLoansScreenState extends State<MyLoansScreen> {
  final _db = LocalDatabase.instance;
  late Future<List<Loan>> _loans;
  StreamSubscription<List<Loan>>? _syncSubscription;

  @override
  void initState() {
    super.initState();
    _loans = _db.getLoans(widget.uid);
    _syncSubscription = LoanService.instance.watchMine(widget.uid).listen(
      (remote) async {
        await _db.syncLoans(widget.uid, remote);
        _reload();
      },
      onError: (Object e) => debugPrint('Loan sync failed: $e'),
    );
  }

  @override
  void dispose() {
    _syncSubscription?.cancel();
    super.dispose();
  }

  void _reload() {
    if (!mounted) return;
    setState(() {
      _loans = _db.getLoans(widget.uid);
    });
  }

  // TODO(offline): show overdue loans in red with "Quá hạn N ngày", others with
  // "Còn N ngày". Wrap the list in StreamBuilder(stream: clock()) so it
  // updates while the screen is open (create the stream in initState).
  // TODO(offline): FloatingActionButton opens a bottom sheet to add a manual
  // loan; edit note and delete buttons on each card (Lab 5).
  // TODO(offline): 1 column in portrait, 2 in landscape with OrientationBuilder.
  // TODO(offline): filter chips: Tất cả / Đang mượn / Quá hạn / Đã trả.
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sách đang mượn')),
      body: FutureBuilder<List<Loan>>(
        future: _loans,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Lỗi đọc SQLite: ${snapshot.error}'));
          }
          final loans = snapshot.data;
          if (loans == null) {
            return const Center(child: CircularProgressIndicator());
          }
          if (loans.isEmpty) {
            return const Center(child: Text('Bạn chưa mượn sách nào.'));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: loans.length,
            itemBuilder: (context, index) {
              final loan = loans[index];
              return Card(
                child: ListTile(
                  leading: const Icon(Icons.menu_book),
                  title: Text(loan.book.title),
                  subtitle: Text(
                    loan.isReturned
                        ? 'Đã trả ${formatDate(loan.returnedAt!)}'
                        : 'Hạn trả ${formatDate(loan.dueAt)}',
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
