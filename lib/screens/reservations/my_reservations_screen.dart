import 'package:flutter/material.dart';

import '../../widgets/todo_panel.dart';

/// The reader's holds.
class MyReservationsScreen extends StatelessWidget {
  final String uid;

  const MyReservationsScreen({super.key, required this.uid});

  // TODO(borrowing): make this a StatefulWidget and create the stream in initState.
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sách đang giữ')),
      body: const TodoPanel(
        tasks: [
          'StreamBuilder với ReservationService.watchMine(uid)',
          'Hiện hạn nhận sách, tô đỏ khi hết hạn (dùng clock())',
          'Nút hủy giữ, có hộp thoại xác nhận',
        ],
      ),
    );
  }
}
