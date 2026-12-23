import 'package:flutter/material.dart';

import '../../core/theme/app_palette.dart';
import '../../data/models.dart';
import 'block_field.dart';

/// جدول بسيط قابل للتعديل. الصف الأول عناوين.
class NoteTable extends StatelessWidget {
  const NoteTable({
    super.key,
    required this.block,
    required this.onChange,
    required this.onRemove,
  });

  static const _maxColumns = 5;

  final NoteBlock block;
  final void Function(VoidCallback change, {bool typing}) onChange;
  final VoidCallback onRemove;

  void _addRow() => onChange(
        () => block.cells = [
          ...block.cells,
          List.filled(block.cells.first.length, ''),
        ],
      );

  void _addColumn() => onChange(
        () => block.cells = [
          for (final row in block.cells) [...row, ''],
        ],
      );

  void _removeRow() => onChange(() => block.cells = [...block.cells]..removeLast());

  void _removeColumn() => onChange(
        () => block.cells = [
          for (final row in block.cells) [...row]..removeLast(),
        ],
      );

  void _write(int row, int column, String value) => onChange(
        () => block.cells = [
          for (final (r, cells) in block.cells.indexed)
            [
              for (final (c, cell) in cells.indexed)
                r == row && c == column ? value : cell,
            ],
        ],
        typing: true,
      );

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final rows = block.cells.length;
    final columns = block.cells.first.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: ColoredBox(
            color: p.surface,
            child: Table(
              border: TableBorder.all(
                color: p.border,
                borderRadius: BorderRadius.circular(18),
              ),
              defaultVerticalAlignment: TableCellVerticalAlignment.middle,
              children: [
                for (final (r, cells) in block.cells.indexed)
                  TableRow(
                    decoration: BoxDecoration(
                      color: r == 0 ? p.tint(NoteTint.lilac) : null,
                    ),
                    children: [
                      for (final (c, cell) in cells.indexed)
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 6,
                          ),
                          child: TextFormField(
                            key: ValueKey('cell-$r-$c'),
                            initialValue: cell,
                            maxLines: null,
                            textAlign: TextAlign.center,
                            style: context.text.bodyMedium?.copyWith(
                              fontWeight: r == 0 ? FontWeight.w700 : null,
                            ),
                            decoration: plainInput(r == 0 ? 'عنوان' : null),
                            onChanged: (value) => _write(r, c, value),
                          ),
                        ),
                    ],
                  ),
              ],
            ),
          ),
        ),
        Wrap(
          children: [
            TextButton(onPressed: _addRow, child: const Text('+ صف')),
            if (columns < _maxColumns)
              TextButton(onPressed: _addColumn, child: const Text('+ عمود')),
            if (rows > 1)
              TextButton(onPressed: _removeRow, child: const Text('حذف صف')),
            if (columns > 1)
              TextButton(
                onPressed: _removeColumn,
                child: const Text('حذف عمود'),
              ),
            TextButton(
              onPressed: onRemove,
              style: TextButton.styleFrom(
                foregroundColor: p.accent(NoteTint.rose),
              ),
              child: const Text('حذف الجدول'),
            ),
          ],
        ),
      ],
    );
  }
}
