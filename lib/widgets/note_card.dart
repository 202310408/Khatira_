import 'package:flutter/material.dart';

import '../core/arabic_format.dart';
import '../core/theme/app_palette.dart';
import '../data/app_scope.dart';
import '../data/models.dart';
import 'basics.dart';
import 'media_image.dart';
import 'note_actions.dart';

/// بطاقة الملاحظة المستخدمة في الرئيسية والبحث والأرشيف وسلة المهملات.
class NoteCard extends StatelessWidget {
  const NoteCard({
    super.key,
    required this.note,
    this.highlight = '',
    this.showCover = false,
    this.badge,
    this.footer,
    this.readOnly = false,
  });

  final Note note;

  /// كلمة البحث التي تُبرز داخل النص.
  final String highlight;
  final bool showCover;
  final String? badge;
  final Widget? footer;

  /// بطاقات سلة المهملات لا تفتح المحرر.
  final bool readOnly;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final folder = context.store.folderOf(note);
    final checks = note.checks.length;
    final showProgress = checks > 0 && highlight.trim().isEmpty;
    final date = ArabicFormat.date(note.deletedAt ?? note.updatedAt);
    final meta = [
      if (showProgress) 'أُنجز ${note.checksDone} من $checks',
      if (folder != null) folder.name,
      note.deletedAt == null ? date : 'حُذفت $date',
    ].join('، ');

    return SoftCard(
      color: p.tint(note.tint),
      onTap: readOnly ? null : () => openNote(context, note: note),
      onLongPress: readOnly ? null : () => showNoteActions(context, note),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: _Highlighted(
                            text: note.displayTitle,
                            query: highlight,
                            maxLines: 1,
                            style: context.text.titleMedium,
                          ),
                        ),
                        if (badge != null) _Badge(badge!),
                      ],
                    ),
                    const SizedBox(height: 4),
                    if (showProgress)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: ChecklistProgress(
                          value: note.checksDone / checks,
                          track: p.background,
                        ),
                      )
                    else if (note.plainText.isNotEmpty)
                      _Highlighted(
                        text: note.plainText,
                        query: highlight,
                        maxLines: 2,
                        style: context.text.bodyMedium
                            ?.copyWith(color: p.softText),
                      ),
                    const SizedBox(height: 2),
                    Text(
                      meta,
                      style: context.text.bodySmall
                          ?.copyWith(color: p.softText, fontSize: 13),
                    ),
                  ],
                ),
              ),
              if (showCover && note.media.isNotEmpty) ...[
                const SizedBox(width: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: SizedBox.square(
                    dimension: 76,
                    child: MediaImage(note.media.first),
                  ),
                ),
              ],
            ],
          ),
          if (footer != null) ...[const SizedBox(height: 10), footer!],
        ],
      ),
    );
  }
}

/// بطاقة الملاحظة المثبتة: صورة في الأعلى وعنوان.
class PinnedNoteCard extends StatelessWidget {
  const PinnedNoteCard({super.key, required this.note});

  final Note note;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return SoftCard(
      color: p.tint(note.tint),
      padding: EdgeInsets.zero,
      onTap: () => openNote(context, note: note),
      onLongPress: () => showNoteActions(context, note),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 80,
            child: note.media.isEmpty
                ? Icon(
                    Icons.push_pin_rounded,
                    size: 30,
                    color: p.accent(note.tint),
                  )
                : MediaImage(note.media.first),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  note.displayTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.titleMedium?.copyWith(fontSize: 16),
                ),
                Text(
                  ArabicFormat.date(note.updatedAt),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.bodySmall
                      ?.copyWith(color: p.softText, fontSize: 13),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      margin: const EdgeInsetsDirectional.only(start: 8),
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 4),
      decoration: ShapeDecoration(
        color: p.tint(NoteTint.butter),
        shape: const StadiumBorder(),
      ),
      child: Text(
        label,
        style: context.text.bodySmall
            ?.copyWith(color: p.accent(NoteTint.butter)),
      ),
    );
  }
}

class _Highlighted extends StatelessWidget {
  const _Highlighted({
    required this.text,
    required this.query,
    required this.maxLines,
    this.style,
  });

  final String text;
  final String query;
  final int maxLines;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final q = query.trim();
    final pattern = q.isEmpty
        ? null
        : RegExp(RegExp.escape(q), caseSensitive: false);
    final spans = <TextSpan>[];
    if (pattern == null) {
      spans.add(TextSpan(text: text));
    } else {
      text.splitMapJoin(
        pattern,
        onMatch: (match) {
          spans.add(
            TextSpan(
              text: match[0],
              style: TextStyle(
                color: context.palette.title,
                backgroundColor: context.palette.background,
                fontWeight: FontWeight.w700,
              ),
            ),
          );
          return '';
        },
        onNonMatch: (rest) {
          spans.add(TextSpan(text: rest));
          return '';
        },
      );
    }
    return Text.rich(
      TextSpan(children: spans),
      maxLines: maxLines,
      overflow: TextOverflow.ellipsis,
      style: style,
    );
  }
}
