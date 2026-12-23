import 'package:flutter/material.dart';

/// Placeholder for a screen that is not built yet. Delete this file when no
/// screen uses it any more.
class TodoPanel extends StatelessWidget {
  final List<String> tasks;

  const TodoPanel({super.key, required this.tasks});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const Icon(Icons.construction, size: 56),
        const SizedBox(height: 12),
        Text(
          'Chức năng đang phát triển',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 16),
        for (final task in tasks)
          ListTile(
            leading: const Icon(Icons.check_box_outline_blank),
            title: Text(task),
          ),
      ],
    );
  }
}
