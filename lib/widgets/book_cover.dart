import 'package:flutter/material.dart';

import '../models/book.dart';

/// Cover image with a fallback icon when there is no cover or no network.
class BookCover extends StatelessWidget {
  final Book book;
  final double? width;
  final double? height;

  const BookCover({super.key, required this.book, this.width, this.height});

  @override
  Widget build(BuildContext context) {
    final fallback = Container(
      width: width,
      height: height,
      alignment: Alignment.center,
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: const Icon(Icons.menu_book, size: 36),
    );
    final url = book.coverUrl;
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: url == null
          ? fallback
          : Image.network(
              url,
              width: width,
              height: height,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => fallback,
            ),
    );
  }
}
