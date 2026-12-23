import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/theme/app_palette.dart';
import '../core/validators.dart';
import '../data/app_scope.dart';
import '../data/models.dart';
import '../data/note_markdown.dart';
import '../screens/editor_screen.dart';
import 'basics.dart';
import 'dialogs.dart';

/// يفتح ملاحظة موجودة، أو ينشئ ملاحظة جديدة فارغة أو من قالب.
/// الملاحظة التي تبقى فارغة تُحذف عند الرجوع.
Future<void> openNote(
  BuildContext context, {
  Note? note,
  NoteTemplate? template,
}) async {
  final store = context.readStore;
  final opened = note ?? store.createNote(template: template);
  await context.push<void>(EditorScreen(note: opened));
  store.discardIfEmpty(opened);
}

Future<void> copyAsMarkdown(BuildContext context, Note note) async {
  final messenger = ScaffoldMessenger.of(context);
  await Clipboard.setData(ClipboardData(text: NoteMarkdown.export(note)));
  messenger.showSnackBar(
    const SnackBar(content: Text('نُسخت الملاحظة بصيغة ماركداون')),
  );
}

/// قائمة خيارات الملاحظة: اللون والمجلد والوسوم والتثبيت والأرشفة والحذف.
/// تعيد true إذا غادرت الملاحظة القوائم النشطة (أُرشفت أو حُذفت).
Future<bool> showNoteActions(BuildContext context, Note note) async {
  final moved = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    constraints: const BoxConstraints(maxWidth: 560),
    builder: (_) => _NoteActionsSheet(note: note),
  );
  return moved ?? false;
}

class _NoteActionsSheet extends StatelessWidget {
  const _NoteActionsSheet({required this.note});

  final Note note;

  @override
  Widget build(BuildContext context) {
    final store = context.store;

    Future<void> addTag() async {
      final values = await promptFor(
        context,
        title: 'وسم جديد',
        fields: const [PromptField('اسم الوسم', validator: Validators.required)],
        action: 'إضافة',
      );
      if (values == null || note.tags.contains(values.first)) return;
      store.edit(note, () => note.tags.add(values.first));
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(note.displayTitle, style: context.text.titleLarge),
          const SizedBox(height: 14),
          Text('اللون', style: context.text.labelMedium),
          const SizedBox(height: 8),
          TintPicker(
            includeNone: true,
            selected: note.tint,
            onChanged: (tint) => store.edit(note, () => note.tint = tint),
          ),
          const SizedBox(height: 14),
          Text('المجلد', style: context.text.labelMedium),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final folder in store.folders)
                AppChip(
                  label: folder.name,
                  selected: note.folderId == folder.id,
                  onTap: () => store.edit(
                    note,
                    () => note.folderId =
                        note.folderId == folder.id ? null : folder.id,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          Text('الوسوم', style: context.text.labelMedium),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final tag in {...store.allTags, ...note.tags})
                AppChip(
                  label: tag,
                  selected: note.tags.contains(tag),
                  onTap: () => store.edit(
                    note,
                    () => note.tags.contains(tag)
                        ? note.tags.remove(tag)
                        : note.tags.add(tag),
                  ),
                ),
              AppChip(label: '+ وسم جديد', onTap: addTag),
            ],
          ),
          const SizedBox(height: 16),
          SoftCard(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(
              children: [
                _ActionTile(
                  icon: Icons.push_pin_outlined,
                  label: note.pinned ? 'إلغاء التثبيت' : 'تثبيت في الأعلى',
                  onTap: () {
                    final pinned = store.togglePin(note);
                    Navigator.pop(context);
                    if (!pinned) {
                      context.showMessage('يمكنكِ تثبيت 3 ملاحظات فقط');
                    }
                  },
                ),
                _ActionTile(
                  icon: Icons.code_rounded,
                  label: 'نسخ بصيغة ماركداون',
                  onTap: () {
                    copyAsMarkdown(context, note);
                    Navigator.pop(context);
                  },
                ),
                _ActionTile(
                  icon: note.archived
                      ? Icons.unarchive_outlined
                      : Icons.archive_outlined,
                  label: note.archived ? 'إخراج من الأرشيف' : 'أرشفة',
                  onTap: () {
                    store.setArchived(note, !note.archived);
                    Navigator.pop(context, true);
                  },
                ),
                _ActionTile(
                  icon: Icons.delete_outline_rounded,
                  label: 'نقل إلى سلة المهملات',
                  color: context.palette.accent(NoteTint.rose),
                  onTap: () {
                    store.moveToTrash(note);
                    Navigator.pop(context, true);
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.color,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: color ?? context.palette.link),
      title: Text(
        label,
        style: context.text.bodyLarge?.copyWith(color: color),
      ),
      onTap: onTap,
    );
  }
}
