import 'models.dart';

/// تحويل الملاحظة إلى نص Markdown.
abstract final class NoteMarkdown {
  static String export(Note note) {
    final out = StringBuffer('# ${note.displayTitle}\n\n');
    var number = 0;
    for (final block in note.blocks) {
      number = block.type == BlockType.numbered ? number + 1 : 0;
      out.writeln(_block(block, number));
    }
    return out.toString().trimRight();
  }

  static String _block(NoteBlock block, int number) => switch (block.type) {
        BlockType.paragraph => '${_styled(block)}\n',
        BlockType.heading => '## ${block.text}\n',
        BlockType.bullet => '- ${_styled(block)}',
        BlockType.numbered => '$number. ${_styled(block)}',
        BlockType.check => '- [${block.done ? 'x' : ' '}] ${_styled(block)}',
        BlockType.code => '```\n${block.text}\n```\n',
        BlockType.link => '[${block.text}](${block.url})\n',
        BlockType.table => _table(block.cells),
      };

  static String _styled(NoteBlock block) {
    var text = block.text;
    if (text.trim().isEmpty) return text;
    if (block.bold) text = '**$text**';
    if (block.italic) text = '*$text*';
    if (block.strike) text = '~~$text~~';
    if (block.underline) text = '<u>$text</u>';
    return text;
  }

  static String _table(List<List<String>> cells) {
    if (cells.isEmpty) return '';
    String row(List<String> values) => '| ${values.join(' | ')} |';
    return [
      row(cells.first),
      row([for (final _ in cells.first) '---']),
      for (final values in cells.skip(1)) row(values),
      '',
    ].join('\n');
  }
}
