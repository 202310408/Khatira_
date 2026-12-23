import 'package:flutter/material.dart';

import '../core/arabic_format.dart';
import '../core/responsive.dart';
import '../core/theme/app_palette.dart';
import '../data/app_scope.dart';
import '../data/models.dart';
import '../widgets/app_page.dart';
import '../widgets/basics.dart';
import '../widgets/dialogs.dart';
import '../widgets/note_card.dart';

class ArchiveTrashScreen extends StatefulWidget {
  const ArchiveTrashScreen({super.key, this.showArchive = false});

  final bool showArchive;

  @override
  State<ArchiveTrashScreen> createState() => _ArchiveTrashScreenState();
}

class _ArchiveTrashScreenState extends State<ArchiveTrashScreen> {
  late bool _archive = widget.showArchive;

  Future<void> _deleteForever(Note note) async {
    final store = context.readStore;
    final confirmed = await confirmAction(
      context,
      title: 'حذف نهائي؟',
      message: 'لن تتمكني من استعادة «${note.displayTitle}» بعد ذلك.',
      action: 'حذف نهائي',
    );
    if (confirmed) store.deleteForever(note);
  }

  @override
  Widget build(BuildContext context) {
    final store = context.store;
    final p = context.palette;
    final notes = _archive ? store.archivedNotes : store.trashedNotes;

    return AppPage(
      title: 'المحفوظات',
      children: [
        SegmentTabs<bool>(
          options: const {false: 'سلة المهملات', true: 'الأرشيف'},
          selected: _archive,
          onChanged: (value) => setState(() => _archive = value),
        ),
        Text(
          _archive
              ? 'ملاحظات أنهيتِها وتحبين الاحتفاظ بها.'
              : 'تبقى الملاحظات هنا 30 يومًا، ثم تُحذف نهائيًا.',
          style: context.text.bodyLarge?.copyWith(color: p.muted),
        ),
        if (notes.isEmpty)
          EmptyState(
            icon: _archive ? Icons.archive_outlined : Icons.spa_outlined,
            message: _archive ? 'الأرشيف فارغ' : 'مساحة أخف، بال أهدأ',
          )
        else
          AdaptiveGrid(
            minTileWidth: 290,
            maxColumns: 3,
            children: [
              for (final note in notes)
                if (_archive)
                  NoteCard(
                    note: note,
                    footer: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: TextButton.icon(
                        onPressed: () => store.setArchived(note, false),
                        icon: const Icon(Icons.unarchive_outlined),
                        label: const Text('إخراج من الأرشيف'),
                      ),
                    ),
                  )
                else
                  NoteCard(
                    note: note,
                    readOnly: true,
                    badge: ArabicFormat.daysLeft(store.daysLeftInTrash(note)),
                    footer: Row(
                      children: [
                        Expanded(
                          child: PrimaryButton(
                            label: 'استعادة',
                            height: 44,
                            background: p.tint(NoteTint.sage),
                            foreground: p.accent(NoteTint.sage),
                            onPressed: () => store.restore(note),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: PrimaryButton(
                            label: 'حذف نهائي',
                            height: 44,
                            background: p.tint(NoteTint.rose),
                            foreground: p.accent(NoteTint.rose),
                            onPressed: () => _deleteForever(note),
                          ),
                        ),
                      ],
                    ),
                  ),
            ],
          ),
      ],
    );
  }
}
