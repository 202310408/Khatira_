import 'package:flutter/material.dart';

import '../core/app_exception.dart';
import '../core/responsive.dart';
import '../core/theme/app_palette.dart';
import '../core/theme/app_theme.dart';
import '../data/app_scope.dart';
import '../data/image_service.dart';
import '../data/models.dart';
import '../widgets/app_page.dart';
import '../widgets/basics.dart';
import '../widgets/dialogs.dart';
import '../widgets/media_image.dart';
import '../widgets/media_tile.dart';

/// عارض الصور: تكبير وملء الشاشة واستبدال وإزالة.
/// إذا مُررت [note] تُعرض وسائطها فقط، وإلا تُعرض وسائط كل الملاحظات.
class MediaViewerScreen extends StatefulWidget {
  const MediaViewerScreen({super.key, this.note, required this.initialItem});

  final Note? note;
  final MediaItem initialItem;

  @override
  State<MediaViewerScreen> createState() => _MediaViewerScreenState();
}

class _MediaViewerScreenState extends State<MediaViewerScreen> {
  final _images = ImageService();
  final _transform = TransformationController();
  late MediaItem _item = widget.initialItem;
  Size _stage = Size.zero;

  @override
  void dispose() {
    _transform.dispose();
    super.dispose();
  }

  void _show(MediaItem item) {
    if (item == _item) return;
    setState(() {
      _item = item;
      _transform.value = Matrix4.identity();
    });
  }

  /// يكبّر حول منتصف الصورة.
  void _zoom(double step) {
    final current = _transform.value.getMaxScaleOnAxis();
    final scale = (current + step).clamp(1.0, 4.0);
    _transform.value = Matrix4.diagonal3Values(scale, scale, 1)
      ..setTranslationRaw(
        _stage.width / 2 * (1 - scale),
        _stage.height / 2 * (1 - scale),
        0,
      );
  }

  Future<void> _replace(Note note) async {
    final store = context.readStore;
    final old = _item;
    try {
      final picked =
          await _images.fromGallery(optimize: store.optimizeImages);
      if (!mounted) return;
      if (picked.images.isEmpty) {
        if (picked.rejected > 0) {
          context.showMessage('الصورة تالفة أو أكبر من المسموح');
        }
        return;
      }
      final created = await store.replaceImage(note, old, picked.images.first);
      if (created != null && mounted) _show(created);
    } on AppException catch (error) {
      if (mounted) context.showMessage(error.message);
    }
  }

  void _moveEarlier(Note note) {
    final index = note.media.indexOf(_item);
    if (index <= 0) {
      context.showMessage('هذا أول مرفق في الملاحظة');
      return;
    }
    context.readStore.edit(
      note,
      () => note.media.insert(index - 1, note.media.removeAt(index)),
    );
  }

  Future<void> _remove(Note note, List<MediaItem> items) async {
    final confirmed = await confirmAction(
      context,
      title: 'إزالة المرفق؟',
      message: 'سيُزال من الملاحظة ومن معرض الصور.',
      action: 'إزالة',
    );
    if (!confirmed || !mounted) return;
    final store = context.readStore;
    final removed = _item;
    final rest = items.where((item) => item != removed).toList();
    if (rest.isEmpty) {
      Navigator.of(context).pop();
    } else {
      final index = items.indexOf(removed);
      _show(rest[index.clamp(0, rest.length - 1)]);
    }
    store.removeMedia(note, removed);
  }

  void _openFullScreen() => context.push<void>(
        _FullScreenMedia(item: _item),
      );

  @override
  Widget build(BuildContext context) {
    final entries = widget.note == null
        ? context.store.allMedia
        : [
            for (final item in widget.note!.media)
              (note: widget.note!, item: item),
          ];
    context.store; // يحدّث الشاشة عند تغير مرفقات الملاحظة.
    final items = [for (final entry in entries) entry.item];
    final index = items.indexOf(_item);
    final note = index < 0 ? widget.note : entries[index].note;

    // العارض داكن دائمًا لإبراز الصور.
    return Theme(
      data: AppTheme.dark,
      child: Builder(
        builder: (context) {
          final stage = _buildStage(context);
          final panel = _buildPanel(context, items, note);
          final height = MediaQuery.sizeOf(context).height;
          return AppPage(
            title: _item.title,
            subtitle: note == null
                ? null
                : '${index + 1} من ${items.length}، ${note.displayTitle}',
            actions: [
              RoundIconButton(
                icon: Icons.fullscreen_rounded,
                label: 'ملء الشاشة',
                onPressed: _openFullScreen,
              ),
            ],
            children: [
              if (context.isPhone) ...[
                SizedBox(
                  height: (height * 0.48).clamp(200.0, 460.0),
                  child: stage,
                ),
                panel,
              ] else
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: (height - 140).clamp(260.0, 700.0),
                        child: stage,
                      ),
                    ),
                    const SizedBox(width: 24),
                    SizedBox(width: 280, child: panel),
                  ],
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildStage(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: LayoutBuilder(
        builder: (context, constraints) {
          _stage = constraints.biggest;
          return InteractiveViewer(
            transformationController: _transform,
            minScale: 1,
            maxScale: 4,
            child: MediaImage(_item, fit: BoxFit.contain, thumbnail: false),
          );
        },
      ),
    );
  }

  Widget _buildPanel(
    BuildContext context,
    List<MediaItem> items,
    Note? note,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _ZoomBar(transform: _transform, onZoom: _zoom),
        const SizedBox(height: 18),
        SizedBox(
          height: 60,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (context, i) => SizedBox.square(
              dimension: 60,
              child: MediaTile(
                item: items[i],
                radius: 16,
                selected: items[i] == _item,
                onTap: () => _show(items[i]),
              ),
            ),
          ),
        ),
        if (note != null) ...[
          const SizedBox(height: 18),
          SoftCard(
            radius: 24,
            padding: const EdgeInsets.all(6),
            child: Row(
              children: [
                _MediaAction(
                  icon: Icons.swap_horiz_rounded,
                  label: 'استبدال',
                  onTap: () => _replace(note),
                ),
                // الترتيب له معنى داخل الملاحظة فقط، لا في المعرض العام.
                if (widget.note != null)
                  _MediaAction(
                    icon: Icons.low_priority_rounded,
                    label: 'تقديم',
                    onTap: () => _moveEarlier(note),
                  ),
                _MediaAction(
                  icon: Icons.delete_outline_rounded,
                  label: 'إزالة',
                  onTap: () => _remove(note, items),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _MediaAction extends StatelessWidget {
  const _MediaAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Column(
            children: [
              Icon(icon, color: context.palette.text),
              const SizedBox(height: 4),
              Text(label, style: context.text.bodyMedium),
            ],
          ),
        ),
      ),
    );
  }
}

class _ZoomBar extends StatelessWidget {
  const _ZoomBar({required this.transform, required this.onZoom});

  final TransformationController transform;
  final ValueChanged<double> onZoom;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Container(
          padding: const EdgeInsets.all(4),
          decoration: ShapeDecoration(
            color: context.palette.surface,
            shape: const StadiumBorder(),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              RoundIconButton(
                icon: Icons.remove_rounded,
                label: 'تصغير',
                onPressed: () => onZoom(-0.25),
              ),
              SizedBox(
                width: 76,
                child: ListenableBuilder(
                  listenable: transform,
                  builder: (context, _) => Text(
                    '${(transform.value.getMaxScaleOnAxis() * 100).round()}%',
                    textAlign: TextAlign.center,
                    style: context.text.labelLarge,
                  ),
                ),
              ),
              RoundIconButton(
                icon: Icons.add_rounded,
                label: 'تكبير',
                onPressed: () => onZoom(0.25),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FullScreenMedia extends StatelessWidget {
  const _FullScreenMedia({required this.item});

  final MediaItem item;

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: AppTheme.dark,
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Stack(
          children: [
            Positioned.fill(
              child: InteractiveViewer(
                maxScale: 5,
                child: Center(child: _frame()),
              ),
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Builder(
                  builder: (context) => RoundIconButton(
                    icon: Icons.close_rounded,
                    label: 'إغلاق ملء الشاشة',
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _frame() => item.scene == null
      ? MediaImage(item, fit: BoxFit.contain, thumbnail: false)
      : AspectRatio(aspectRatio: 4 / 3, child: MediaImage(item));
}
