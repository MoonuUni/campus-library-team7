import 'package:flutter/material.dart';

import '../../models/user_model.dart';
import '../../widgets/todo_panel.dart';

/// Readers send a purchase suggestion (HTTP POST); librarians read them all
/// (HTTP GET). SuggestionService is ready to use.
class SuggestionsScreen extends StatelessWidget {
  final UserModel user;

  const SuggestionsScreen({super.key, required this.user});

  // TODO(catalog): replace TodoPanel with the two views below.
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Đề nghị mua sách')),
      body: TodoPanel(
        tasks: user.isAdmin
            ? const [
                'FutureBuilder với SuggestionService.getAll()',
                'Đủ 4 trạng thái: đang tải, lỗi, rỗng, có dữ liệu',
              ]
            : const [
                'Form: tên sách, tác giả, lý do, có validator',
                'Gửi bằng SuggestionService.submit()',
              ],
      ),
    );
  }
}
