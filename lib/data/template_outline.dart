import 'models.dart';

/// يكتب محتوى القالب كنص بسيط ليسهل تعديله:
/// # عنوان ، - نقطة ، 1. رقم ، [] مهمة ، وأي سطر آخر فقرة.
abstract final class TemplateOutline {
  static String write(List<NoteBlock> blocks) => [
        for (final block in blocks)
          switch (block.type) {
            BlockType.heading => '# ${block.text}',
            BlockType.bullet => '- ${block.text}',
            BlockType.numbered => '1. ${block.text}',
            BlockType.check => '[] ${block.text}',
            _ => block.text,
          },
      ].join('\n');

  static List<NoteBlock> read(String outline) =>
      [for (final line in outline.split('\n')) _line(line)];

  static NoteBlock _line(String line) {
    const markers = {
      '#': BlockType.heading,
      '-': BlockType.bullet,
      '1.': BlockType.numbered,
      '[]': BlockType.check,
    };
    for (final MapEntry(key: marker, value: type) in markers.entries) {
      if (line.startsWith(marker)) {
        return NoteBlock(
          type: type,
          text: line.substring(marker.length).trim(),
        );
      }
    }
    return NoteBlock(text: line);
  }
}
