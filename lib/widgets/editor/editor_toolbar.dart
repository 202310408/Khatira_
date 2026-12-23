import 'package:flutter/material.dart';

import '../../core/responsive.dart';
import '../../core/theme/app_palette.dart';
import '../../data/models.dart';

/// أدوات التنسيق أسفل المحرر. تلتف على سطرين في الجوال.
class EditorToolbar extends StatelessWidget {
  const EditorToolbar({
    super.key,
    required this.line,
    required this.canUndo,
    required this.onUndo,
    required this.onStyle,
    required this.onType,
    required this.onTable,
    required this.onCode,
    required this.onLink,
    required this.onOrganize,
    required this.onDeleteLine,
    required this.onAttach,
  });

  /// السطر المحدد، لإبراز التنسيقات المفعلة عليه.
  final NoteBlock? line;
  final bool canUndo;
  final VoidCallback onUndo;
  final void Function(void Function(NoteBlock block) apply) onStyle;
  final ValueChanged<BlockType> onType;
  final VoidCallback onTable;
  final VoidCallback onCode;
  final VoidCallback onLink;
  final VoidCallback onOrganize;
  final VoidCallback onDeleteLine;
  final VoidCallback onAttach;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    Widget letter(String label, bool active, TextStyle style,
            void Function(NoteBlock) apply) =>
        _ToolButton(
          label: label,
          active: active,
          onPressed: () => onStyle(apply),
          child: Text(
            'ع',
            style: TextStyle(
              fontSize: 19,
              height: 1.2,
              color: p.title,
              decorationColor: p.title,
            ).merge(style),
          ),
        );
    Widget type(String label, IconData icon, BlockType type) => _ToolButton(
          label: label,
          active: line?.type == type,
          onPressed: () => onType(type),
          child: Icon(icon),
        );
    Widget action(String label, IconData icon, VoidCallback? onPressed) =>
        _ToolButton(label: label, onPressed: onPressed, child: Icon(icon));

    return Material(
      color: p.surface,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 8, 8, 10),
          child: ContentWidth(
            maxWidth: Breakpoints.reading + 40,
            child: Center(
              heightFactor: 1,
              child: Wrap(
                alignment: WrapAlignment.center,
                children: [
                  letter(
                    'خط عريض',
                    line?.bold ?? false,
                    const TextStyle(fontWeight: FontWeight.w700),
                    (b) => b.bold = !b.bold,
                  ),
                  letter(
                    'خط مائل',
                    line?.italic ?? false,
                    const TextStyle(fontStyle: FontStyle.italic),
                    (b) => b.italic = !b.italic,
                  ),
                  letter(
                    'تسطير',
                    line?.underline ?? false,
                    const TextStyle(decoration: TextDecoration.underline),
                    (b) => b.underline = !b.underline,
                  ),
                  letter(
                    'يتوسطه خط',
                    line?.strike ?? false,
                    const TextStyle(decoration: TextDecoration.lineThrough),
                    (b) => b.strike = !b.strike,
                  ),
                  type('عنوان', Icons.title_rounded, BlockType.heading),
                  type('قائمة نقطية', Icons.format_list_bulleted_rounded,
                      BlockType.bullet),
                  type('قائمة رقمية', Icons.format_list_numbered_rtl_rounded,
                      BlockType.numbered),
                  type('قائمة مهام', Icons.checklist_rounded, BlockType.check),
                  action('جدول', Icons.table_chart_outlined, onTable),
                  action('كود', Icons.code_rounded, onCode),
                  action('رابط', Icons.link_rounded, onLink),
                  action('الوسوم واللون', Icons.sell_outlined, onOrganize),
                  action('حذف السطر', Icons.playlist_remove_rounded,
                      onDeleteLine),
                  action('تراجع', Icons.undo_rounded, canUndo ? onUndo : null),
                  _ToolButton(
                    label: 'إضافة صورة',
                    background: p.primary,
                    onPressed: onAttach,
                    child: Icon(
                      Icons.add_photo_alternate_outlined,
                      color: p.onPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ToolButton extends StatelessWidget {
  const _ToolButton({
    required this.label,
    required this.child,
    required this.onPressed,
    this.active = false,
    this.background,
  });

  final String label;
  final Widget child;
  final VoidCallback? onPressed;
  final bool active;
  final Color? background;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return IconButton(
      tooltip: label,
      isSelected: active,
      onPressed: onPressed,
      padding: EdgeInsets.zero,
      style: IconButton.styleFrom(
        backgroundColor:
            background ?? (active ? p.hero : Colors.transparent),
        foregroundColor: p.title,
        disabledForegroundColor: p.border,
        fixedSize: const Size.square(44),
        minimumSize: const Size.square(44),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      icon: child,
    );
  }
}
