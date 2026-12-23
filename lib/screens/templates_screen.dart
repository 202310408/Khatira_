import 'package:flutter/material.dart';

import '../core/responsive.dart';
import '../core/theme/app_palette.dart';
import '../core/validators.dart';
import '../data/app_scope.dart';
import '../data/models.dart';
import '../data/template_outline.dart';
import '../widgets/app_page.dart';
import '../widgets/basics.dart';
import '../widgets/dialogs.dart';
import '../widgets/note_actions.dart';

class TemplatesScreen extends StatefulWidget {
  const TemplatesScreen({super.key});

  @override
  State<TemplatesScreen> createState() => _TemplatesScreenState();
}

class _TemplatesScreenState extends State<TemplatesScreen> {
  bool _mine = false;
  String? _selectedId;

  void _select(NoteTemplate template) => setState(() {
        _mine = template.isCustom;
        _selectedId = template.id;
      });

  /// ينشئ قالبًا جديدًا أو يعدّل [template].
  /// القوالب الجاهزة لا تتغير؛ تعديلها يُحفظ كنسخة في «قوالبي».
  Future<void> _edit([NoteTemplate? template]) async {
    final store = context.readStore;
    final values = await promptFor(
      context,
      title: template == null ? 'قالب جديد' : 'تعديل القالب',
      fields: [
        PromptField('اسم القالب',
            initial: template?.name ?? '', validator: Validators.required),
        PromptField('التصنيف',
            initial: template?.category ?? 'قوالبي',
            validator: Validators.required),
        PromptField('الوصف', initial: template?.description ?? ''),
        PromptField(
          'المحتوى',
          lines: 7,
          initial: template == null
              ? '# عنوان\n- نقطة\n[] مهمة'
              : TemplateOutline.write(template.blocks),
        ),
      ],
    );
    if (values == null || !mounted) return;
    final [name, category, description, outline] = values;
    final blocks = TemplateOutline.read(outline);

    if (template != null && template.isCustom) {
      store.updateTemplate(template, () {
        template
          ..name = name
          ..category = category
          ..description = description
          ..blocks = blocks;
      });
    } else {
      final created = NoteTemplate(
        name: name,
        category: category,
        description: description,
        tint: template?.tint ?? NoteTint.lilac,
        icon: template?.icon ?? TemplateIcon.custom,
        blocks: blocks,
        isCustom: true,
      );
      store.addTemplate(created);
      _select(created);
    }
  }

  Future<void> _delete(NoteTemplate template) async {
    final store = context.readStore;
    final confirmed = await confirmAction(
      context,
      title: 'حذف القالب؟',
      message: 'الملاحظات التي أنشأتِها منه لن تتأثر.',
      action: 'حذف',
    );
    if (confirmed) store.deleteTemplate(template);
  }

  @override
  Widget build(BuildContext context) {
    final templates = [
      for (final t in context.store.templates)
        if (t.isCustom == _mine) t,
    ];
    final selected = templates.isEmpty
        ? null
        : templates.firstWhere(
            (t) => t.id == _selectedId,
            orElse: () => templates.first,
          );

    return AppPage(
      title: 'القوالب',
      showBack: false,
      gap: 14,
      actions: [
        RoundIconButton(
          icon: Icons.add_rounded,
          label: 'قالب جديد',
          onPressed: () => _edit(),
        ),
      ],
      children: [
        Wrap(
          spacing: 8,
          children: [
            AppChip(
              label: 'الجاهزة',
              selected: !_mine,
              onTap: () => setState(() => _mine = false),
            ),
            AppChip(
              label: 'قوالبي',
              selected: _mine,
              onTap: () => setState(() => _mine = true),
            ),
          ],
        ),
        if (selected == null)
          const EmptyState(
            icon: Icons.dashboard_customize_outlined,
            message: 'أنشئي قالبكِ الأول، أو انسخي قالبًا جاهزًا وعدّليه',
          )
        else ...[
          _TemplatePreview(
            template: selected,
            onUse: () => openNote(context, template: selected),
            onEdit: () => _edit(selected),
            onDuplicate: () {
              _select(context.readStore.duplicateTemplate(selected));
              context.showMessage('أُضيفت نسخة إلى قوالبي');
            },
            onDelete: selected.isCustom ? () => _delete(selected) : null,
          ),
          AdaptiveGrid(
            minTileWidth: 150,
            children: [
              for (final template in templates)
                _TemplateCard(
                  template: template,
                  selected: template == selected,
                  onTap: () => _select(template),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

class _TemplatePreview extends StatelessWidget {
  const _TemplatePreview({
    required this.template,
    required this.onUse,
    required this.onEdit,
    required this.onDuplicate,
    this.onDelete,
  });

  final NoteTemplate template;
  final VoidCallback onUse;
  final VoidCallback onEdit;
  final VoidCallback onDuplicate;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final accent = p.accent(template.tint);

    Widget action(IconData icon, String label, VoidCallback onPressed) =>
        RoundIconButton(
          icon: icon,
          label: label,
          background: p.background,
          foreground: accent,
          iconSize: 22,
          onPressed: onPressed,
        );

    return SoftCard(
      color: p.tint(template.tint),
      radius: 28,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _PaperPreview(template: template),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      template.name,
                      style: context.text.titleLarge?.copyWith(fontSize: 21),
                    ),
                    Text(
                      template.description,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.bodyMedium
                          ?.copyWith(color: p.softText),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        action(Icons.edit_outlined, 'تعديل القالب', onEdit),
                        action(Icons.copy_rounded, 'نسخ القالب', onDuplicate),
                        if (onDelete != null)
                          action(
                            Icons.delete_outline_rounded,
                            'حذف القالب',
                            onDelete!,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          PrimaryButton(label: 'استخدام القالب', onPressed: onUse),
        ],
      ),
    );
  }
}

/// ورقة صغيرة تعرض أول أسطر القالب.
class _PaperPreview extends StatelessWidget {
  const _PaperPreview({required this.template});

  final NoteTemplate template;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      width: 112,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: p.background,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final block in template.blocks.take(6))
            block.type == BlockType.heading
                ? Text(
                    block.text,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.titleMedium
                        ?.copyWith(fontSize: 13, color: p.title),
                  )
                : Container(
                    height: 7,
                    margin: const EdgeInsets.symmetric(vertical: 5),
                    decoration: BoxDecoration(
                      color: p.border,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
        ],
      ),
    );
  }
}

class _TemplateCard extends StatelessWidget {
  const _TemplateCard({
    required this.template,
    required this.selected,
    required this.onTap,
  });

  final NoteTemplate template;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return SoftCard(
      color: p.tint(template.tint),
      borderColor: selected ? p.link : null,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(template.icon.data, color: p.accent(template.tint)),
          const SizedBox(height: 12),
          Text(
            template.category,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.text.titleMedium,
          ),
          Text(
            template.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.text.bodySmall?.copyWith(color: p.softText),
          ),
        ],
      ),
    );
  }
}
