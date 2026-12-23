import 'dart:convert';

import 'package:flutter/material.dart';

import '../core/app_exception.dart';
import '../core/responsive.dart';
import '../core/theme/app_palette.dart';
import '../data/app_scope.dart';
import '../data/file_service.dart';
import '../data/models.dart';
import '../data/note_markdown.dart';
import '../data/note_pdf.dart';
import '../widgets/app_page.dart';
import '../widgets/basics.dart';
import '../widgets/dialogs.dart';

class BackupScreen extends StatefulWidget {
  const BackupScreen({super.key});

  @override
  State<BackupScreen> createState() => _BackupScreenState();
}

class _BackupScreenState extends State<BackupScreen> {
  /// تمنع بدء عملية ثانية قبل انتهاء الأولى.
  bool _busy = false;

  /// ينفذ العملية ويعرض رسالة النجاح التي تعيدها، أو رسالة الخطأ.
  Future<void> _run(Future<String?> Function() job) async {
    if (_busy) return;
    setState(() => _busy = true);
    String? message;
    try {
      message = await job();
    } on AppException catch (error) {
      message = error.message;
    } catch (_) {
      message = 'تعذر إكمال العملية، حاولي مرة أخرى';
    }
    if (!mounted) return;
    setState(() => _busy = false);
    if (message != null) context.showMessage(message);
  }

  void _createBackup() {
    final store = context.readStore;
    _run(() async {
      final date = DateTime.now().toIso8601String().substring(0, 10);
      final saved = await FileService.save(
        name: 'khatira_backup_$date.zip',
        bytes: await store.createBackup(),
        mimeType: 'application/zip',
      );
      return saved ? 'حُفظت النسخة الاحتياطية' : null;
    });
  }

  void _restoreBackup() {
    final store = context.readStore;
    _run(() async {
      final file = await FileService.pickBackup();
      if (file == null || !mounted) return null;
      final confirmed = await confirmAction(
        context,
        title: 'استعادة النسخة؟',
        message: 'ستحل محتويات النسخة محل كل ملاحظاتكِ الحالية. '
            'يبقى الرمز السري كما هو.',
        action: 'استعادة',
      );
      if (!confirmed) return null;
      return await store.restoreBackup(file) ? 'رجعت ملاحظاتكِ' : null;
    });
  }

  Future<void> _exportPdf() async {
    final store = context.readStore;
    final note = await _pickNote();
    if (note == null) return;
    await _run(() async {
      final saved = await FileService.save(
        name: '${FileService.safeName(note.displayTitle)}.pdf',
        bytes: await NotePdf.export(note, store.readImage),
        mimeType: 'application/pdf',
      );
      return saved ? 'حُفظ ملف بي دي إف' : null;
    });
  }

  Future<void> _exportMarkdown() async {
    final note = await _pickNote();
    if (note == null) return;
    await _run(() async {
      final saved = await FileService.save(
        name: '${FileService.safeName(note.displayTitle)}.md',
        bytes: utf8.encode(NoteMarkdown.export(note)),
        mimeType: 'text/markdown',
      );
      return saved ? 'حُفظ ملف ماركداون' : null;
    });
  }

  Future<Note?> _pickNote() async {
    final notes = context.readStore.activeNotes;
    if (notes.isEmpty) {
      context.showMessage('لا توجد ملاحظات للتصدير');
      return null;
    }
    return showModalBottomSheet<Note>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      constraints: const BoxConstraints(maxWidth: 560),
      builder: (context) => ListView(
        shrinkWrap: true,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text('اختاري ملاحظة', style: context.text.titleLarge),
          ),
          for (final note in notes)
            ListTile(
              title: Text(note.displayTitle, style: context.text.bodyLarge),
              onTap: () => Navigator.pop(context, note),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final sage = p.accent(NoteTint.sage);

    return AppPage(
      title: 'النسخ والتصدير',
      maxWidth: Breakpoints.reading,
      children: [
        if (_busy) const LinearProgressIndicator(),
        SoftCard(
          color: p.tint(NoteTint.sage),
          radius: 28,
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'احفظي ذكرياتكِ في أمان',
                style: context.text.titleLarge
                    ?.copyWith(fontSize: 22, color: sage),
              ),
              Text(
                'ملف مضغوط واحد يشمل كل ما يلي',
                style: context.text.bodyMedium?.copyWith(color: p.softText),
              ),
              const SizedBox(height: 14),
              AdaptiveGrid(
                minTileWidth: 120,
                maxColumns: 3,
                children: [
                  for (final part in const [
                    'الملاحظات',
                    'المجلدات',
                    'الوسوم',
                    'القوالب',
                    'الإعدادات',
                    'الصور',
                  ])
                    Row(
                      children: [
                        Icon(Icons.check_rounded, size: 20, color: sage),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(part, style: context.text.bodyLarge),
                        ),
                      ],
                    ),
                ],
              ),
              const SizedBox(height: 16),
              PrimaryButton(
                label: 'إنشاء نسخة الآن',
                icon: Icons.save_alt_rounded,
                background: sage,
                foreground: p.background,
                onPressed: _busy ? null : _createBackup,
              ),
              const SizedBox(height: 10),
              PrimaryButton(
                label: 'استعادة نسخة سابقة',
                icon: Icons.restore_rounded,
                background: p.background,
                foreground: sage,
                onPressed: _busy ? null : _restoreBackup,
              ),
            ],
          ),
        ),
        const SectionTitle('تصدير ملاحظة'),
        LinkRow(
          icon: Icons.picture_as_pdf_outlined,
          tint: NoteTint.rose,
          title: 'ملف بي دي إف',
          subtitle: 'جاهز للطباعة والمشاركة',
          onTap: _exportPdf,
        ),
        LinkRow(
          icon: Icons.code_rounded,
          tint: NoteTint.lilac,
          title: 'ملف ماركداون',
          subtitle: 'نص منسق يفتح في أي محرر',
          onTap: _exportMarkdown,
        ),
        Text(
          'كل النسخ تُحفظ على جهازكِ فقط',
          textAlign: TextAlign.center,
          style: context.text.bodyMedium?.copyWith(color: p.muted),
        ),
      ],
    );
  }
}
