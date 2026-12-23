import 'package:flutter/material.dart';

import '../../models/book.dart';
import '../../models/user_model.dart';
import '../../services/inventory_service.dart';
import '../../services/reservation_service.dart';
import '../../widgets/book_cover.dart';
import '../../widgets/form_dialog.dart';
import '../../widgets/ui_helpers.dart';

/// Book info from Open Library plus live stock from Firebase.
class BookDetailScreen extends StatefulWidget {
  final Book book;
  final UserModel user;

  const BookDetailScreen({super.key, required this.book, required this.user});

  @override
  State<BookDetailScreen> createState() => _BookDetailScreenState();
}

class _BookDetailScreenState extends State<BookDetailScreen> {
  late final Stream<StockedBook?> _stock;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _stock = InventoryService.instance.watchBook(widget.book.id);
  }

  Future<void> _reserve() async {
    setState(() => _busy = true); // blocks a double tap
    await runAction(
      context,
      () => ReservationService.instance.reserve(widget.book, widget.user),
      success: 'Đã giữ sách. Hãy đến thư viện nhận trong 2 ngày.',
    );
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _editTotal(StockedBook? stock) async {
    final values = await showFormDialog(
      context,
      title: 'Số cuốn thư viện có',
      fields: [
        FieldSpec(
          label: 'Tổng số cuốn',
          initialValue: '${stock?.total ?? 1}',
          keyboardType: TextInputType.number,
          validator: (v) {
            final n = int.tryParse(v?.trim() ?? '');
            return n == null || n < 0 ? 'Nhập số nguyên từ 0 trở lên' : null;
          },
        ),
      ],
    );
    if (values == null || !mounted) return;
    await runAction(
      context,
      () => InventoryService.instance.setTotal(
        widget.book,
        int.parse(values.first),
      ),
      success: 'Đã cập nhật kho',
    );
  }

  @override
  Widget build(BuildContext context) {
    final book = widget.book;
    return Scaffold(
      appBar: AppBar(title: const Text('Chi tiết sách')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(child: BookCover(book: book, width: 160, height: 240)),
          const SizedBox(height: 16),
          Text(
            book.title,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 4),
          Text(book.author, textAlign: TextAlign.center),
          const SizedBox(height: 16),
          if (book.publisher.isNotEmpty)
            ListTile(
              leading: const Icon(Icons.business),
              title: const Text('Nhà xuất bản'),
              subtitle: Text(book.publisher),
            ),
          if (book.year != null)
            ListTile(
              leading: const Icon(Icons.calendar_today),
              title: const Text('Xuất bản lần đầu'),
              subtitle: Text('${book.year}'),
            ),
          StreamBuilder<StockedBook?>(
            stream: _stock,
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return const Text(
                  'Không đọc được số lượng. Kiểm tra mạng và Firebase rules.',
                  textAlign: TextAlign.center,
                );
              }
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              return _buildStock(snapshot.data);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildStock(StockedBook? stock) {
    final available = stock?.available ?? 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ListTile(
          leading: Icon(
            available > 0 ? Icons.check_circle : Icons.cancel,
            color: available > 0 ? Colors.green : Colors.red,
          ),
          title: const Text('Số lượng còn lại'),
          subtitle: Text(
            stock == null
                ? 'Thư viện chưa có sách này'
                : '$available / ${stock.total} cuốn',
          ),
        ),
        const SizedBox(height: 12),
        if (widget.user.isAdmin)
          FilledButton.icon(
            onPressed: () => _editTotal(stock),
            icon: const Icon(Icons.inventory_2),
            label: Text(stock == null ? 'Nhập kho' : 'Sửa số lượng'),
          )
        else
          FilledButton.icon(
            onPressed: available > 0 && !_busy ? _reserve : null,
            icon: const Icon(Icons.bookmark_add),
            label: Text(available > 0 ? 'Giữ sách' : 'Hiện không còn cuốn nào'),
          ),
      ],
    );
  }
}
