import 'package:flutter/material.dart';

import '../core/arabic_format.dart';
import '../core/responsive.dart';
import '../core/theme/app_palette.dart';
import '../data/app_scope.dart';
import '../data/models.dart';
import '../widgets/app_page.dart';
import '../widgets/basics.dart';
import '../widgets/note_card.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key, this.initial});

  /// تصفية مبدئية، مثل فتح مجلد أو وسم معين.
  final NoteFilter? initial;

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  late NoteFilter _filter = widget.initial ?? const NoteFilter();
  late final _query = TextEditingController(text: _filter.query);

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  void _apply(NoteFilter filter) => setState(() => _filter = filter);

  void _clear() {
    _query.clear();
    _apply(const NoteFilter());
  }

  @override
  Widget build(BuildContext context) {
    final store = context.store;
    final p = context.palette;
    final results = store.search(_filter);
    final f = _filter;

    return AppPage(
      gap: 14,
      header: Row(
        children: [
          const AppBackButton(),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: _query,
              autofocus: widget.initial == null,
              textInputAction: TextInputAction.search,
              onChanged: (value) => _apply(f.copyWith(query: value)),
              decoration: InputDecoration(
                hintText: 'العناوين والنصوص والوسوم',
                prefixIcon: Icon(Icons.search_rounded, color: p.link),
              ),
            ),
          ),
        ],
      ),
      children: [
        SoftCard(
          color: p.surfaceSoft,
          radius: 24,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  AppChip(
                    label: 'هذا الشهر',
                    selected: f.thisMonth,
                    onTap: () => _apply(f.copyWith(thisMonth: !f.thisMonth)),
                  ),
                  AppChip(
                    label: 'المثبتة',
                    selected: f.pinnedOnly,
                    onTap: () => _apply(f.copyWith(pinnedOnly: !f.pinnedOnly)),
                  ),
                  AppChip(
                    label: 'فيها وسائط',
                    selected: f.withMedia,
                    onTap: () => _apply(f.copyWith(withMedia: !f.withMedia)),
                  ),
                  AppChip(
                    label: 'مهام غير مكتملة',
                    selected: f.openChecks,
                    onTap: () => _apply(f.copyWith(openChecks: !f.openChecks)),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text('المجلد', style: context.text.labelMedium),
              const SizedBox(height: 8),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final folder in store.folders)
                      Padding(
                        padding: const EdgeInsetsDirectional.only(end: 8),
                        child: AppChip(
                          label: folder.name,
                          selected: f.folderId == folder.id,
                          onTap: () => _apply(
                            f.copyWith(
                              folderId: () =>
                                  f.folderId == folder.id ? null : folder.id,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Text('اللون', style: context.text.labelMedium),
              const SizedBox(height: 8),
              TintPicker(
                selected: f.tint,
                onChanged: (tint) => _apply(
                  f.copyWith(tint: () => f.tint == tint ? null : tint),
                ),
              ),
            ],
          ),
        ),
        SectionTitle(
          ArabicFormat.results(results.length),
          trailing: TextButton(
            onPressed: _clear,
            child: const Text('مسح التصفية'),
          ),
        ),
        if (results.isEmpty)
          const EmptyState(
            icon: Icons.search_off_rounded,
            message: 'لم نجد ملاحظة مطابقة. جربي كلمة أخرى أو خففي التصفية.',
          )
        else
          AdaptiveGrid(
            minTileWidth: 280,
            maxColumns: 3,
            children: [
              for (final note in results)
                NoteCard(note: note, highlight: f.query, showCover: true),
            ],
          ),
      ],
    );
  }
}
