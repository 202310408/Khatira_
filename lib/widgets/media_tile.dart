import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../data/models.dart';
import 'media_image.dart';

/// مصغّرة صورة.
class MediaTile extends StatelessWidget {
  const MediaTile({
    super.key,
    required this.item,
    this.bytes,
    this.onTap,
    this.radius = 20,
    this.selected = false,
  });

  final MediaItem item;
  final Uint8List? bytes;
  final VoidCallback? onTap;
  final double radius;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: onTap != null,
      selected: selected,
      label: item.title,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: Stack(
          fit: StackFit.expand,
          children: [
            MediaImage(item, bytes: bytes),
            if (selected)
              DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(radius),
                  border: Border.all(color: const Color(0xFFE9B9C8), width: 3),
                ),
              ),
            Material(
              type: MaterialType.transparency,
              child: InkWell(onTap: onTap),
            ),
          ],
        ),
      ),
    );
  }
}
