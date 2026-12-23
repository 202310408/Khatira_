import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import 'models.dart';

/// تحويل الملاحظة إلى ملف PDF.
///
/// حزمة pdf لها ويدجتات خاصة بها، لذلك نستخدمها بالاختصار pw
/// حتى لا تختلط بويدجتات فلاتر.
abstract final class NotePdf {
  static const _title = PdfColor.fromInt(0xFF5E3A6E);
  static const _text = PdfColor.fromInt(0xFF3B2A4A);
  static const _soft = PdfColor.fromInt(0xFFE4D8F0);
  static const _border = PdfColor.fromInt(0xFFCDBBDD);

  static Future<Uint8List> export(
    Note note,
    Future<Uint8List?> Function(String id) readImage,
  ) async {
    final regular =
        pw.Font.ttf(await rootBundle.load('assets/fonts/Tajawal-Regular.ttf'));
    final bold =
        pw.Font.ttf(await rootBundle.load('assets/fonts/Tajawal-Bold.ttf'));

    final images = <pw.Widget>[];
    for (final item in note.media) {
      if (item.scene != null) continue;
      final bytes = await readImage(item.id);
      if (bytes == null) continue;
      try {
        images.add(
          pw.Container(
            height: 280,
            margin: const pw.EdgeInsets.only(top: 14),
            child: pw.Image(pw.MemoryImage(bytes), fit: pw.BoxFit.contain),
          ),
        );
      } catch (_) {
        // صيغة لا تدعمها حزمة pdf: نكمل دون هذه الصورة.
      }
    }

    final document = pw.Document(title: note.displayTitle)
      ..addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(48),
          maxPages: 200,
          textDirection: pw.TextDirection.rtl,
          theme: pw.ThemeData.withFont(
            base: regular,
            bold: bold,
            italic: regular,
            boldItalic: bold,
          ),
          build: (_) => [
            pw.Text(
              note.displayTitle,
              style: pw.TextStyle(
                fontSize: 24,
                color: _title,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
            pw.SizedBox(height: 14),
            ..._blocks(note.blocks),
            ...images,
          ],
        ),
      );
    return document.save();
  }

  static List<pw.Widget> _blocks(List<NoteBlock> blocks) {
    final result = <pw.Widget>[];
    var number = 0;
    for (final block in blocks) {
      number = block.type == BlockType.numbered ? number + 1 : 0;
      if (block.type != BlockType.table && block.text.trim().isEmpty) continue;
      result
        ..add(_block(block, number))
        ..add(pw.SizedBox(height: 8));
    }
    return result;
  }

  static pw.Widget _block(NoteBlock block, int number) => switch (block.type) {
        BlockType.paragraph => _line(block, block.text),
        BlockType.heading => pw.Text(
            block.text,
            style: pw.TextStyle(
              fontSize: 17,
              color: _title,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
        BlockType.bullet => _line(block, '• ${block.text}'),
        BlockType.numbered => _line(block, '$number. ${block.text}'),
        BlockType.check => _check(block),
        BlockType.table => _table(block),
        BlockType.code => _code(block),
        BlockType.link => pw.UrlLink(
            destination: block.url,
            child: pw.Text(
              block.text,
              style: const pw.TextStyle(
                fontSize: 13,
                color: _title,
                decoration: pw.TextDecoration.underline,
              ),
            ),
          ),
      };

  static pw.Widget _line(NoteBlock block, String text) => pw.Text(
        text,
        style: pw.TextStyle(
          fontSize: 13,
          lineSpacing: 4,
          color: _text,
          fontWeight: block.bold ? pw.FontWeight.bold : pw.FontWeight.normal,
          decoration: pw.TextDecoration.combine([
            if (block.underline) pw.TextDecoration.underline,
            if (block.strike || block.done) pw.TextDecoration.lineThrough,
          ]),
        ),
      );

  static pw.Widget _check(NoteBlock block) => pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Container(
            width: 11,
            height: 11,
            margin: const pw.EdgeInsets.only(top: 2),
            decoration: pw.BoxDecoration(
              color: block.done ? _title : null,
              border: pw.Border.all(color: _title),
              borderRadius: pw.BorderRadius.circular(3),
            ),
          ),
          pw.SizedBox(width: 8),
          pw.Expanded(child: _line(block, block.text)),
        ],
      );

  /// الكود إنجليزي غالبًا، فيُكتب من اليسار إلى اليمين.
  static pw.Widget _code(NoteBlock block) => pw.Directionality(
        textDirection: pw.TextDirection.ltr,
        child: pw.Container(
          width: double.infinity,
          padding: const pw.EdgeInsets.all(10),
          decoration: pw.BoxDecoration(
            color: _soft,
            borderRadius: pw.BorderRadius.circular(8),
          ),
          child: pw.Text(
            block.text,
            style: const pw.TextStyle(fontSize: 11, color: _text),
          ),
        ),
      );

  /// نثبّت الاتجاه ونعكس الأعمدة، ليبدأ الجدول من اليمين في كل إصدارات الحزمة.
  static pw.Widget _table(NoteBlock block) => pw.Directionality(
        textDirection: pw.TextDirection.ltr,
        child: pw.Table(
          border: pw.TableBorder.all(color: _border),
          defaultColumnWidth: const pw.FlexColumnWidth(),
          children: [
            for (final (index, row) in block.cells.indexed)
              pw.TableRow(
                decoration:
                    index == 0 ? const pw.BoxDecoration(color: _soft) : null,
                children: [
                  for (final cell in row.reversed) _cell(cell, index == 0),
                ],
              ),
          ],
        ),
      );

  static pw.Widget _cell(String text, bool isHeader) => pw.Padding(
        padding: const pw.EdgeInsets.all(6),
        child: pw.Text(
          text,
          textDirection: pw.TextDirection.rtl,
          textAlign: pw.TextAlign.center,
          style: pw.TextStyle(
            fontSize: 12,
            color: _text,
            fontWeight: isHeader ? pw.FontWeight.bold : pw.FontWeight.normal,
          ),
        ),
      );
}
