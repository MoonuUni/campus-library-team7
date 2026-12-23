import 'package:flutter/material.dart';

import '../../core/formatters.dart';
import '../../models/book.dart';
import '../../models/user_model.dart';
import '../../services/open_library_service.dart';
import '../../widgets/book_cover.dart';
import '../suggestions/suggestions_screen.dart';
import 'book_detail_screen.dart';

/// Searches the Open Library REST API.
class SearchScreen extends StatefulWidget {
  final UserModel user;

  const SearchScreen({super.key, required this.user});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _queryController = TextEditingController(text: 'programming');

  // Kept in state so a rebuild does not send the request again (Lab 4).
  late Future<List<Book>> _results;

  @override
  void initState() {
    super.initState();
    _results = OpenLibraryService.search(_queryController.text);
  }

  @override
  void dispose() {
    _queryController.dispose();
    super.dispose();
  }

  void _search() {
    final query = _queryController.text.trim();
    if (query.isEmpty) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _results = OpenLibraryService.search(query);
    });
  }

  void _openSuggestions() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => SuggestionsScreen(user: widget.user)),
    );
  }

  // TODO(catalog): add a filter "Có trong thư viện" that lists
  // InventoryService.instance.watchAll() with a StreamBuilder.
  // TODO(catalog): load the next page with a ScrollController when the list
  // reaches the end (OpenLibraryService.search has a page parameter).
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tra cứu sách'),
        actions: [
          IconButton(
            tooltip: 'Đề nghị mua sách',
            icon: const Icon(Icons.add_comment_outlined),
            onPressed: _openSuggestions,
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
            child: TextField(
              controller: _queryController,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => _search(),
              decoration: InputDecoration(
                hintText: 'Tên sách, tác giả hoặc ISBN',
                border: const OutlineInputBorder(),
                isDense: true,
                suffixIcon: IconButton(
                  tooltip: 'Tìm',
                  icon: const Icon(Icons.search),
                  onPressed: _search,
                ),
              ),
            ),
          ),
          Expanded(
            child: FutureBuilder<List<Book>>(
              future: _results,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('${snapshot.error}', textAlign: TextAlign.center),
                        const SizedBox(height: 12),
                        OutlinedButton(
                          onPressed: _search,
                          child: const Text('Thử lại'),
                        ),
                      ],
                    ),
                  );
                }
                final books = snapshot.data ?? const <Book>[];
                if (books.isEmpty) {
                  return const Center(child: Text('Không tìm thấy sách nào.'));
                }
                return _BookGrid(books: books, user: widget.user);
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _BookGrid extends StatelessWidget {
  final List<Book> books;
  final UserModel user;

  const _BookGrid({required this.books, required this.user});

  @override
  Widget build(BuildContext context) {
    // The column count follows the width, so rotating the phone adds columns.
    return LayoutBuilder(
      builder: (context, constraints) => GridView.builder(
        padding: const EdgeInsets.all(12),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: gridColumnsFor(constraints.maxWidth),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 0.58,
        ),
        itemCount: books.length,
        itemBuilder: (context, index) {
          final book = books[index];
          return InkWell(
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => BookDetailScreen(book: book, user: user),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: BookCover(
                    book: book,
                    width: double.infinity,
                    height: double.infinity,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  book.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                Text(
                  book.author,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
