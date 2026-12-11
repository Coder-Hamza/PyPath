import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import 'code_block.dart';

/// Renders an AI reply: ```fenced code``` becomes a [CodeBlock], `inline
/// code` is monospace, **bold** is bold and "- " / "* " lines become bullets.
class RichMessage extends StatelessWidget {
  final String text;
  final TextStyle? style;
  const RichMessage({super.key, required this.text, this.style});

  @override
  Widget build(BuildContext context) {
    final base = style ?? Theme.of(context).textTheme.bodyMedium!;
    final parts = <Widget>[];
    final fence = RegExp(r'```[a-zA-Z0-9_+-]*\n?([\s\S]*?)```');
    var last = 0;
    for (final m in fence.allMatches(text)) {
      _addText(parts, text.substring(last, m.start), base);
      parts.add(
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: CodeBlock(code: m.group(1)!.trimRight(), fontSize: 12),
        ),
      );
      last = m.end;
    }
    _addText(parts, text.substring(last), base);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: parts,
    );
  }

  void _addText(List<Widget> parts, String chunk, TextStyle base) {
    final trimmed = chunk.trim();
    if (trimmed.isEmpty) return;
    final lines = trimmed
        .split('\n')
        .map(
          (l) => RegExp(r'^\s*[-*] ').hasMatch(l)
              ? '•  ${l.replaceFirst(RegExp(r'^\s*[-*] '), '')}'
              : l.replaceFirst(RegExp(r'^#{1,6} '), ''),
        )
        .join('\n');
    parts.add(
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: SelectableText.rich(
          TextSpan(style: base, children: _spans(lines, base)),
        ),
      ),
    );
  }

  List<InlineSpan> _spans(String s, TextStyle base) {
    final spans = <InlineSpan>[];
    final token = RegExp(r'(\*\*[^*]+\*\*)|(`[^`]+`)');
    var last = 0;
    for (final m in token.allMatches(s)) {
      if (m.start > last) spans.add(TextSpan(text: s.substring(last, m.start)));
      final t = m.group(0)!;
      if (t.startsWith('**')) {
        spans.add(
          TextSpan(
            text: t.substring(2, t.length - 2),
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
        );
      } else {
        spans.add(
          TextSpan(
            text: t.substring(1, t.length - 1),
            style: AppTheme.codeStyle(fontSize: (base.fontSize ?? 14) - 1)
                .copyWith(
                  color: AppTheme.accent,
                  backgroundColor: AppTheme.codeBackground,
                ),
          ),
        );
      }
      last = m.end;
    }
    if (last < s.length) spans.add(TextSpan(text: s.substring(last)));
    return spans;
  }
}
