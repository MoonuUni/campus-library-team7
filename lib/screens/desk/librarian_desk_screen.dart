import 'package:flutter/material.dart';

import '../../widgets/todo_panel.dart';

/// Librarian desk: hand over held books and take books back.
class LibrarianDeskScreen extends StatelessWidget {
  const LibrarianDeskScreen({super.key});

  // TODO(borrowing): two tabs with DefaultTabController (Lab 2).
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Quầy thủ thư')),
      body: const TodoPanel(
        tasks: [
          'Tab Chờ nhận: ReservationService.watchAll(), nút Giao sách',
          'Phiếu giữ hết hạn: nút Hủy để trả sách về kệ',
          'Tab Đang mượn: LoanService.watchAllActive(), nút Nhận trả',
          'Tìm theo tên độc giả hoặc tên sách',
        ],
      ),
    );
  }
}
