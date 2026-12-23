import 'package:flutter/material.dart';

import '../../data/models.dart';

/// حقل كتابة شفاف دون حدود أو خلفية.
InputDecoration plainInput(String? hint) => InputDecoration(
      hintText: hint,
      filled: false,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(vertical: 4),
      border: InputBorder.none,
      enabledBorder: InputBorder.none,
      focusedBorder: InputBorder.none,
    );

/// حقل سطر واحد من الملاحظة، ويدير المتحكم والتركيز الخاصين به.
class BlockField extends StatefulWidget {
  const BlockField({
    super.key,
    required this.block,
    required this.onChanged,
    required this.onFocused,
    this.onEnter,
    this.style,
    this.hint,
    this.autofocus = false,
  });

  final NoteBlock block;
  final ValueChanged<String> onChanged;
  final VoidCallback onFocused;

  /// إذا كانت null ينزل زر الإدخال سطرًا داخل الحقل نفسه.
  final VoidCallback? onEnter;
  final TextStyle? style;
  final String? hint;
  final bool autofocus;

  @override
  State<BlockField> createState() => _BlockFieldState();
}

class _BlockFieldState extends State<BlockField> {
  late final TextEditingController _controller;
  final _focus = FocusNode();

  bool get _isCode => widget.block.type == BlockType.code;

  @override
  void initState() {
    super.initState();
    _controller = _isCode
        ? CodeController(text: widget.block.text)
        : TextEditingController(text: widget.block.text);
    _focus.addListener(() {
      if (_focus.hasFocus) widget.onFocused();
    });
    if (widget.autofocus) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _focus.requestFocus();
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final onEnter = widget.onEnter;
    return TextField(
      controller: _controller,
      focusNode: _focus,
      maxLines: null,
      keyboardType:
          onEnter == null ? TextInputType.multiline : TextInputType.text,
      textInputAction:
          onEnter == null ? TextInputAction.newline : TextInputAction.next,
      // يمنع انتقال التركيز التلقائي لأننا ننشئ السطر التالي بأنفسنا.
      onEditingComplete: onEnter,
      onChanged: widget.onChanged,
      autocorrect: !_isCode,
      enableSuggestions: !_isCode,
      style: widget.style,
      cursorColor: _isCode ? Colors.white : null,
      decoration: _isCode
          ? plainInput('// code')
              .copyWith(hintStyle: const TextStyle(color: Color(0xFF9C8AAC)))
          : plainInput(widget.hint),
    );
  }
}

/// يلوّن الكلمات المحجوزة والنصوص والأرقام والتعليقات أثناء الكتابة.
class CodeController extends TextEditingController {
  CodeController({super.text});

  static final _tokens = RegExp(
    r'''(?<comment>//[^\n]*|#[^\n]*)'''
    r'''|(?<string>"[^"\n]*"|'[^'\n]*')'''
    r'''|(?<number>\b\d+(?:\.\d+)?\b)'''
    r'''|(?<keyword>\b(?:if|else|for|while|do|switch|case|break|continue|return|class|extends|import|from|new|final|const|var|let|void|int|double|bool|String|true|false|null|None|True|False|def|in|and|or|not|function|async|await|try|catch|except|finally|throw|this|super|static|public|private)\b)''',
  );

  static const _colors = {
    'comment': Color(0xFF9C8AAC),
    'string': Color(0xFFF5DE9F),
    'number': Color(0xFFB5D2EA),
    'keyword': Color(0xFFF2B8CB),
  };

  @override
  TextSpan buildTextSpan({
    required BuildContext context,
    TextStyle? style,
    required bool withComposing,
  }) {
    final spans = <TextSpan>[];
    var last = 0;
    for (final match in _tokens.allMatches(text)) {
      if (match.start > last) {
        spans.add(TextSpan(text: text.substring(last, match.start)));
      }
      final kind =
          _colors.keys.firstWhere((name) => match.namedGroup(name) != null);
      spans.add(
        TextSpan(text: match[0], style: TextStyle(color: _colors[kind])),
      );
      last = match.end;
    }
    if (last < text.length) spans.add(TextSpan(text: text.substring(last)));
    return TextSpan(style: style, children: spans);
  }
}
