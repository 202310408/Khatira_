import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../core/arabic_format.dart';
import '../core/app_exception.dart';
import '../core/responsive.dart';
import '../core/theme/app_palette.dart';
import '../data/app_scope.dart';
import '../data/image_service.dart';
import '../data/models.dart';
import '../widgets/app_page.dart';
import '../widgets/basics.dart';
import '../widgets/dialogs.dart';
import '../widgets/media_tile.dart';

class AttachScreen extends StatefulWidget {
  const AttachScreen({super.key, required this.note});

  final Note note;

  @override
  State<AttachScreen> createState() => _AttachScreenState();
}

class _AttachScreenState extends State<AttachScreen> {
  final _items = <MediaItem>[];
  final _images = ImageService();

  /// صور اختيرت ولم تُحفظ بعد، مفتاحها معرّف المرفق.
  final _bytes = <String, Uint8List>{};
  bool _busy = false;

  /// يفتح معرض الجهاز أو الكاميرا.
  Future<void> _pick({required bool camera}) async {
    if (_busy) return;
    setState(() => _busy = true);
    final optimize = context.readStore.optimizeImages;
    try {
      final picked = camera
          ? await _images.fromCamera(optimize: optimize)
          : await _images.fromGallery(optimize: optimize);
      if (!mounted) return;
      setState(() {
        for (final bytes in picked.images) {
          final item = MediaItem(
            title: camera ? 'صورة من الكاميرا' : 'صورة من المعرض',
            sizeMb: bytes.length / 1048576,
          );
          _items.add(item);
          _bytes[item.id] = bytes;
        }
      });
      if (picked.rejected > 0) {
        context.showMessage('تجاوزنا صورًا تالفة أو أكبر من المسموح');
      }
    } on AppException catch (error) {
      if (mounted) context.showMessage(error.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _reorder(int from, int to) {
    setState(() {
      final target = to > from ? to - 1 : to;
      _items.insert(target, _items.removeAt(from));
    });
  }

  Future<void> _save() async {
    setState(() => _busy = true);
    final saved =
        await context.readStore.addMedia(widget.note, _items, _bytes);
    if (!mounted) return;
    setState(() => _busy = false);
    if (saved) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final store = context.store;
    return AppPage(
      title: 'إضافة صور',
      maxWidth: Breakpoints.reading,
      footer: PageFooter(
        child: PrimaryButton(
          label: _items.isEmpty
              ? 'اختاري مرفقًا أولًا'
              : 'إضافة ${ArabicFormat.attachments(_items.length)}',
          onPressed: _items.isEmpty || _busy ? null : _save,
        ),
      ),
      children: [
        AdaptiveGrid(
          minTileWidth: 120,
          maxColumns: 2,
          children: [
            _SourceCard(
              icon: Icons.photo_library_outlined,
              label: 'المعرض',
              tint: NoteTint.lilac,
              onTap: () => _pick(camera: false),
            ),
            _SourceCard(
              icon: Icons.photo_camera_outlined,
              label: 'الكاميرا',
              tint: NoteTint.rose,
              onTap: () => _pick(camera: true),
            ),
          ],
        ),
        if (_busy) const LinearProgressIndicator(),
        if (_items.isEmpty)
          const EmptyState(
            icon: Icons.add_photo_alternate_outlined,
            message: 'اختاري صورًا من جهازكِ لتظهر هنا',
          )
        else ...[
          SectionTitle(
            'المرفقات المختارة',
            trailing: Text('اسحبي للترتيب', style: context.text.bodySmall),
          ),
          ReorderableListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            buildDefaultDragHandles: false,
            itemCount: _items.length,
            onReorder: _reorder,
            itemBuilder: (context, index) {
              final item = _items[index];
              return Padding(
                key: ValueKey(item.id),
                padding: const EdgeInsets.only(bottom: 10),
                child: _AttachmentRow(
                  item: item,
                  bytes: _bytes[item.id],
                  index: index,
                  onRemove: () => setState(
                    () => _bytes.remove(_items.removeAt(index).id),
                  ),
                ),
              );
            },
          ),
        ],
        SoftCard(
          color: context.palette.surfaceSoft,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          child: Column(
            children: [
              SwitchRow(
                title: 'تحسين الصور تلقائيًا',
                subtitle: 'حجم أصغر مع الحفاظ على الوضوح',
                value: store.optimizeImages,
                onChanged: (value) =>
                    store.update(() => store.optimizeImages = value),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SourceCard extends StatelessWidget {
  const _SourceCard({
    required this.icon,
    required this.label,
    required this.tint,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final NoteTint tint;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return SoftCard(
      color: p.tint(tint),
      radius: 24,
      padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 6),
      onTap: onTap,
      child: Column(
        children: [
          Icon(icon, size: 30, color: p.accent(tint)),
          const SizedBox(height: 8),
          Text(
            label,
            textAlign: TextAlign.center,
            style: context.text.labelLarge,
          ),
        ],
      ),
    );
  }
}

class _AttachmentRow extends StatelessWidget {
  const _AttachmentRow({
    required this.item,
    required this.index,
    this.bytes,
    required this.onRemove,
  });

  final MediaItem item;
  final Uint8List? bytes;
  final int index;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return SoftCard(
      radius: 20,
      padding: const EdgeInsets.all(10),
      child: Row(
        children: [
          SizedBox(
            width: 68,
            height: 60,
            child: MediaTile(
              item: item,
              bytes: bytes,
              radius: 14,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.title, style: context.text.labelLarge),
                Text(
                  ArabicFormat.size(item.sizeMb),
                  style: context.text.bodySmall,
                ),
              ],
            ),
          ),
          RoundIconButton(
            icon: Icons.delete_outline_rounded,
            label: 'حذف ${item.title}',
            background: p.tint(NoteTint.rose),
            foreground: p.accent(NoteTint.rose),
            onPressed: onRemove,
          ),
          ReorderableDragStartListener(
            index: index,
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Icon(Icons.drag_handle_rounded, color: p.muted),
            ),
          ),
        ],
      ),
    );
  }
}
