import 'package:flutter/material.dart';

import '../core/responsive.dart';
import '../data/app_scope.dart';
import '../widgets/app_page.dart';
import '../widgets/basics.dart';
import '../widgets/dialogs.dart';
import '../widgets/media_tile.dart';
import 'media_viewer_screen.dart';

class GalleryScreen extends StatelessWidget {
  const GalleryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final items = [
      for (final entry in context.store.allMedia) entry.item,
    ];
    return AppPage(
      title: 'معرض الصور',
      children: [
        if (items.isEmpty)
          const EmptyState(
            icon: Icons.photo_library_outlined,
            message: 'الصور التي تضيفينها إلى ملاحظاتكِ ستظهر هنا',
          )
        else
          MasonryColumns(
            itemCount: items.length,
            itemBuilder: (context, index) => MediaTile(
              item: items[index],
              onTap: () => context.push<void>(
                MediaViewerScreen(initialItem: items[index]),
              ),
            ),
          ),
      ],
    );
  }
}
