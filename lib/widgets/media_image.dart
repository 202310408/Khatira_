import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../core/theme/app_palette.dart';
import '../data/app_scope.dart';
import '../data/models.dart';
import 'scene_art.dart';

/// يعرض مرفقًا: صورة حقيقية من قاعدة البيانات أو رسمًا تجريبيًا.
class MediaImage extends StatefulWidget {
  const MediaImage(
    this.item, {
    super.key,
    this.bytes,
    this.fit = BoxFit.cover,
    this.thumbnail = true,
  });

  final MediaItem item;

  /// صورة اختيرت ولم تُحفظ بعد.
  final Uint8List? bytes;
  final BoxFit fit;

  /// يفك الصورة بحجم أصغر لتوفير الذاكرة.
  final bool thumbnail;

  @override
  State<MediaImage> createState() => _MediaImageState();
}

class _MediaImageState extends State<MediaImage> {
  Future<Uint8List?>? _loading;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(MediaImage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.item.id != widget.item.id) _load();
  }

  void _load() {
    final stored = widget.item.scene == null && widget.bytes == null;
    _loading = stored ? context.readStore.readImage(widget.item.id) : null;
  }

  @override
  Widget build(BuildContext context) {
    final scene = widget.item.scene;
    if (scene != null) return SceneArt(scene);
    final bytes = widget.bytes;
    if (bytes != null) return _image(bytes);
    return FutureBuilder<Uint8List?>(
      future: _loading,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return _placeholder(context);
        }
        final data = snapshot.data;
        return data == null
            ? _placeholder(context, icon: Icons.broken_image_outlined)
            : _image(data);
      },
    );
  }

  Widget _image(Uint8List bytes) => SizedBox.expand(
        child: Image.memory(
          bytes,
          fit: widget.fit,
          gaplessPlayback: true,
          cacheWidth: widget.thumbnail ? 600 : null,
          semanticLabel: widget.item.title,
          errorBuilder: (context, _, __) =>
              _placeholder(context, icon: Icons.broken_image_outlined),
        ),
      );

  Widget _placeholder(BuildContext context, {IconData? icon}) => ColoredBox(
        color: context.palette.surfaceSoft,
        child: SizedBox.expand(
          child: icon == null
              ? null
              : Icon(icon, color: context.palette.muted),
        ),
      );
}
