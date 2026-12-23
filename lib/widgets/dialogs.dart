import 'package:flutter/material.dart';

import '../core/theme/app_palette.dart';

extension AppMessages on BuildContext {
  void showMessage(String message) {
    ScaffoldMessenger.of(this)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<T?> push<T>(Widget page) => Navigator.of(this)
      .push<T>(MaterialPageRoute<T>(builder: (_) => page));
}

Future<bool> confirmAction(
  BuildContext context, {
  required String title,
  required String message,
  required String action,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      backgroundColor: context.palette.background,
      title: Text(title, style: context.text.titleLarge),
      content: Text(message, style: context.text.bodyLarge),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('إلغاء'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          child: Text(action),
        ),
      ],
    ),
  );
  return result ?? false;
}

/// حقل في نافذة الإدخال.
class PromptField {
  const PromptField(
    this.label, {
    this.initial = '',
    this.lines = 1,
    this.validator,
    this.leftToRight = false,
  });

  final String label;
  final String initial;
  final int lines;

  /// يعيد رسالة الخطأ أو null إذا كانت القيمة صحيحة.
  final String? Function(String value)? validator;
  final bool leftToRight;
}

/// يعرض نافذة إدخال ويعيد القيم بترتيب الحقول، أو null عند الإلغاء.
Future<List<String>?> promptFor(
  BuildContext context, {
  required String title,
  required List<PromptField> fields,
  String action = 'حفظ',
}) =>
    showDialog<List<String>>(
      context: context,
      builder: (_) =>
          _PromptDialog(title: title, fields: fields, action: action),
    );

class _PromptDialog extends StatefulWidget {
  const _PromptDialog({
    required this.title,
    required this.fields,
    required this.action,
  });

  final String title;
  final List<PromptField> fields;
  final String action;

  @override
  State<_PromptDialog> createState() => _PromptDialogState();
}

class _PromptDialogState extends State<_PromptDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _controllers = [
    for (final field in widget.fields)
      TextEditingController(text: field.initial),
  ];

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(context, [for (final c in _controllers) c.text.trim()]);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: context.palette.background,
      scrollable: true,
      title: Text(widget.title, style: context.text.titleLarge),
      content: SizedBox(
        width: 420,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final (i, field) in widget.fields.indexed)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: TextFormField(
                    controller: _controllers[i],
                    autofocus: i == 0,
                    minLines: field.lines,
                    maxLines: field.lines,
                    textDirection: field.leftToRight ? TextDirection.ltr : null,
                    decoration: InputDecoration(labelText: field.label),
                    validator: (value) => field.validator?.call(value ?? ''),
                    onFieldSubmitted: field.lines == 1 &&
                            i == widget.fields.length - 1
                        ? (_) => _submit()
                        : null,
                  ),
                ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('إلغاء'),
        ),
        FilledButton(onPressed: _submit, child: Text(widget.action)),
      ],
    );
  }
}
