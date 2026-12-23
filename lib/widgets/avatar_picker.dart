import 'package:flutter/material.dart';

import '../core/theme/app_palette.dart';
import '../data/models.dart';
import 'scene_art.dart';

/// صورة شخصية تفتح نافذة اختيار عند الضغط.
class AvatarButton extends StatelessWidget {
  const AvatarButton({
    super.key,
    required this.scene,
    required this.onChanged,
    this.size = 64,
  });

  final Scene scene;
  final ValueChanged<Scene> onChanged;
  final double size;

  Future<void> _pick(BuildContext context) async {
    final picked = await showDialog<Scene>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: context.palette.background,
        title: Text('اختاري صورتكِ', style: context.text.titleLarge),
        content: Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            for (final option in Scene.values)
              InkWell(
                customBorder: const CircleBorder(),
                onTap: () => Navigator.pop(context, option),
                child: SceneAvatar(
                  option,
                  size: 72,
                  border: option == scene ? 4 : 0,
                ),
              ),
          ],
        ),
      ),
    );
    if (picked != null) onChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'تغيير الصورة الشخصية',
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: () => _pick(context),
        child: SceneAvatar(scene, size: size, border: 3),
      ),
    );
  }
}
