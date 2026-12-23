import 'package:flutter/material.dart';

import '../core/arabic_format.dart';
import '../core/responsive.dart';
import '../core/theme/app_palette.dart';
import '../data/app_scope.dart';
import '../data/models.dart';
import '../widgets/app_page.dart';
import '../widgets/basics.dart';
import '../widgets/dialogs.dart';
import 'archive_trash_screen.dart';
import 'gallery_screen.dart';
import 'search_screen.dart';

class FoldersScreen extends StatelessWidget {
  const FoldersScreen({super.key});

  Future<void> _addFolder(BuildContext context) async {
    final store = context.readStore;
    final values = await promptFor(
      context,
      title: 'مجلد جديد',
      action: 'إنشاء',
      fields: [PromptField('اسم المجلد', validator: store.checkFolderName)],
    );
    if (values != null) store.addFolder(values.first);
  }

  @override
  Widget build(BuildContext context) {
    final store = context.store;
    final tags = store.allTags;
    final tints = NoteTint.values.skip(1).toList();

    return AppPage(
      title: 'المجلدات',
      showBack: false,
      actions: [
        RoundIconButton(
          icon: Icons.create_new_folder_outlined,
          label: 'مجلد جديد',
          onPressed: () => _addFolder(context),
        ),
      ],
      children: [
        if (store.folders.isEmpty)
          const EmptyState(
            icon: Icons.folder_open_rounded,
            message: 'أنشئي مجلدًا لترتيب ملاحظاتكِ',
          )
        else
          AdaptiveGrid(
            minTileWidth: 140,
            children: [
              for (final folder in store.folders) FolderCard(folder: folder),
            ],
          ),
        if (tags.isNotEmpty) ...[
          const SectionTitle('الوسوم'),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final (i, tag) in tags.indexed)
                AppChip(
                  label: tag,
                  color: context.palette.tint(tints[i % tints.length]),
                  onTap: () => context.push<void>(
                    SearchScreen(initial: NoteFilter(query: tag)),
                  ),
                ),
            ],
          ),
        ],
        AdaptiveGrid(
          minTileWidth: 280,
          maxColumns: 3,
          gap: 8,
          children: [
            LinkRow(
              icon: Icons.photo_library_outlined,
              tint: NoteTint.lilac,
              title: 'معرض الصور',
              value: '${store.allMedia.length}',
              onTap: () => context.push<void>(const GalleryScreen()),
            ),
            LinkRow(
              icon: Icons.archive_outlined,
              tint: NoteTint.sky,
              title: 'الأرشيف',
              value: '${store.archivedNotes.length}',
              onTap: () => context.push<void>(
                const ArchiveTrashScreen(showArchive: true),
              ),
            ),
            LinkRow(
              icon: Icons.delete_outline_rounded,
              tint: NoteTint.rose,
              title: 'سلة المهملات',
              value: '${store.trashedNotes.length}',
              onTap: () => context.push<void>(const ArchiveTrashScreen()),
            ),
          ],
        ),
      ],
    );
  }
}

class FolderCard extends StatelessWidget {
  const FolderCard({super.key, required this.folder});

  final NoteFolder folder;

  Future<void> _rename(BuildContext context) async {
    final store = context.readStore;
    final values = await promptFor(
      context,
      title: 'إعادة تسمية المجلد',
      fields: [
        PromptField(
          'اسم المجلد',
          initial: folder.name,
          validator: (name) => store.checkFolderName(name, except: folder),
        ),
      ],
    );
    if (values != null) store.renameFolder(folder, values.first);
  }

  Future<void> _delete(BuildContext context) async {
    final store = context.readStore;
    final confirmed = await confirmAction(
      context,
      title: 'حذف المجلد؟',
      message: 'ستبقى ملاحظاته محفوظة دون مجلد.',
      action: 'حذف',
    );
    if (confirmed) store.deleteFolder(folder);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final color = p.tint(folder.tint);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // لسان المجلد.
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: Container(
            width: 72,
            height: 12,
            margin: const EdgeInsetsDirectional.only(start: 14),
            decoration: BoxDecoration(
              color: color,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(12)),
            ),
          ),
        ),
        SoftCard(
          color: color,
          padding: const EdgeInsetsDirectional.fromSTEB(16, 6, 6, 14),
          onTap: () => context.push<void>(
            SearchScreen(initial: NoteFilter(folderId: folder.id)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.folder_outlined, color: p.accent(folder.tint)),
                  const Spacer(),
                  PopupMenuButton<VoidCallback>(
                    tooltip: 'خيارات ${folder.name}',
                    icon: Icon(Icons.more_vert_rounded, color: p.softText),
                    onSelected: (action) => action(),
                    itemBuilder: (_) => [
                      PopupMenuItem(
                        value: () => _rename(context),
                        child: const Text('إعادة التسمية'),
                      ),
                      PopupMenuItem(
                        value: () => _delete(context),
                        child: const Text('حذف المجلد'),
                      ),
                    ],
                  ),
                ],
              ),
              Text(
                folder.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.text.titleMedium?.copyWith(fontSize: 18),
              ),
              Text(
                ArabicFormat.notes(context.store.countInFolder(folder.id)),
                style: context.text.bodySmall?.copyWith(color: p.softText),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
