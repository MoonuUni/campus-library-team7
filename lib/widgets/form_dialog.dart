import 'package:flutter/material.dart';

/// Describes one input field in [showFormDialog].
class FieldSpec {
  final String label;
  final String initialValue;
  final bool obscure;
  final TextInputType keyboardType;
  final String? Function(String?)? validator;

  const FieldSpec({
    required this.label,
    this.initialValue = '',
    this.obscure = false,
    this.keyboardType = TextInputType.text,
    this.validator,
  });
}

/// Shows a dialog with a small validated form.
/// Returns the trimmed values (passwords untrimmed) or null if cancelled.
Future<List<String>?> showFormDialog(
  BuildContext context, {
  required String title,
  required List<FieldSpec> fields,
  String confirmLabel = 'Lưu',
}) {
  return showDialog<List<String>>(
    context: context,
    builder: (_) => _FormDialog(
      title: title,
      fields: fields,
      confirmLabel: confirmLabel,
    ),
  );
}

class _FormDialog extends StatefulWidget {
  final String title;
  final List<FieldSpec> fields;
  final String confirmLabel;

  const _FormDialog({
    required this.title,
    required this.fields,
    required this.confirmLabel,
  });

  @override
  State<_FormDialog> createState() => _FormDialogState();
}

class _FormDialogState extends State<_FormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final List<TextEditingController> _controllers;

  @override
  void initState() {
    super.initState();
    _controllers = [
      for (final f in widget.fields) TextEditingController(text: f.initialValue),
    ];
  }

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(context, [
      for (var i = 0; i < widget.fields.length; i++)
        widget.fields[i].obscure
            ? _controllers[i].text
            : _controllers[i].text.trim(),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < widget.fields.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: TextFormField(
                    controller: _controllers[i],
                    obscureText: widget.fields[i].obscure,
                    keyboardType: widget.fields[i].keyboardType,
                    validator: widget.fields[i].validator,
                    decoration: InputDecoration(
                      labelText: widget.fields[i].label,
                      border: const OutlineInputBorder(),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Hủy'),
        ),
        FilledButton(onPressed: _submit, child: Text(widget.confirmLabel)),
      ],
    );
  }
}

Future<bool> showConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  String confirmLabel = 'Xác nhận',
  bool destructive = false,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Hủy'),
        ),
        FilledButton(
          style: destructive
              ? FilledButton.styleFrom(backgroundColor: Colors.red)
              : null,
          onPressed: () => Navigator.pop(context, true),
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
  return result ?? false;
}
