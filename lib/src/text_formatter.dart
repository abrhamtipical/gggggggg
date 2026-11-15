import 'package:flutter/material.dart';

/// Ports TextFormatter.java exactly.
/// Rules:
///  1. Lines starting with "* " → "✞ "
///  2. !P!text!/P! → paragraph block (newline wrap)
///  3. «text» → newline + bold-italic
///  4. *text* → bold
///  5. 'text' → bold-italic
///  6. "text" → bold-italic
class TextFormatter {
  static const _bulletPattern = r'^\s*\*\s+';
  static const _paragraphPattern = r'!P!([\s\S]*?)!/P!';
  static const _anglePattern = r'«([\s\S]*?)»';

  /// Returns an InlineSpan (TextSpan tree) ready to use in RichText.
  static TextSpan format(String text, {TextStyle? baseStyle}) {
    if (text.isEmpty) return TextSpan(text: '', style: baseStyle);

    // Step 1: Replace bullet lines
    String processed = text.replaceAll(
      RegExp(_bulletPattern, multiLine: true),
      '✞ ',
    );

    // Step 2: Handle paragraph blocks !P!...!/P!
    processed = processed.replaceAllMapped(
      RegExp(_paragraphPattern, dotAll: true),
      (m) => '\n${m.group(1)}\n',
    );

    // Step 3: Handle «text» block → new line + bold italic later
    processed = processed.replaceAllMapped(
      RegExp(_anglePattern, dotAll: true),
      (m) => '\n\n«${m.group(1)}»\n\n',
    );

    final base =
        baseStyle ?? const TextStyle(fontSize: 15, color: Color(0xFF1A1A2E));

    return _buildSpan(processed, base);
  }

  static TextSpan _buildSpan(String text, TextStyle base) {
    // We tokenise in one pass with a combined regex so order is correct
    final pattern = RegExp(
      r'\*([^*]+)\*' // 1: bold
      r"|'([^']+)'" // 2: single-quote bold-italic
      r'|"([^"]+)"' // 3: double-quote bold-italic
      r'|«([^»]+)»', // 4: angle bracket bold-italic
    );

    final spans = <InlineSpan>[];
    int last = 0;

    for (final match in pattern.allMatches(text)) {
      // Add plain text before this match
      if (match.start > last) {
        spans.add(
          TextSpan(text: text.substring(last, match.start), style: base),
        );
      }

      final boldStyle = base.copyWith(fontWeight: FontWeight.bold);
      final boldItalicStyle = base.copyWith(
        fontWeight: FontWeight.bold,
        fontStyle: FontStyle.italic,
      );

      if (match.group(1) != null) {
        // bold *text*
        spans.add(TextSpan(text: match.group(1), style: boldStyle));
      } else if (match.group(2) != null) {
        // bold-italic 'text'
        spans.add(TextSpan(text: match.group(2), style: boldItalicStyle));
      } else if (match.group(3) != null) {
        // bold-italic "text"
        spans.add(TextSpan(text: match.group(3), style: boldItalicStyle));
      } else if (match.group(4) != null) {
        // bold-italic «text»
        spans.add(TextSpan(text: match.group(4), style: boldItalicStyle));
      }

      last = match.end;
    }

    // Remaining plain text
    if (last < text.length) {
      spans.add(TextSpan(text: text.substring(last), style: base));
    }

    return TextSpan(children: spans, style: base);
  }
}
