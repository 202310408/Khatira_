import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/responsive.dart';
import '../core/theme/app_palette.dart';
import '../core/validators.dart';
import '../data/app_scope.dart';
import '../data/app_store.dart';
import '../data/models.dart';
import '../widgets/app_page.dart';
import '../widgets/basics.dart';
import '../widgets/dialogs.dart';
import '../widgets/editor/block_field.dart';
import '../widgets/editor/editor_toolbar.dart';
import '../widgets/editor/note_table.dart';
import '../widgets/media_tile.dart';
import '../widgets/note_actions.dart';
import 'attach_screen.dart';
import 'media_viewer_screen.dart';

/// محرر الملاحظة. كل سطر عنصر مستقل، والتنسيق يطبق على السطر المحدد.
class EditorScreen extends StatefulWidget {
  const EditorScreen({super.key, required this.note});

  final Note note;

  @override
  State<EditorScreen> createState() => _EditorScreenState();
}

class _EditorScreenState extends State<EditorScreen> {
  final _history = <({String title, List<NoteBlock> blocks})>[];
  DateTime _lastSnapshot = DateTime(2000);

  /// يتغير عند التراجع لإعادة بناء الحقول بالنص القديم.
  int _revision = 0;
  String? _activeId;
  String? _focusId;

  Note get note => widget.note;

  // ---------- التعديل والتراجع ----------

  void _snapshot() {
    _history.add((
      title: note.title,
      blocks: [for (final block in note.blocks) block.copy()],
    ));
    if (_history.length > 50) _history.removeAt(0);
    _lastSnapshot = DateTime.now();
  }

  void _change(VoidCallback change, {bool typing = false}) {
    // أثناء الكتابة تكفي لقطة واحدة كل ثانية.
    final elapsed = DateTime.now().difference(_lastSnapshot);
    if (!typing || elapsed > const Duration(seconds: 1)) _snapshot();
    context.readStore.edit(note, change);
    setState(() {});
  }

  void _undo() {
    if (_history.isEmpty) return;
    final previous = _history.removeLast();
    context.readStore.edit(note, () {
      note
        ..title = previous.title
        ..blocks = previous.blocks;
    });
    setState(() {
      _revision++;
      _focusId = null;
    });
  }

  NoteBlock? get _active {
    for (final block in note.blocks) {
      if (block.id == _activeId) return block;
    }
    return null;
  }

  /// السطر الذي ستطبق عليه أدوات التنسيق.
  NoteBlock? get _targetLine {
    final active = _active;
    if (active != null && active.type.isLine) return active;
    for (final block in note.blocks.reversed) {
      if (block.type.isLine) return block;
    }
    return null;
  }

  void _style(void Function(NoteBlock block) apply) {
    final line = _targetLine;
    if (line != null) _change(() => apply(line));
  }

  void _setType(BlockType type) {
    final line = _targetLine;
    if (line == null) {
      _insert(NoteBlock(type: type));
      return;
    }
    _focusId = line.id;
    _change(
      () => line.type = line.type == type ? BlockType.paragraph : type,
    );
  }

  void _insert(NoteBlock block, {NoteBlock? after}) {
    final anchor = after ?? _active;
    final index = anchor == null
        ? note.blocks.length
        : note.blocks.indexOf(anchor) + 1;
    _focusId = block.id;
    _activeId = block.id;
    _change(() => note.blocks.insert(index, block));
  }

  void _remove(NoteBlock block) {
    _change(() {
      note.blocks.remove(block);
      if (note.blocks.isEmpty) note.blocks.add(NoteBlock());
    });
  }

  /// زر الإدخال: سطر جديد من النوع نفسه، أو الخروج من القائمة إن كان فارغًا.
  void _enter(NoteBlock block) {
    if (block.text.trim().isEmpty) {
      _focusId = block.id;
      _change(() => block.type = BlockType.paragraph);
    } else {
      _insert(NoteBlock(type: block.type), after: block);
    }
  }

  Future<void> _addLink() async {
    final values = await promptFor(
      context,
      title: 'إضافة رابط',
      action: 'إضافة',
      fields: const [
        PromptField('نص الرابط', validator: Validators.required),
        PromptField(
          'العنوان',
          validator: Validators.url,
          leftToRight: true,
        ),
      ],
    );
    if (values == null || !mounted) return;
    _insert(
      NoteBlock(
        type: BlockType.link,
        text: values[0],
        url: Validators.normalizeUrl(values[1]) ?? values[1],
      ),
    );
  }

  // ---------- الواجهة ----------

  @override
  Widget build(BuildContext context) {
    final store = context.store;
    final folder = store.folderOf(note);

    return AppPage(
      maxWidth: Breakpoints.reading,
      gap: 12,
      header: _buildHeader(context),
      footer: EditorToolbar(
        line: _targetLine,
        canUndo: _history.isNotEmpty,
        onUndo: _undo,
        onStyle: _style,
        onType: _setType,
        onTable: () => _insert(
          NoteBlock(
            type: BlockType.table,
            cells: [for (var r = 0; r < 2; r++) List.filled(3, '')],
          ),
        ),
        onCode: () => _insert(NoteBlock(type: BlockType.code)),
        onLink: _addLink,
        onOrganize: _organize,
        onDeleteLine: () {
          final line = _targetLine;
          if (line != null) _remove(line);
        },
        onAttach: () => context.push<void>(AttachScreen(note: note)),
      ),
      children: [
        TextFormField(
          key: ValueKey('title-$_revision'),
          initialValue: note.title,
          maxLines: null,
          keyboardType: TextInputType.text,
          textInputAction: TextInputAction.next,
          style: context.text.headlineMedium?.copyWith(fontSize: 30),
          decoration: plainInput('عنوان الملاحظة'),
          onChanged: (value) =>
              _change(() => note.title = value, typing: true),
        ),
        if (folder != null || note.tags.isNotEmpty)
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (folder != null)
                _Label(text: folder.name, tint: folder.tint),
              for (final tag in note.tags)
                _Label(text: tag, tint: NoteTint.rose),
            ],
          ),
        ..._buildBlocks(context),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton.icon(
            onPressed: () => _insert(NoteBlock(), after: note.blocks.last),
            icon: const Icon(Icons.add_rounded),
            label: const Text('سطر جديد'),
          ),
        ),
        if (note.media.isNotEmpty) ...[
          const SectionTitle('المرفقات'),
          AdaptiveGrid(
            minTileWidth: 100,
            children: [
              for (final item in note.media)
                AspectRatio(
                  aspectRatio: 1,
                  child: MediaTile(
                    item: item,
                    onTap: () => context.push<void>(
                      MediaViewerScreen(note: note, initialItem: item),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }

  Future<void> _organize() async {
    final moved = await showNoteActions(context, note);
    if (moved && mounted) Navigator.of(context).pop();
  }

  Widget _buildHeader(BuildContext context) {
    final status = context.store.saveStatus;
    final (icon, label, tint) = switch (status) {
      SaveStatus.saved => (Icons.check_rounded, 'حُفظت تلقائيًا', NoteTint.sage),
      SaveStatus.saving => (Icons.sync_rounded, 'جارٍ الحفظ', NoteTint.sage),
      SaveStatus.failed => (
          Icons.error_outline_rounded,
          'لم تُحفظ بعد',
          NoteTint.rose,
        ),
    };
    final color = context.palette.accent(tint);
    return Row(
      children: [
        const AppBackButton(),
        const SizedBox(width: 10),
        Icon(icon, size: 18, color: color),
        const SizedBox(width: 4),
        Expanded(
          child: Text(
            label,
            style: context.text.bodySmall?.copyWith(color: color),
          ),
        ),
        if (status == SaveStatus.failed)
          TextButton(
            onPressed: () => context.readStore.flush(),
            child: const Text('إعادة المحاولة'),
          ),
        RoundIconButton(
          icon:
              note.pinned ? Icons.push_pin_rounded : Icons.push_pin_outlined,
          label: note.pinned ? 'إلغاء التثبيت' : 'تثبيت الملاحظة',
          onPressed: () {
            if (!context.readStore.togglePin(note)) {
              context.showMessage('يمكنكِ تثبيت 3 ملاحظات فقط');
            }
          },
        ),
        const SizedBox(width: 8),
        RoundIconButton(
          icon: Icons.more_horiz_rounded,
          label: 'خيارات الملاحظة',
          onPressed: _organize,
        ),
      ],
    );
  }

  List<Widget> _buildBlocks(BuildContext context) {
    final widgets = <Widget>[];
    final blocks = note.blocks;
    var number = 0;
    for (var i = 0; i < blocks.length; i++) {
      final block = blocks[i];
      number = block.type == BlockType.numbered ? number + 1 : 0;

      if (block.type == BlockType.check) {
        // المهام المتتالية تظهر في بطاقة واحدة مع شريط تقدم.
        final group = <NoteBlock>[];
        while (i < blocks.length && blocks[i].type == BlockType.check) {
          group.add(blocks[i++]);
        }
        i--;
        widgets.add(_buildChecklist(context, group));
        continue;
      }

      widgets.add(
        switch (block.type) {
          BlockType.table => NoteTable(
              key: ValueKey('${block.id}-$_revision'),
              block: block,
              onChange: _change,
              onRemove: () => _remove(block),
            ),
          BlockType.code => _buildCode(context, block),
          BlockType.link => _buildLink(context, block),
          BlockType.bullet => _marked(context, block, '•'),
          BlockType.numbered => _marked(context, block, '$number.'),
          _ => _field(context, block),
        },
      );
    }
    return widgets;
  }

  Widget _field(BuildContext context, NoteBlock block) {
    final p = context.palette;
    final isHeading = block.type == BlockType.heading;
    final isCode = block.type == BlockType.code;
    final base = isHeading
        ? context.text.titleLarge?.copyWith(fontSize: 22, color: p.title)
        : context.text.bodyLarge;

    return BlockField(
      key: ValueKey('${block.id}-$_revision'),
      block: block,
      autofocus: block.id == _focusId,
      hint: isHeading ? 'عنوان فرعي' : 'اكتبي هنا',
      style: isCode
          ? const TextStyle(
              fontFamily: 'monospace',
              fontSize: 14,
              height: 1.6,
              color: Color(0xFFF3ECF8),
            )
          : base?.copyWith(
              fontWeight: block.bold ? FontWeight.w700 : null,
              fontStyle: block.italic ? FontStyle.italic : null,
              color: block.done ? p.muted : null,
              decoration: TextDecoration.combine([
                if (block.underline) TextDecoration.underline,
                if (block.strike || block.done) TextDecoration.lineThrough,
              ]),
            ),
      onFocused: () {
        if (_activeId != block.id) setState(() => _activeId = block.id);
      },
      onChanged: (value) => _change(() => block.text = value, typing: true),
      onEnter: switch (block.type) {
        BlockType.bullet ||
        BlockType.numbered ||
        BlockType.check =>
          () => _enter(block),
        _ => null,
      },
    );
  }

  Widget _marked(BuildContext context, NoteBlock block, String marker) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 28,
          child: Text(
            marker,
            style: context.text.bodyLarge?.copyWith(
              color: context.palette.link,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        Expanded(child: _field(context, block)),
      ],
    );
  }

  Widget _buildChecklist(BuildContext context, List<NoteBlock> group) {
    final p = context.palette;
    final done = group.where((b) => b.done).length;
    return SoftCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionTitle(
            'قائمة المهام',
            trailing: Text(
              'أُنجز $done من ${group.length}',
              style: context.text.bodySmall,
            ),
          ),
          const SizedBox(height: 8),
          ChecklistProgress(value: done / group.length, track: p.surfaceSoft),
          const SizedBox(height: 4),
          for (final block in group)
            Row(
              children: [
                IconButton(
                  tooltip: block.done ? 'إلغاء الإنجاز' : 'تم الإنجاز',
                  onPressed: () => _change(() => block.done = !block.done),
                  color: p.accent(NoteTint.sage),
                  icon: Icon(
                    block.done
                        ? Icons.check_box_rounded
                        : Icons.check_box_outline_blank_rounded,
                  ),
                ),
                Expanded(child: _field(context, block)),
              ],
            ),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              onPressed: () => _insert(
                NoteBlock(type: BlockType.check),
                after: group.last,
              ),
              icon: const Icon(Icons.add_rounded),
              label: const Text('مهمة جديدة'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCode(BuildContext context, NoteBlock block) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: SoftCard(
        color: context.palette.codeBackground,
        radius: 18,
        padding: const EdgeInsets.fromLTRB(16, 4, 4, 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(top: 8),
                child: _field(context, block),
              ),
            ),
            IconButton(
              tooltip: 'حذف الكود',
              onPressed: () => _remove(block),
              color: const Color(0xFFC4B3D3),
              icon: const Icon(Icons.close_rounded, size: 20),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLink(BuildContext context, NoteBlock block) {
    final p = context.palette;
    return SoftCard(
      color: p.surfaceSoft,
      radius: 18,
      padding: const EdgeInsetsDirectional.only(start: 14, end: 4),
      // لفتح الرابط في المتصفح أضيفي حزمة url_launcher.
      onTap: () {
        Clipboard.setData(ClipboardData(text: block.url));
        context.showMessage('نُسخ الرابط');
      },
      child: Row(
        children: [
          const Icon(Icons.link_rounded),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              block.text,
              style: context.text.bodyLarge?.copyWith(
                color: p.link,
                decoration: TextDecoration.underline,
              ),
            ),
          ),
          IconButton(
            tooltip: 'حذف الرابط',
            onPressed: () => _remove(block),
            icon: const Icon(Icons.close_rounded, size: 20),
          ),
        ],
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label({required this.text, required this.tint});

  final String text;
  final NoteTint tint;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: ShapeDecoration(
        color: context.palette.tint(tint),
        shape: const StadiumBorder(),
      ),
      child: Text(text, style: context.text.bodyMedium),
    );
  }
}
