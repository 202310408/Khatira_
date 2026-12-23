import 'package:flutter/material.dart';

import '../core/arabic_format.dart';
import '../core/responsive.dart';
import '../core/theme/app_palette.dart';
import '../data/app_scope.dart';
import '../data/app_store.dart';
import '../widgets/app_navigation.dart';
import '../widgets/app_page.dart';
import '../widgets/basics.dart';
import '../widgets/dialogs.dart';
import '../widgets/note_card.dart';
import '../widgets/scene_art.dart';
import 'search_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.onOpenTab});

  final ValueChanged<AppTab> onOpenTab;

  @override
  Widget build(BuildContext context) {
    final store = context.store;
    final p = context.palette;
    final pinned = store.pinnedNotes;
    final recent = store.recentNotes;
    final name = store.userName;
    final greeting = ArabicFormat.greeting();

    return AppPage(
      gap: 14,
      header: Row(
        children: [
          InkWell(
            customBorder: const CircleBorder(),
            onTap: () => onOpenTab(AppTab.settings),
            child: Semantics(
              button: true,
              label: 'ملفي الشخصي',
              child: SceneAvatar(store.avatar),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name.isEmpty ? greeting : '$greeting، $name',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.headlineMedium?.copyWith(fontSize: 25),
                ),
                Text(
                  'خذي نفسًا، ثم اكتبي ما يخطر لكِ',
                  style: context.text.bodyMedium?.copyWith(color: p.muted),
                ),
              ],
            ),
          ),
        ],
      ),
      children: [
        SoftCard(
          radius: 26,
          onTap: () => context.push<void>(const SearchScreen()),
          child: Row(
            children: [
              const Icon(Icons.search_rounded),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'ابحثي في ملاحظاتكِ',
                  style: context.text.bodyLarge?.copyWith(color: p.muted),
                ),
              ),
            ],
          ),
        ),
        if (pinned.isNotEmpty) ...[
          SectionTitle(
            'المثبتة',
            trailing: Text(
              '${pinned.length} من ${AppStore.maxPinned}',
              style: context.text.bodySmall,
            ),
          ),
          AdaptiveGrid(
            minTileWidth: 90,
            maxColumns: 3,
            children: [for (final note in pinned) PinnedNoteCard(note: note)],
          ),
        ],
        SectionTitle(
          'الأحدث',
          trailing: TextButton(
            onPressed: () => onOpenTab(AppTab.folders),
            child: const Text('كل المجلدات'),
          ),
        ),
        if (recent.isEmpty)
          const EmptyState(
            icon: Icons.edit_note_rounded,
            message: 'صفحتكِ بيضاء وهادئة. اضغطي على الزائد واكتبي أول ملاحظة.',
          )
        else
          AdaptiveGrid(
            minTileWidth: 280,
            maxColumns: 3,
            children: [for (final note in recent) NoteCard(note: note)],
          ),
      ],
    );
  }
}
